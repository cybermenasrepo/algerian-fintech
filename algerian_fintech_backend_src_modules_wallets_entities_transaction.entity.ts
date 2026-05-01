import {
  Entity, PrimaryGeneratedColumn, Column, CreateDateColumn,
  ManyToOne, JoinColumn, Index, BeforeInsert,
} from 'typeorm';
import { WalletEntity } from './wallet.entity';

export enum TransactionType {
  CREDIT = 'credit',
  DEBIT  = 'debit',
}

export enum TransactionCategory {
  P2P_SEND    = 'p2p_send',
  P2P_RECEIVE = 'p2p_receive',
  BILL        = 'bill',
  QR_PAY      = 'qr_pay',
  RECHARGE    = 'recharge',
  FEE         = 'fee',
  REFUND      = 'refund',
}

export enum TransactionStatus {
  PENDING   = 'pending',
  COMPLETED = 'completed',
  FAILED    = 'failed',
  REVERSED  = 'reversed',
}

@Entity('transactions')
export class TransactionEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ name: 'wallet_id' })
  walletId: string;

  @ManyToOne(() => WalletEntity, (w) => w.transactions)
  @JoinColumn({ name: 'wallet_id' })
  wallet: WalletEntity;

  @Column({ type: 'enum', enum: TransactionType })
  type: TransactionType;

  @Column({ type: 'enum', enum: TransactionCategory })
  category: TransactionCategory;

  // All amounts in centimes — always positive
  @Column({ type: 'bigint' })
  amount: number;

  @Column({ type: 'bigint', default: 0 })
  fee: number;

  @Column({ name: 'balance_before', type: 'bigint' })
  balanceBefore: number;

  @Column({ name: 'balance_after', type: 'bigint' })
  balanceAfter: number;

  @Index({ unique: true })
  @Column({ length: 100 })
  reference: string;

  @Column({ name: 'external_ref', nullable: true, length: 255 })
  externalRef?: string;

  @Column({ type: 'text', nullable: true })
  description?: string;

  @Column({
    type: 'enum',
    enum: TransactionStatus,
    default: TransactionStatus.COMPLETED,
  })
  status: TransactionStatus;

  @Column({ type: 'jsonb', default: {} })
  metadata: Record<string, unknown>;

  @Index()
  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @BeforeInsert()
  generateReference() {
    if (!this.reference) {
      const date = new Date();
      const year = date.getFullYear();
      const rand = Math.random().toString(36).substring(2, 7).toUpperCase();
      this.reference = `TXN-${year}-${rand}`;
    }
  }

  get amountDzd(): number {
    return Math.floor(this.amount / 100);
  }

  get feeDzd(): number {
    return Math.floor(this.fee / 100);
  }
}
