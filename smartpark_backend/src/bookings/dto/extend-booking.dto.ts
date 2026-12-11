import { IsBoolean, IsDateString, IsOptional } from 'class-validator';

export class ExtendBookingDto {
  @IsDateString()
  newEndTime: string;

  // FR-8: driver may opt in to consume part of the mandatory buffer (max 30 min, double rate)
  @IsOptional()
  @IsBoolean()
  usePremiumBuffer?: boolean;
}
