import { ConflictException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Review } from './entities/review.entity';
import { CreateReviewDto } from './dto/create-review.dto';
import { BookingsService } from '../bookings/bookings.service';

@Injectable()
export class ReviewsService {
  constructor(
    @InjectRepository(Review) private readonly repo: Repository<Review>,
    private readonly bookingsService: BookingsService,
  ) {}

  /** FR-11: Drivers rate completed bookings; one review per booking. */
  async create(driverId: string, dto: CreateReviewDto): Promise<Review> {
    const booking = await this.bookingsService.findOne(dto.bookingId);
    if (booking.driverId !== driverId) {
      throw new ConflictException('You can only review your own bookings.');
    }

    const existing = await this.repo.findOne({ where: { bookingId: dto.bookingId } });
    if (existing) throw new ConflictException('This booking has already been reviewed.');

    const review = this.repo.create(dto);
    return this.repo.save(review);
  }

  async listForParkingSpace(parkingSpaceId: string): Promise<Review[]> {
    return this.repo
      .createQueryBuilder('review')
      .innerJoin('review.booking', 'booking')
      .where('booking.parkingSpaceId = :parkingSpaceId', { parkingSpaceId })
      .orderBy('review.createdAt', 'DESC')
      .getMany();
  }
}
