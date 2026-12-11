import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Wallet } from './entities/wallet.entity';
import { WalletTransaction } from './entities/wallet-transaction.entity';
import { Withdrawal } from './entities/withdrawal.entity';
import { WithdrawalStatus } from '../common/enums/booking-status.enum';

@Injectable()
export class WalletService {
  constructor(
    @InjectRepository(Wallet) private readonly walletRepo: Repository<Wallet>,
    @InjectRepository(WalletTransaction) private readonly txRepo: Repository<WalletTransaction>,
    @InjectRepository(Withdrawal) private readonly withdrawalRepo: Repository<Withdrawal>,
  ) {}

  private async getOrCreateWallet(ownerId: string): Promise<Wallet> {
    let wallet = await this.walletRepo.findOne({ where: { ownerId } });
    if (!wallet) {
      wallet = this.walletRepo.create({ ownerId, balance: 0, totalEarnings: 0 });
      wallet = await this.walletRepo.save(wallet);
    }
    return wallet;
  }

  /** FR-13: Owner Earnings Management - credited automatically after commission split. */
  async credit(ownerId: string, amount: number, note: string): Promise<Wallet> {
    const wallet = await this.getOrCreateWallet(ownerId);
    wallet.balance = Number(wallet.balance) + amount;
    wallet.totalEarnings = Number(wallet.totalEarnings) + amount;
    const saved = await this.walletRepo.save(wallet);

    await this.txRepo.save(this.txRepo.create({ ownerId, amount, type: 'credit', note }));
    return saved;
  }

  async getBalance(ownerId: string): Promise<Wallet> {
    return this.getOrCreateWallet(ownerId);
  }

  async getEarningsHistory(ownerId: string): Promise<WalletTransaction[]> {
    return this.txRepo.find({ where: { ownerId }, order: { createdAt: 'DESC' } });
  }

  /** FR-14: Withdrawal Requests - owners withdraw available balance. */
  async requestWithdrawal(ownerId: string, amount: number): Promise<Withdrawal> {
    const wallet = await this.getOrCreateWallet(ownerId);
    if (Number(wallet.balance) < amount) {
      throw new BadRequestException('Withdrawal amount exceeds available balance.');
    }

    wallet.balance = Number(wallet.balance) - amount;
    await this.walletRepo.save(wallet);

    await this.txRepo.save(
      this.txRepo.create({ ownerId, amount: -amount, type: 'withdrawal', note: 'Withdrawal requested' }),
    );

    const withdrawal = this.withdrawalRepo.create({ ownerId, amount, status: WithdrawalStatus.PENDING });
    return this.withdrawalRepo.save(withdrawal);
  }

  listWithdrawals(ownerId: string) {
    return this.withdrawalRepo.find({ where: { ownerId }, order: { createdAt: 'DESC' } });
  }

  /** Used by the admin module to process a pending withdrawal. */
  async setWithdrawalStatus(id: string, status: WithdrawalStatus): Promise<Withdrawal> {
    const withdrawal = await this.withdrawalRepo.findOne({ where: { id } });
    if (!withdrawal) throw new NotFoundException('Withdrawal request not found.');
    withdrawal.status = status;
    return this.withdrawalRepo.save(withdrawal);
  }

  listAllWithdrawals() {
    return this.withdrawalRepo.find({ order: { createdAt: 'DESC' } });
  }
}
