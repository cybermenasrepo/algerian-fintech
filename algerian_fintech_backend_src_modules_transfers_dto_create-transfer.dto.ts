import { IsString, IsInt, IsPositive, IsOptional, MaxLength, Matches, Max } from 'class-validator';

export class CreateTransferDto {
  @IsString()
  @Matches(/^\+213[567]\d{8}$/, { message: 'Invalid Algerian phone number' })
  to_phone: string;

  // Amount in DZD whole numbers (e.g. 5000 = 5000 DZD)
  @IsInt()
  @IsPositive()
  @Max(50_000) // 50,000 DZD max per transfer
  amount_dzd: number;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  note?: string;

  @IsString()
  @Matches(/^\d{6}$/, { message: 'PIN must be 6 digits' })
  pin: string;
}
