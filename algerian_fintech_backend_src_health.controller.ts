import { Controller, Get } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { InjectRedis } from '@nestjs-modules/ioredis';

@Controller('health')
export class HealthController {
  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
  ) {}

  @Get()
  async check() {
    const dbOk = this.dataSource.isInitialized;
    return {
      status: dbOk ? 'ok' : 'degraded',
      database: dbOk ? 'connected' : 'disconnected',
      timestamp: new Date().toISOString(),
      environment: process.env.NODE_ENV,
      demo_mode: process.env.DEMO_MODE === 'true',
      demo_credentials: process.env.DEMO_MODE === 'true' ? {
        test_phones: [
          '+213550000001 (Amine Meziane — 24,750 DZD)',
          '+213550000002 (Yacine Benali — 8,500 DZD)',
          '+213550000003 (Sara Mammeri — 1,200 DZD)',
          '+213550000004 (Karim Aït Ouali — 3,200 DZD)',
        ],
        otp_code: '123456',
        note: 'All phones accept OTP 123456. No SMS is sent.',
      } : undefined,
    };
  }
}
