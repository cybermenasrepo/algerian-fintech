import {
  Entity, PrimaryGeneratedColumn, Column, CreateDateColumn,
  UpdateDateColumn, OneToOne, JoinColumn, OneToMany, Index,
} from 'typeorm';
import { UserEntity } from '../../users/entities/user.entity';
import { TransactionEntity } from './transaction.entity';

export enum WalletStatus {
  ACTIVE    = 'active',
  FROZEN    = 'frozen',
  SUSPENDED = 'suspended',
  CLOSED    = 'closed',
}

@Entity('wallets')
export class WalletEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index({ unique: true })
  @Column({ name: 'user_id' })
  userId: string;

  @OneToOne(() => UserEntity, (user) => user.wallet)
  @JoinColumn({ name: 'user_id' })
  user: UserEntity;

  // Balance stored in centimes to avoid floating point issues
  // 100 centimes = 1 DZD
  @Column({ type: 'bigint', default: 0 })
  balance: number;

  @Column({ length: 3, default: 'DZD' })
  currency: string;

  @Column({
    type: 'enum',
    enum: WalletStatus,
    default: WalletStatus.ACTIVE,
  })
  status: WalletStatus;

  @Column({ name: 'daily_spent', type: 'bigint', default: 0 })
  dailySpent: number;

  // 200,000 DZD = 20,000,000 centimes
  @Column({ name: 'daily_limit', type: 'bigint', default: 20_000_000 })
  dailyLimit: number;

  @Column({ name: 'card_number', length: 4, nullable: true })
  cardNumber?: string;

  @Column({ name: 'daily_reset_at', type: 'timestamptz', nullable: true })
  dailyResetAt?: Date;

  @OneToMany(() => TransactionEntity, (tx) => tx.wallet)
  transactions: TransactionEntity[];

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  // ── Computed helpers ─────────────────────────────────────────────────────
  get balanceDzd(): number {
    return Math.floor(this.balance / 100);
  }

  get dailyRemainingCentimes(): number {
    return Math.max(0, this.dailyLimit - this.dailySpent);
  }

  isActive(): boolean {
    return this.status === WalletStatus.ACTIVE;
  }

  canDebit(amountCentimes: number): boolean {
    return (
      this.isActive() &&
      this.balance >= amountCentimes &&
      this.dailySpent + amountCentimes <= this.dailyLimit
    );
  }
}
