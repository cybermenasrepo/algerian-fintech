import { IsString, Matches, Length } from 'class-validator';

// ─── Send OTP ─────────────────────────────────────────────────────────────────
export class SendOtpDto {
  @IsString()
  @Matches(/^\+213[567]\d{8}$/, {
    message: 'phone must be a valid Algerian number (+213XXXXXXXXX)',
  })
  phone: string;
}

// ─── Verify OTP ───────────────────────────────────────────────────────────────
export class VerifyOtpDto {
  @IsString()
  @Matches(/^\+213[567]\d{8}$/, {
    message: 'phone must be a valid Algerian number',
  })
  phone: string;

  @IsString()
  @Matches(/^\d{6}$/, { message: 'code must be exactly 6 digits' })
  code: string;
}

// ─── Refresh Token ────────────────────────────────────────────────────────────
export class RefreshTokenDto {
  @IsString()
  @Length(10, 512)
  refresh_token: string;
}

// ─── Logout ───────────────────────────────────────────────────────────────────
export class LogoutDto {
  @IsString()
  @Length(10, 512)
  refresh_token: string;
}
