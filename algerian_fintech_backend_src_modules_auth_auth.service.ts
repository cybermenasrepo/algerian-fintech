import {
  Injectable, UnauthorizedException, BadRequestException,
  TooManyRequestsException, Logger,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { TwilioService } from './twilio.service';
import { UsersService } from '../users/users.service';
import { WalletsService } from '../wallets/wallets.service';
import { SessionEntity } from './entities/session.entity';
import { JwtPayload } from '../../common/decorators/current-user.decorator';

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly twilioService: TwilioService,
    private readonly usersService: UsersService,
    private readonly walletsService: WalletsService,
    private readonly jwtService: JwtService,
    private readonly config: ConfigService,
    @InjectRepository(SessionEntity)
    private readonly sessionRepo: Repository<SessionEntity>,
  ) {}

  // ── Send OTP ────────────────────────────────────────────────────────────────
  async sendOtp(phone: string): Promise<{ message: string; expires_in: number }> {
    await this.twilioService.sendOtp(phone);
    return {
      message: `Code envoyé au ${phone}`,
      expires_in: this.config.get<number>('OTP_TTL_SECONDS', 300),
    };
  }

  // ── Verify OTP → authenticate ───────────────────────────────────────────────
  async verifyOtp(
    phone: string,
    code: string,
    ipAddress?: string,
  ): Promise<{ access_token: string; refresh_token: string; is_new_user: boolean; user: any }> {
    const approved = await this.twilioService.verifyOtp(phone, code);
    if (!approved) {
      throw new BadRequestException('Code incorrect ou expiré');
    }

    // Find or create user
    let user = await this.usersService.findByPhone(phone);
    const isNewUser = !user;

    if (!user) {
      user = await this.usersService.create({ phone });
      // Create wallet for new user
      await this.walletsService.createForUser(user.id);
      this.logger.log(`New user registered: ${phone}`);
    }

    if (!user.isActive) {
      throw new UnauthorizedException('Compte désactivé. Contactez le support.');
    }

    // Mark phone as verified
    if (!user.isPhoneVerified) {
      await this.usersService.markPhoneVerified(user.id);
      user.isPhoneVerified = true;
      if (user.kycLevel === 0) {
        await this.usersService.updateKycLevel(user.id, 1);
        user.kycLevel = 1;
      }
    }

    // Generate tokens
    const { accessToken, refreshToken } = await this.generateTokenPair(
      user.id, phone, user.kycLevel, ipAddress,
    );

    return {
      access_token: accessToken,
      refresh_token: refreshToken,
      is_new_user: isNewUser,
      user: this.serializeUser(user),
    };
  }

  // ── Refresh ─────────────────────────────────────────────────────────────────
  async refresh(rawRefreshToken: string, ipAddress?: string): Promise<{
    access_token: string;
    refresh_token: string;
  }> {
    const session = await this.findSessionByToken(rawRefreshToken);
    if (!session) {
      throw new UnauthorizedException('Session invalide ou expirée');
    }

    // Revoke old session (rotation — each refresh token is single-use)
    session.isRevoked = true;
    await this.sessionRepo.save(session);

    const user = session.user;
    const { accessToken, refreshToken } = await this.generateTokenPair(
      user.id, user.phone, user.kycLevel, ipAddress,
    );

    return { access_token: accessToken, refresh_token: refreshToken };
  }

  // ── Logout ──────────────────────────────────────────────────────────────────
  async logout(rawRefreshToken: string): Promise<void> {
    const session = await this.findSessionByToken(rawRefreshToken);
    if (session) {
      session.isRevoked = true;
      await this.sessionRepo.save(session);
    }
    // If no session found — treat as success (idempotent logout)
  }

  // ── Find session by token (O(log n) via index, not O(n) bcrypt loop) ────────
  private async findSessionByToken(rawToken: string): Promise<SessionEntity | null> {
    const prefix = rawToken.substring(0, 16);

    // First narrow by indexed prefix — typically returns 1 row
    const candidates = await this.sessionRepo.find({
      where: { tokenPrefix: prefix, isRevoked: false },
      relations: ['user'],
    });

    for (const session of candidates) {
      if (session.isExpired()) continue;
      if (await bcrypt.compare(rawToken, session.refreshToken)) {
        return session;
      }
    }
    return null;
  }

  // ── Token generation ────────────────────────────────────────────────────────
  private async generateTokenPair(
    userId: string,
    phone: string,
    kycLevel: number,
    ipAddress?: string,
  ): Promise<{ accessToken: string; refreshToken: string }> {
    const payload: JwtPayload = { sub: userId, phone, kyc_level: kycLevel };

    const accessToken = this.jwtService.sign(payload, {
      expiresIn: this.config.get('JWT_ACCESS_EXPIRES', '15m'),
      secret: this.config.get('JWT_ACCESS_SECRET'),
    });

    // Generate opaque refresh token
    const rawRefreshToken =
      `${userId}.${Date.now()}.${Math.random().toString(36).substring(2)}`;
    const hashedRefreshToken = await bcrypt.hash(rawRefreshToken, 10);

    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30);

    await this.sessionRepo.save(
      this.sessionRepo.create({
        userId,
        refreshToken: hashedRefreshToken,
        tokenPrefix: rawRefreshToken.substring(0, 16),
        ipAddress,
        expiresAt,
      }),
    );

    return { accessToken, refreshToken: rawRefreshToken };
  }

  private serializeUser(user: any) {
    return {
      id: user.id,
      phone: user.phone,
      full_name: user.fullName,
      email: user.email,
      kyc_status: user.kycStatus,
      kyc_level: user.kycLevel,
      is_phone_verified: user.isPhoneVerified,
      is_active: user.isActive,
      preferred_lang: user.preferredLang,
    };
  }
}
