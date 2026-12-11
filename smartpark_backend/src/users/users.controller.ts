import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { UsersService } from './users.service';
import { CreateVehicleDto } from './dto/create-vehicle.dto';

@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  async me(@CurrentUser('sub') userId: string) {
    const user = await this.usersService.findById(userId);
    const { passwordHash, ...safe } = user as any;
    return safe;
  }

  @Post('me/vehicles')
  addVehicle(@CurrentUser('sub') userId: string, @Body() dto: CreateVehicleDto) {
    return this.usersService.addVehicle(userId, dto);
  }

  @Get('me/vehicles')
  listVehicles(@CurrentUser('sub') userId: string) {
    return this.usersService.listVehicles(userId);
  }
}
