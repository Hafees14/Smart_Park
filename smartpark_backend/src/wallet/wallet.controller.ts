import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '../common/enums/role.enum';
import { WalletService } from './wallet.service';
import { WithdrawDto } from './dto/withdraw.dto';

@Controller('wallet')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.OWNER)
export class WalletController {
  constructor(private readonly walletService: WalletService) {}

  @Get('balance')
  getBalance(@CurrentUser('sub') ownerId: string) {
    return this.walletService.getBalance(ownerId);
  }

  @Get('history')
  getHistory(@CurrentUser('sub') ownerId: string) {
    return this.walletService.getEarningsHistory(ownerId);
  }

  @Post('withdraw')
  requestWithdrawal(@CurrentUser('sub') ownerId: string, @Body() dto: WithdrawDto) {
    return this.walletService.requestWithdrawal(ownerId, dto.amount);
  }

  @Get('withdrawals')
  listWithdrawals(@CurrentUser('sub') ownerId: string) {
    return this.walletService.listWithdrawals(ownerId);
  }
}
