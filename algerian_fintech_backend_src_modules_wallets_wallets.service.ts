import {
  Injectable, NotFoundException, BadRequestException,
  ConflictException, Logger,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, DataSource } from 'typeorm';
import { WalletEntity, WalletStatus } from './entities/wallet.entity';
import {
  TransactionEntity, TransactionType,
  TransactionCategory, TransactionStatus,
} from './entities/transaction.entity';

@Injectable()
export class WalletsService {
  private readonly logger = new Logger(WalletsService.name);

  constructor(
    @InjectRepository(WalletEntity)
    private readonly walletRepo: Repository<WalletEntity>,
    @InjectRepository(TransactionEntity)
    private readonly txRepo: Repository<TransactionEntity>,
    private readonly dataSource: DataSource,
  ) {}

  // ── Create wallet (called on user registration) ───────────────────────────
  async createForUser(userId: string): Promise<WalletEntity> {
    const existing = await this.walletRepo.findOne({ where: { userId } });
    if (existing) return existing;

    const wallet = this.walletRepo.create({
      userId,
      balance: 0,
      currency: 'DZD',
      status: WalletStatus.ACTIVE,
      cardNumber: Math.floor(1000 + Math.random() * 9000).toString(),
    });
    return this.walletRepo.save(wallet);
  }

  // ── Get wallet by userId ──────────────────────────────────────────────────
  async getByUserId(userId: string): Promise<WalletEntity> {
    const wallet = await this.walletRepo.findOne({ where: { userId } });
    if (!wallet) throw new NotFoundException('Portefeuille introuvable');
    return wallet;
  }

  async getByWalletId(id: string): Promise<WalletEntity> {
    const wallet = await this.walletRepo.findOne({ where: { id } });
    if (!wallet) throw new NotFoundException('Portefeuille introuvable');
    return wallet;
  }

  // ── Monthly stats ─────────────────────────────────────────────────────────
  async getMonthlyStats(userId: string): Promise<{
    totalReceived: number;
    totalSpent: number;
    txCount: number;
  }> {
    const wallet = await this.getByUserId(userId);
    const startOfMonth = new Date();
    startOfMonth.setDate(1);
    startOfMonth.setHours(0, 0, 0, 0);

    const [credits, debits] = await Promise.all([
      this.txRepo
        .createQueryBuilder('tx')
        .select('SUM(tx.amount)', 'total')
        .addSelect('COUNT(*)', 'count')
        .where('tx.wallet_id = :id', { id: wallet.id })
        .andWhere('tx.type = :type', { type: TransactionType.CREDIT })
        .andWhere('tx.status = :status', { status: TransactionStatus.COMPLETED })
        .andWhere('tx.created_at >= :start', { start: startOfMonth })
        .getRawOne(),
      this.txRepo
        .createQueryBuilder('tx')
        .select('SUM(tx.amount)', 'total')
        .addSelect('COUNT(*)', 'count')
        .where('tx.wallet_id = :id', { id: wallet.id })
        .andWhere('tx.type = :type', { type: TransactionType.DEBIT })
        .andWhere('tx.status = :status', { status: TransactionStatus.COMPLETED })
        .andWhere('tx.created_at >= :start', { start: startOfMonth })
        .getRawOne(),
    ]);

    return {
      totalReceived: parseInt(credits?.total ?? '0'),
      totalSpent: parseInt(debits?.total ?? '0'),
      txCount: parseInt(credits?.count ?? '0') + parseInt(debits?.count ?? '0'),
    };
  }

  // ── Debit wallet (atomic) ─────────────────────────────────────────────────
  async debit(
    walletId: string,
    amountCentimes: number,
    feeCentimes: number,
    category: TransactionCategory,
    description: string,
    metadata: Record<string, unknown> = {},
  ): Promise<TransactionEntity> {
    return this.dataSource.transaction(async (manager) => {
      // Lock the row for update
      const wallet = await manager.findOne(WalletEntity, {
        where: { id: walletId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!wallet) throw new NotFoundException('Portefeuille introuvable');
      if (!wallet.isActive()) {
        throw new BadRequestException('Portefeuille suspendu ou fermé');
      }

      const total = amountCentimes + feeCentimes;
      if (!wallet.canDebit(total)) {
        if (wallet.balance < total) {
          throw new BadRequestException(
            `Solde insuffisant. Solde actuel: ${wallet.balanceDzd} DZD`,
          );
        }
        throw new BadRequestException('Limite journalière atteinte');
      }

      const balanceBefore = wallet.balance;
      wallet.balance -= total;
      wallet.dailySpent += total;
      await manager.save(wallet);

      const tx = manager.create(TransactionEntity, {
        walletId,
        type: TransactionType.DEBIT,
        category,
        amount: amountCentimes,
        fee: feeCentimes,
        balanceBefore,
        balanceAfter: wallet.balance,
        description,
        status: TransactionStatus.COMPLETED,
        metadata,
      });
      return manager.save(tx);
    });
  }

  // ── Credit wallet (atomic) ────────────────────────────────────────────────
  async credit(
    walletId: string,
    amountCentimes: number,
    category: TransactionCategory,
    description: string,
    metadata: Record<string, unknown> = {},
  ): Promise<TransactionEntity> {
    return this.dataSource.transaction(async (manager) => {
      const wallet = await manager.findOne(WalletEntity, {
        where: { id: walletId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!wallet) throw new NotFoundException('Portefeuille introuvable');
      if (wallet.status === WalletStatus.CLOSED) {
        throw new BadRequestException('Portefeuille fermé');
      }

      const balanceBefore = wallet.balance;
      wallet.balance += amountCentimes;
      await manager.save(wallet);

      const tx = manager.create(TransactionEntity, {
        walletId,
        type: TransactionType.CREDIT,
        category,
        amount: amountCentimes,
        fee: 0,
        balanceBefore,
        balanceAfter: wallet.balance,
        description,
        status: TransactionStatus.COMPLETED,
        metadata,
      });
      return manager.save(tx);
    });
  }

  serializeWallet(wallet: WalletEntity) {
    return {
      id: wallet.id,
      balance_centimes: wallet.balance,
      balance_dzd: wallet.balanceDzd,
      currency: wallet.currency,
      status: wallet.status,
      card_number: wallet.cardNumber,
      daily_spent_dzd: Math.floor(wallet.dailySpent / 100),
      daily_limit_dzd: Math.floor(wallet.dailyLimit / 100),
      daily_remaining_dzd: Math.floor(wallet.dailyRemainingCentimes / 100),
    };
  }
}
