import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../users/entities/user.entity';
import { ParkingSpace } from '../parking/entities/parking-space.entity';
import { Booking } from '../bookings/entities/booking.entity';
import { Payment } from '../payments/entities/payment.entity';
import { Review } from '../reviews/entities/review.entity';
import { WalletService } from '../wallet/wallet.service';
import { WithdrawalStatus } from '../common/enums/booking-status.enum';

/** FR-15 Admin Management: users, parking spaces, bookings, payments, reviews, withdrawals. */
@Injectable()
export class AdminService {
  constructor(
    @InjectRepository(User) private readonly userRepo: Repository<User>,
    @InjectRepository(ParkingSpace) private readonly parkingRepo: Repository<ParkingSpace>,
    @InjectRepository(Booking) private readonly bookingRepo: Repository<Booking>,
    @InjectRepository(Payment) private readonly paymentRepo: Repository<Payment>,
    @InjectRepository(Review) private readonly reviewRepo: Repository<Review>,
    private readonly walletService: WalletService,
  ) {}

  listUsers() {
    return this.userRepo.find();
  }

  async setUserActive(userId: string, isActive: boolean) {
    await this.userRepo.update({ id: userId }, { isActive });
    return this.userRepo.findOne({ where: { id: userId } });
  }

  listParkingSpaces() {
    return this.parkingRepo.find();
  }

  listBookings() {
    return this.bookingRepo.find({ order: { createdAt: 'DESC' } });
  }

  listPayments() {
    return this.paymentRepo.find({ order: { createdAt: 'DESC' } });
  }

  listReviews() {
    return this.reviewRepo.find({ order: { createdAt: 'DESC' } });
  }

  listWithdrawals() {
    return this.walletService.listAllWithdrawals();
  }

  approveWithdrawal(id: string) {
    return this.walletService.setWithdrawalStatus(id, WithdrawalStatus.APPROVED);
  }

  rejectWithdrawal(id: string) {
    return this.walletService.setWithdrawalStatus(id, WithdrawalStatus.REJECTED);
  }
}
