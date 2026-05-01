import {
  Entity, PrimaryGeneratedColumn, Column, CreateDateColumn,
  UpdateDateColumn, OneToOne, Index,
} from 'typeorm';
import { WalletEntity } from '../../wallets/entities/wallet.entity';

export enum KycStatus {
  PENDING   = 'pending',
  SUBMITTED = 'submitted',
  APPROVED  = 'approved',
  REJECTED  = 'rejected',
}

@Entity('users')
export class UserEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index({ unique: true })
  @Column({ length: 20 })
  phone: string;

  @Index({ unique: true, sparse: true })
  @Column({ nullable: true, length: 255 })
  email?: string;

  @Column({ name: 'full_name', length: 255 })
  fullName: string;

  @Column({ name: 'pin_hash', nullable: true })
  pinHash?: string;

  @Column({ name: 'is_active', default: true })
  isActive: boolean;

  @Column({ name: 'is_phone_verified', default: false })
  isPhoneVerified: boolean;

  @Column({
    name: 'kyc_status',
    type: 'enum',
    enum: KycStatus,
    default: KycStatus.PENDING,
  })
  kycStatus: KycStatus;

  @Column({ name: 'kyc_level', type: 'smallint', default: 0 })
  kycLevel: number;

  @Column({ name: 'preferred_lang', length: 5, default: 'fr' })
  preferredLang: string;

  @Column({ name: 'fcm_token', nullable: true, type: 'text' })
  fcmToken?: string;

  @OneToOne(() => WalletEntity, (wallet) => wallet.user, { cascade: true })
  wallet?: WalletEntity;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  get initials(): string {
    const parts = this.fullName.trim().split(' ');
    if (parts.length >= 2) return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
    return this.fullName.substring(0, 2).toUpperCase();
  }
}
