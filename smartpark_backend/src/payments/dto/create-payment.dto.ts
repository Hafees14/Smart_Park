import { IsIn, IsOptional, IsString } from 'class-validator';

export class CreatePaymentDto {
  @IsString()
  bookingId: string;

  @IsIn(['card', 'google_pay', 'apple_pay'])
  method: string;

  // Tokenized reference from the payment gateway SDK - never raw card details.
  @IsOptional()
  @IsString()
  gatewayToken?: string;
}
