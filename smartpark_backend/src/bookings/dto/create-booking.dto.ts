import { IsDateString, IsString } from 'class-validator';

export class CreateBookingDto {
  @IsString()
  parkingSpaceId: string;

  @IsDateString()
  startTime: string;

  @IsDateString()
  endTime: string;
}
