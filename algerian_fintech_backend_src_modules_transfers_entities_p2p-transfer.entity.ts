import {
  Entity, PrimaryGeneratedColumn, Column, CreateDateColumn,
  ManyToOne, JoinColumn, OneToOne, Check,
} from 'typeorm';
import { WalletEntity } from '../../wallets/entities/wallet.entity';
import { TransactionEntity } from '../../wallets/entities/transaction.entity';

export enum TransferStatus {
  PENDING   = 'pending',
  COMPLETED = 'completed',
  FAILED    = 'failed',
}

@Entity('p2p_transfers')
@Check(`"from_wallet_id" != "to_wallet_id"`)
export class P2pTransferEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'from_wallet_id' })
  fromWalletId: string;

  @ManyToOne(() => WalletEntity)
  @JoinColumn({ name: 'from_wallet_id' })
  fromWallet: WalletEntity;

  @Column({ name: 'to_wallet_id' })
  toWalletId: string;

  @ManyToOne(() => WalletEntity)
  @JoinColumn({ name: 'to_wallet_id' })
  toWallet: WalletEntity;

  @Column({ name: 'debit_tx_id', nullable: true })
  debitTxId?: string;

  @OneToOne(() => TransactionEntity)
  @JoinColumn({ name: 'debit_tx_id' })
  debitTransaction?: TransactionEntity;

  @Column({ name: 'credit_tx_id', nullable: true })
  creditTxId?: string;

  @OneToOne(() => TransactionEntity)
  @JoinColumn({ name: 'credit_tx_id' })
  creditTransaction?: TransactionEntity;

  // Amount in centimes
  @Column({ type: 'bigint' })
  amount: number;

  // Fee in centimes (default 10 DZD = 1000 centimes)
  @Column({ type: 'bigint', default: 1000 })
  fee: number;

  @Column({ type: 'text', nullable: true })
  note?: string;

  @Column({
    type: 'enum',
    enum: TransferStatus,
    default: TransferStatus.COMPLETED,
  })
  status: TransferStatus;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  get amountDzd(): number { return Math.floor(this.amount / 100); }
  get feeDzd(): number    { return Math.floor(this.fee / 100); }
  get totalDzd(): number  { return Math.floor((this.amount + this.fee) / 100); }
}
