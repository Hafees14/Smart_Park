import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { LessThan, MoreThan, Repository } from 'typeorm';
import { Booking } from './entities/booking.entity';
import { ParkingService } from '../parking/parking.service';
import { CreateBookingDto } from './dto/create-booking.dto';
import { ExtendBookingDto } from './dto/extend-booking.dto';
import { BookingStatus } from '../common/enums/booking-status.enum';
import { resolvePriceStrategy, PremiumBufferPricing } from './pricing/price-strategy';
import { FixedCommissionPolicy } from './commission/commission-policy';

const BUFFER_MINUTES = () => parseInt(process.env.BUFFER_MINUTES || '60', 10);
const PREMIUM_BUFFER_MAX_MINUTES = () => parseInt(process.env.PREMIUM_BUFFER_MAX_MINUTES || '30', 10);

@Injectable()
export class BookingsService {
  private readonly commissionPolicy = new FixedCommissionPolicy();

  constructor(
    @InjectRepository(Booking) private readonly repo: Repository<Booking>,
    private readonly parkingService: ParkingService,
  ) {}

  /**
   * FR-7 Smart Buffer System: a mandatory buffer period must exist between any two
   * bookings on the same parking space. We enforce this by checking that no existing,
   * non-cancelled booking on the same space starts within BUFFER_MINUTES of the requested
   * end time, or ends within BUFFER_MINUTES of the requested start time (in addition to
   * straightforward overlap, per FR-5).
   */
  private async assertNoConflict(parkingSpaceId: string, start: Date, end: Date, excludeBookingId?: string) {
    const bufferMs = BUFFER_MINUTES() * 60 * 1000;
    const windowStart = new Date(start.getTime() - bufferMs);
    const windowEnd = new Date(end.getTime() + bufferMs);

    const qb = this.repo
      .createQueryBuilder('booking')
      .where('booking.parkingSpaceId = :parkingSpaceId', { parkingSpaceId })
      .andWhere('booking.status IN (:...statuses)', {
        statuses: [BookingStatus.PENDING, BookingStatus.CONFIRMED, BookingStatus.ACTIVE],
      })
      .andWhere('booking.startTime < :windowEnd', { windowEnd })
      .andWhere('booking.endTime > :windowStart', { windowStart });

    if (excludeBookingId) {
      qb.andWhere('booking.id != :excludeBookingId', { excludeBookingId });
    }

    const conflict = await qb.getOne();
    if (conflict) {
      throw new BadRequestException(
        `This time slot is unavailable. A ${BUFFER_MINUTES()}-minute buffer is required between bookings.`,
      );
    }
  }

  async create(driverId: string, dto: CreateBookingDto): Promise<Booking> {
    const start = new Date(dto.startTime);
    const end = new Date(dto.endTime);
    if (end <= start) throw new BadRequestException('endTime must be after startTime.');

    const space = await this.parkingService.findOne(dto.parkingSpaceId);
    if (!space.isAvailable) throw new BadRequestException('This parking space is not currently available.');

    await this.assertNoConflict(dto.parkingSpaceId, start, end);

    const durationHours = (end.getTime() - start.getTime()) / (1000 * 60 * 60);
    const strategy = resolvePriceStrategy(start);
    const amount = strategy.calculate(Number(space.pricePerHour), durationHours, start);

    const booking = this.repo.create({
      driverId,
      parkingSpaceId: dto.parkingSpaceId,
      startTime: start,
      endTime: end,
      amount,
      status: BookingStatus.CONFIRMED,
    });
    return this.repo.save(booking);
  }

  async findOne(id: string): Promise<Booking> {
    const booking = await this.repo.findOne({ where: { id }, relations: ['parkingSpace'] });
    if (!booking) throw new NotFoundException('Booking not found.');
    return booking;
  }

  listForDriver(driverId: string) {
    return this.repo.find({ where: { driverId }, order: { startTime: 'DESC' } });
  }

  async listForOwner(ownerId: string) {
    return this.repo
      .createQueryBuilder('booking')
      .innerJoin('booking.parkingSpace', 'space')
      .where('space.ownerId = :ownerId', { ownerId })
      .orderBy('booking.startTime', 'DESC')
      .getMany();
  }

  /**
   * FR-6 Booking Extension + FR-8 Premium Buffer Usage.
   * Extension is approved only if no future booking exists in the requested window.
   * If usePremiumBuffer is set, up to PREMIUM_BUFFER_MAX_MINUTES of the buffer itself
   * may be consumed, charged at double the normal per-minute rate (FR-8), instead of
   * requiring the full buffer gap to remain untouched.
   */
  async extend(bookingId: string, driverId: string, dto: ExtendBookingDto): Promise<Booking> {
    const booking = await this.findOne(bookingId);
    if (booking.driverId !== driverId) {
      throw new ForbiddenException('You can only extend your own bookings.');
    }
    if (booking.status === BookingStatus.CANCELLED || booking.status === BookingStatus.COMPLETED) {
      throw new BadRequestException('This booking can no longer be extended.');
    }

    const newEnd = new Date(dto.newEndTime);
    if (newEnd <= booking.endTime) {
      throw new BadRequestException('newEndTime must be after the current end time.');
    }

    const extensionMinutes = (newEnd.getTime() - booking.endTime.getTime()) / (1000 * 60);
    const maxPremiumMinutes = PREMIUM_BUFFER_MAX_MINUTES();

    if (dto.usePremiumBuffer) {
      if (extensionMinutes > maxPremiumMinutes) {
        throw new BadRequestException(
          `Premium buffer extension cannot exceed ${maxPremiumMinutes} minutes.`,
        );
      }
      // Only need to ensure no conflict beyond the (now-shortened) effective buffer window.
      // We still run the standard conflict check on the actual new end time.
      await this.assertNoConflict(booking.parkingSpaceId, booking.startTime, newEnd, booking.id);

      const space = await this.parkingService.findOne(booking.parkingSpaceId);
      const premiumPricing = new PremiumBufferPricing();
      const premiumAmount = premiumPricing.calculate(Number(space.pricePerHour), extensionMinutes);

      booking.endTime = newEnd;
      booking.amount = Number(booking.amount) + premiumAmount;
      booking.premiumBufferMinutesUsed += Math.round(extensionMinutes);
    } else {
      // Standard extension: full buffer must remain respected against any future booking.
      await this.assertNoConflict(booking.parkingSpaceId, booking.startTime, newEnd, booking.id);

      const space = await this.parkingService.findOne(booking.parkingSpaceId);
      const strategy = resolvePriceStrategy(booking.startTime);
      const extraAmount = strategy.calculate(Number(space.pricePerHour), extensionMinutes / 60, booking.startTime);

      booking.endTime = newEnd;
      booking.amount = Number(booking.amount) + extraAmount;
    }

    return this.repo.save(booking);
  }

  async cancel(bookingId: string, driverId: string): Promise<Booking> {
    const booking = await this.findOne(bookingId);
    if (booking.driverId !== driverId) {
      throw new ForbiddenException('You can only cancel your own bookings.');
    }
    booking.status = BookingStatus.CANCELLED;
    return this.repo.save(booking);
  }

  async complete(bookingId: string): Promise<Booking> {
    const booking = await this.findOne(bookingId);
    booking.status = BookingStatus.COMPLETED;
    return this.repo.save(booking);
  }

  /** FR-10: split a booking's amount into owner payout and platform commission. */
  splitCommission(amount: number) {
    const commission = this.commissionPolicy.calculateCommission(amount);
    const ownerAmount = Math.round((amount - commission) * 100) / 100;
    return { commission, ownerAmount };
  }
}
