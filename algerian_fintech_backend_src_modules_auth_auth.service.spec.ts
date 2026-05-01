import { Test, TestingModule } from '@nestjs/testing';
import { BadRequestException, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { getRepositoryToken } from '@nestjs/typeorm';
import { AuthService } from './auth.service';
import { TwilioService } from './twilio.service';
import { UsersService } from '../users/users.service';
import { WalletsService } from '../wallets/wallets.service';
import { SessionEntity } from './entities/session.entity';

const mockUser = {
  id: 'user-uuid-1',
  phone: '+213550123456',
  fullName: 'Amine Meziane',
  isActive: true,
  isPhoneVerified: true,
  kycLevel: 1,
  kycStatus: 'approved',
};

describe('AuthService', () => {
  let service: AuthService;
  let twilioService: jest.Mocked<TwilioService>;
  let usersService: jest.Mocked<UsersService>;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        {
          provide: TwilioService,
          useValue: {
            sendOtp: jest.fn(),
            verifyOtp: jest.fn(),
          },
        },
        {
          provide: UsersService,
          useValue: {
            findByPhone: jest.fn(),
            findById: jest.fn(),
            create: jest.fn(),
            markPhoneVerified: jest.fn(),
            updateKycLevel: jest.fn(),
          },
        },
        {
          provide: WalletsService,
          useValue: {
            createForUser: jest.fn(),
            getByUserId: jest.fn(),
          },
        },
        {
          provide: JwtService,
          useValue: { sign: jest.fn().mockReturnValue('mock.jwt.token') },
        },
        {
          provide: ConfigService,
          useValue: {
            get: jest.fn((key: string, def?: any) => {
              const cfg: Record<string, any> = {
                JWT_ACCESS_SECRET: 'test-secret',
                JWT_ACCESS_EXPIRES: '15m',
                OTP_TTL_SECONDS: 300,
                TRANSACTION_FEE_CENTIMES: 1000,
              };
              return cfg[key] ?? def;
            }),
          },
        },
        {
          provide: getRepositoryToken(SessionEntity),
          useValue: {
            create: jest.fn((v) => v),
            save: jest.fn(),
            find: jest.fn().mockResolvedValue([]),
          },
        },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
    twilioService = module.get(TwilioService);
    usersService = module.get(UsersService);
  });

  describe('sendOtp', () => {
    it('returns message and expires_in on success', async () => {
      twilioService.sendOtp.mockResolvedValue(undefined);
      const result = await service.sendOtp('+213550123456');
      expect(result.expires_in).toBe(300);
      expect(result.message).toContain('+213550123456');
      expect(twilioService.sendOtp).toHaveBeenCalledWith('+213550123456');
    });
  });

  describe('verifyOtp', () => {
    it('throws BadRequestException on invalid OTP', async () => {
      twilioService.verifyOtp.mockResolvedValue(false);
      await expect(
        service.verifyOtp('+213550123456', '000000'),
      ).rejects.toThrow(BadRequestException);
    });

    it('creates new user when phone not registered', async () => {
      twilioService.verifyOtp.mockResolvedValue(true);
      usersService.findByPhone.mockResolvedValue(null);
      usersService.create.mockResolvedValue(mockUser as any);
      usersService.findById.mockResolvedValue(mockUser as any);

      const result = await service.verifyOtp('+213550123456', '123456');

      expect(usersService.create).toHaveBeenCalledWith({
        phone: '+213550123456',
      });
      expect(result.is_new_user).toBe(true);
      expect(result.access_token).toBe('mock.jwt.token');
    });

    it('returns existing user on re-login', async () => {
      twilioService.verifyOtp.mockResolvedValue(true);
      usersService.findByPhone.mockResolvedValue(mockUser as any);

      const result = await service.verifyOtp('+213550123456', '123456');

      expect(usersService.create).not.toHaveBeenCalled();
      expect(result.is_new_user).toBe(false);
    });

    it('throws UnauthorizedException for inactive user', async () => {
      twilioService.verifyOtp.mockResolvedValue(true);
      usersService.findByPhone.mockResolvedValue({
        ...mockUser, isActive: false,
      } as any);

      await expect(
        service.verifyOtp('+213550123456', '123456'),
      ).rejects.toThrow(UnauthorizedException);
    });
  });
});
