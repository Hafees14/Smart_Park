import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Payment } from './entities/payment.entity';
import { CreatePaymentDto } from './dto/create-payment.dto';
import { PaymentStatus } from '../common/enums/booking-status.enum';
import { BookingsService } from '../bookings/bookings.service';
import { WalletService } from '../wallet/wallet.service';

@Injectable()
export class PaymentsService {
  constructor(
    @InjectRepository(Payment) private readonly repo: Repository<Payment>,
    private readonly bookingsService: BookingsService,
    private readonly walletService: WalletService,
  ) {}

  /**
   * FR-9 Payment Processing + FR-10 Commission Management.
   * In production this would call out to a real gateway using the tokenized
   * gatewayToken. Here we simulate a successful charge and immediately run the
   * commission split (FR-10), crediting the owner's wallet (FR-13).
   */
  async pay(dto: CreatePaymentDto): Promise<Payment> {
    const booking = await this.bookingsService.findOne(dto.bookingId);
    const { commission, ownerAmount } = this.bookingsService.splitCommission(Number(booking.amount));

    const payment = this.repo.create({
      bookingId: booking.id,
      amount: booking.amount,
      commission,
      method: dto.method,
      gatewayToken: dto.gatewayToken,
      status: PaymentStatus.SUCCESS,
      gatewayReference: `sim_${Date.now()}`,
    });
    const saved = await this.repo.save(payment);

    const ownerId = (booking as any).parkingSpace?.ownerId;
    if (ownerId) {
      await this.walletService.credit(ownerId, ownerAmount, `Booking ${booking.id} payout`);
    }

    return saved;
  }

  async findByBooking(bookingId: string): Promise<Payment> {
    const payment = await this.repo.findOne({ where: { bookingId } });
    if (!payment) throw new NotFoundException('Payment not found for this booking.');
    return payment;
  }
}
