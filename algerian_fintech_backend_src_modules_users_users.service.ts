import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { UserEntity, KycStatus } from './entities/user.entity';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(UserEntity)
    private readonly userRepo: Repository<UserEntity>,
  ) {}

  async findById(id: string): Promise<UserEntity | null> {
    return this.userRepo.findOne({ where: { id } });
  }

  async findByPhone(phone: string): Promise<UserEntity | null> {
    return this.userRepo.findOne({ where: { phone } });
  }

  async findByPhoneOrFail(phone: string): Promise<UserEntity> {
    const user = await this.findByPhone(phone);
    if (!user) throw new NotFoundException(`Utilisateur introuvable: ${phone}`);
    return user;
  }

  async create(data: { phone: string; fullName?: string }): Promise<UserEntity> {
    const user = this.userRepo.create({
      phone: data.phone,
      fullName: data.fullName ?? 'Utilisateur SELEK',
      isPhoneVerified: false,
      kycLevel: 0,
      kycStatus: KycStatus.PENDING,
      preferredLang: 'fr',
    });
    return this.userRepo.save(user);
  }

  async markPhoneVerified(id: string): Promise<void> {
    await this.userRepo.update(id, { isPhoneVerified: true });
  }

  async updateKycLevel(id: string, level: number): Promise<void> {
    await this.userRepo.update(id, { kycLevel: level });
  }

  async updateProfile(
    id: string,
    data: { fullName?: string; email?: string; preferredLang?: string },
  ): Promise<UserEntity> {
    await this.userRepo.update(id, data);
    return this.findById(id) as Promise<UserEntity>;
  }

  async updateFcmToken(id: string, token: string): Promise<void> {
    await this.userRepo.update(id, { fcmToken: token });
  }

  serializePublic(user: UserEntity) {
    return {
      id: user.id,
      phone: user.phone,
      full_name: user.fullName,
      email: user.email ?? null,
      initials: user.initials,
      kyc_status: user.kycStatus,
      kyc_level: user.kycLevel,
      is_phone_verified: user.isPhoneVerified,
      is_active: user.isActive,
      preferred_lang: user.preferredLang,
    };
  }
}
