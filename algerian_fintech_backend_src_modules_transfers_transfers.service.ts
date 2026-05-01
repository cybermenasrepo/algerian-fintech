import {
  Injectable, NotFoundException, BadRequestException, Logger,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, DataSource } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { P2pTransferEntity } from './entities/p2p-transfer.entity';
import { WalletsService } from '../wallets/wallets.service';
import { UsersService } from '../users/users.service';
import { WalletEntity } from '../wallets/entities/wallet.entity';
import { TransactionEntity, TransactionCategory } from '../wallets/entities/transaction.entity';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class TransfersService {
  private readonly logger = new Logger(TransfersService.name);
  private readonly FEE_CENTIMES: number;

  constructor(
    @InjectRepository(P2pTransferEntity)
    private readonly transferRepo: Repository<P2pTransferEntity>,
    private readonly walletsService: WalletsService,
    private readonly usersService: UsersService,
    private readonly dataSource: DataSource,
    private readonly config: ConfigService,
  ) {
    this.FEE_CENTIMES = this.config.get<number>('TRANSACTION_FEE_CENTIMES', 1000);
  }

  async create(
    senderUserId: string,
    toPhone: string,
    amountDzd: number,
    pin: string,
    note?: string,
  ) {
    // 1. Get sender wallet
    const senderWallet = await this.walletsService.getByUserId(senderUserId);

    // 2. Verify PIN
    await this.verifyPin(senderUserId, pin);

    // 3. Find recipient
    const recipient = await this.usersService.findByPhone(toPhone);
    if (!recipient) {
      throw new NotFoundException(
        `Aucun compte trouvé pour le numéro ${toPhone}`,
      );
    }
    if (recipient.id === senderUserId) {
      throw new BadRequestException('Vous ne pouvez pas vous envoyer de l\'argent');
    }

    const recipientWallet = await this.walletsService.getByUserId(recipient.id);
    const amountCentimes = amountDzd * 100;

    // 4. Execute atomic transfer
    return this.dataSource.transaction(async (manager) => {
      // Debit sender (amount + fee)
      const debitTx = await this.walletsService.debit(
        senderWallet.id,
        amountCentimes,
        this.FEE_CENTIMES,
        TransactionCategory.P2P_SEND,
        `Envoi à ${recipient.fullName}`,
        { to_phone: toPhone, note },
      );

      // Credit recipient (amount only — fee goes to platform)
      const creditTx = await this.walletsService.credit(
        recipientWallet.id,
        amountCentimes,
        TransactionCategory.P2P_RECEIVE,
        `Reçu de ${(await this.usersService.findById(senderUserId))?.fullName}`,
        { from_user_id: senderUserId, note },
      );

      // Record the transfer
      const transfer = manager.create(P2pTransferEntity, {
        fromWalletId: senderWallet.id,
        toWalletId: recipientWallet.id,
        debitTxId: debitTx.id,
        creditTxId: creditTx.id,
        amount: amountCentimes,
        fee: this.FEE_CENTIMES,
        note,
      });
      const saved = await manager.save(transfer);

      this.logger.log(
        `Transfer ${saved.id}: ${amountDzd} DZD from ${senderUserId} to ${recipient.id}`,
      );

      // Refresh sender wallet balance
      const updatedWallet = await this.walletsService.getByUserId(senderUserId);

      return {
        transfer_id: saved.id,
        reference: debitTx.reference,
        amount_dzd: amountDzd,
        fee_dzd: Math.floor(this.FEE_CENTIMES / 100),
        total_dzd: amountDzd + Math.floor(this.FEE_CENTIMES / 100),
        recipient: {
          full_name: recipient.fullName,
          phone: recipient.phone,
        },
        new_balance_dzd: updatedWallet.balanceDzd,
        status: 'completed',
        created_at: saved.createdAt,
      };
    });
  }

  private async verifyPin(userId: string, pin: string): Promise<void> {
    const user = await this.usersService.findById(userId);
    if (!user?.pinHash) {
      throw new BadRequestException('PIN non configuré. Veuillez créer votre PIN d\'abord.');
    }
    const valid = await bcrypt.compare(pin, user.pinHash);
    if (!valid) {
      throw new BadRequestException('PIN incorrect');
    }
  }

  async findById(id: string) {
    return this.transferRepo.findOne({
      where: { id },
      relations: ['fromWallet', 'toWallet'],
    });
  }
}
