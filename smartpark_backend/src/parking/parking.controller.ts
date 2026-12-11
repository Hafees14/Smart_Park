import { Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '../common/enums/role.enum';
import { ParkingService } from './parking.service';
import { CreateParkingDto } from './dto/create-parking.dto';
import { SearchParkingDto } from './dto/search-parking.dto';

@Controller('parking-spaces')
export class ParkingController {
  constructor(private readonly parkingService: ParkingService) {}

  @Get('search')
  search(@Query() query: SearchParkingDto) {
    return this.parkingService.search(query);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.parkingService.findOne(id);
  }

  @Post()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.OWNER, Role.ADMIN)
  create(@CurrentUser('sub') ownerId: string, @Body() dto: CreateParkingDto) {
    return this.parkingService.create(ownerId, dto);
  }

  @Get('mine/list')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.OWNER, Role.ADMIN)
  listMine(@CurrentUser('sub') ownerId: string) {
    return this.parkingService.listByOwner(ownerId);
  }

  @Patch(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.OWNER, Role.ADMIN)
  update(@Param('id') id: string, @CurrentUser('sub') ownerId: string, @Body() dto: Partial<CreateParkingDto>) {
    return this.parkingService.update(id, ownerId, dto);
  }
}
