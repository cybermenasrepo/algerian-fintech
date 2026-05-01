import { Controller, Get, Query, UseGuards, ParseIntPipe, DefaultValuePipe, Param } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator';
import { TransactionEntity, TransactionCategory } from '../wallets/entities/transaction.entity';
import { WalletsService } from '../wallets/wallets.service';

@Controller('transactions')
@UseGuards(JwtAuthGuard)
export class TransactionsController {
  constructor(
    @InjectRepository(TransactionEntity)
    private readonly txRepo: Repository<TransactionEntity>,
    private readonly walletsService: WalletsService,
  ) {}

  @Get()
  async findAll(
    @CurrentUser() user: JwtPayload,
    @Query('page', new DefaultValuePipe(1), ParseIntPipe) page: number,
    @Query('limit', new DefaultValuePipe(20), ParseIntPipe) limit: number,
    @Query('category') category?: TransactionCategory,
  ) {
    const wallet = await this.walletsService.getByUserId(user.sub);
    const skip = (page - 1) * Math.min(limit, 50);

    const qb = this.txRepo
      .createQueryBuilder('tx')
      .where('tx.wallet_id = :walletId', { walletId: wallet.id })
      .orderBy('tx.created_at', 'DESC')
      .skip(skip)
      .take(Math.min(limit, 50));

    if (category) {
      qb.andWhere('tx.category = :category', { category });
    }

    const [items, total] = await qb.getManyAndCount();

    return {
      items: items.map((tx) => ({
        id: tx.id,
        type: tx.type,
        category: tx.category,
        amount_dzd: tx.amountDzd,
        fee_dzd: tx.feeDzd,
        balance_after_dzd: Math.floor(tx.balanceAfter / 100),
        reference: tx.reference,
        description: tx.description,
        status: tx.status,
        metadata: tx.metadata,
        created_at: tx.createdAt,
      })),
      meta: {
        total,
        page,
        limit: Math.min(limit, 50),
        total_pages: Math.ceil(total / Math.min(limit, 50)),
      },
    };
  }

  @Get(':id')
  async findOne(@Param('id') id: string, @CurrentUser() user: JwtPayload) {
    const wallet = await this.walletsService.getByUserId(user.sub);
    return this.txRepo.findOne({
      where: { id, walletId: wallet.id },
    });
  }
}
