import { Body, Controller, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '../common/enums/role.enum';
import { BookingsService } from './bookings.service';
import { CreateBookingDto } from './dto/create-booking.dto';
import { ExtendBookingDto } from './dto/extend-booking.dto';

@Controller('bookings')
@UseGuards(JwtAuthGuard, RolesGuard)
export class BookingsController {
  constructor(private readonly bookingsService: BookingsService) {}

  @Post()
  @Roles(Role.DRIVER)
  create(@CurrentUser('sub') driverId: string, @Body() dto: CreateBookingDto) {
    return this.bookingsService.create(driverId, dto);
  }

  @Get('mine')
  @Roles(Role.DRIVER)
  listMine(@CurrentUser('sub') driverId: string) {
    return this.bookingsService.listForDriver(driverId);
  }

  @Get('owner/mine')
  @Roles(Role.OWNER)
  listForMySpaces(@CurrentUser('sub') ownerId: string) {
    return this.bookingsService.listForOwner(ownerId);
  }

  @Get(':id')
  @Roles(Role.DRIVER, Role.OWNER, Role.ADMIN)
  findOne(@Param('id') id: string) {
    return this.bookingsService.findOne(id);
  }

  @Patch(':id/extend')
  @Roles(Role.DRIVER)
  extend(@Param('id') id: string, @CurrentUser('sub') driverId: string, @Body() dto: ExtendBookingDto) {
    return this.bookingsService.extend(id, driverId, dto);
  }

  @Patch(':id/cancel')
  @Roles(Role.DRIVER)
  cancel(@Param('id') id: string, @CurrentUser('sub') driverId: string) {
    return this.bookingsService.cancel(id, driverId);
  }

  @Patch(':id/complete')
  @Roles(Role.OWNER, Role.ADMIN)
  complete(@Param('id') id: string) {
    return this.bookingsService.complete(id);
  }
}
