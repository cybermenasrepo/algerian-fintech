import { Injectable, Logger, BadRequestException, TooManyRequestsException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import twilio from 'twilio';

@Injectable()
export class TwilioService {
  private readonly logger = new Logger(TwilioService.name);
  private readonly client: twilio.Twilio;
  private readonly verifyServiceSid: string;
  private readonly isDev: boolean;

  constructor(private readonly config: ConfigService) {
    this.client = twilio(
      config.get<string>('TWILIO_ACCOUNT_SID'),
      config.get<string>('TWILIO_AUTH_TOKEN'),
    );
    this.verifyServiceSid = config.get<string>('TWILIO_VERIFY_SERVICE_SID');
    this.isDev = config.get('NODE_ENV') !== 'production';
  }

  async sendOtp(phone: string): Promise<void> {
    // In development, skip real Twilio calls
    if (this.isDev && phone === '+213550000000') {
      this.logger.debug(`[DEV] OTP for ${phone}: 123456`);
      return;
    }

    try {
      const verification = await this.client.verify.v2
        .services(this.verifyServiceSid)
        .verifications.create({ to: phone, channel: 'sms', locale: 'fr' });

      this.logger.log(`OTP sent to ${phone} — status: ${verification.status}`);
    } catch (err: any) {
      this.logger.error(`Failed to send OTP to ${phone}`, err.message);

      if (err.code === 20429) {
        throw new TooManyRequestsException(
          'Trop de tentatives. Réessayez dans 1 heure.',
        );
      }
      throw new BadRequestException(
        `Impossible d'envoyer le code à ${phone}`,
      );
    }
  }

  async verifyOtp(phone: string, code: string): Promise<boolean> {
    // Dev shortcut: always approve code 123456 for test number
    if (this.isDev && phone === '+213550000000' && code === '123456') {
      return true;
    }

    try {
      const check = await this.client.verify.v2
        .services(this.verifyServiceSid)
        .verificationChecks.create({ to: phone, code });

      return check.status === 'approved';
    } catch (err: any) {
      this.logger.error(`OTP verify failed for ${phone}`, err.message);
      return false;
    }
  }
}
