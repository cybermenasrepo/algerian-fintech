import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { TransactionEntity } from '../wallets/entities/transaction.entity';
import { TransactionsController } from './transactions.controller';
import { WalletsModule } from '../wallets/wallets.module';

@Module({
  imports: [TypeOrmModule.forFeature([TransactionEntity]), WalletsModule],
  controllers: [TransactionsController],
})
export class TransactionsModule {}
