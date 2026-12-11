import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '../common/enums/role.enum';
import { ReviewsService } from './reviews.service';
import { CreateReviewDto } from './dto/create-review.dto';

@Controller('reviews')
export class ReviewsController {
  constructor(private readonly reviewsService: ReviewsService) {}

  @Post()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.DRIVER)
  create(@CurrentUser('sub') driverId: string, @Body() dto: CreateReviewDto) {
    return this.reviewsService.create(driverId, dto);
  }

  @Get('parking-space/:id')
  listForSpace(@Param('id') id: string) {
    return this.reviewsService.listForParkingSpace(id);
  }
}
