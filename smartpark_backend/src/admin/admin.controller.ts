import { Body, Controller, Get, Param, Patch, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '../common/enums/role.enum';
import { AdminService } from './admin.service';

@Controller('admin')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  @Get('users')
  listUsers() {
    return this.adminService.listUsers();
  }

  @Patch('users/:id/active')
  setUserActive(@Param('id') id: string, @Body('isActive') isActive: boolean) {
    return this.adminService.setUserActive(id, isActive);
  }

  @Get('parking-spaces')
  listParkingSpaces() {
    return this.adminService.listParkingSpaces();
  }

  @Get('bookings')
  listBookings() {
    return this.adminService.listBookings();
  }

  @Get('payments')
  listPayments() {
    return this.adminService.listPayments();
  }

  @Get('reviews')
  listReviews() {
    return this.adminService.listReviews();
  }

  @Get('withdrawals')
  listWithdrawals() {
    return this.adminService.listWithdrawals();
  }

  @Patch('withdrawals/:id/approve')
  approveWithdrawal(@Param('id') id: string) {
    return this.adminService.approveWithdrawal(id);
  }

  @Patch('withdrawals/:id/reject')
  rejectWithdrawal(@Param('id') id: string) {
    return this.adminService.rejectWithdrawal(id);
  }
}
