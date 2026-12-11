import { IsNumber, IsOptional, IsString, Min } from 'class-validator';

export class CreateParkingDto {
  @IsString()
  title: string;

  @IsOptional()
  @IsString()
  description?: string;

  @IsOptional()
  images?: string[];

  @IsString()
  address: string;

  @IsNumber()
  latitude: number;

  @IsNumber()
  longitude: number;

  @IsNumber()
  @Min(0)
  pricePerHour: number;

  @IsOptional()
  @IsString()
  vehicleType?: string;
}
