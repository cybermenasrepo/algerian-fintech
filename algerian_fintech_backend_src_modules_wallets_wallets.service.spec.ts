import { Test, TestingModule } from '@nestjs/testing';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { getRepositoryToken } from '@nestjs/typeorm';
import { DataSource, EntityManager } from 'typeorm';
import { WalletsService } from './wallets.service';
import { WalletEntity, WalletStatus } from './entities/wallet.entity';
import { TransactionEntity, TransactionCategory } from './entities/transaction.entity';

const mockWallet: Partial<WalletEntity> = {
  id: 'wallet-1',
  userId: 'user-1',
  balance: 5_000_000, // 50,000 DZD
  currency: 'DZD',
  status: WalletStatus.ACTIVE,
  dailySpent: 0,
  dailyLimit: 20_000_000,
  isActive: () => true,
  canDebit: (amt: number) => 5_000_000 >= amt && 0 + amt <= 20_000_000,
  balanceDzd: 50_000,
  dailyRemainingCentimes: 20_000_000,
};

describe('WalletsService', () => {
  let service: WalletsService;
  let mockEntityManager: jest.Mocked<Partial<EntityManager>>;

  beforeEach(async () => {
    mockEntityManager = {
      findOne: jest.fn().mockResolvedValue(mockWallet),
      save: jest.fn().mockImplementation((v) => Promise.resolve(v)),
      create: jest.fn().mockImplementation((_, v) => v),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        WalletsService,
        {
          provide: getRepositoryToken(WalletEntity),
          useValue: {
            findOne: jest.fn().mockResolvedValue(mockWallet),
            create: jest.fn().mockImplementation((v) => v),
            save: jest.fn().mockImplementation((v) => Promise.resolve(v)),
            createQueryBuilder: jest.fn().mockReturnValue({
              select: jest.fn().mockReturnThis(),
              addSelect: jest.fn().mockReturnThis(),
              where: jest.fn().mockReturnThis(),
              andWhere: jest.fn().mockReturnThis(),
              getRawOne: jest.fn().mockResolvedValue({ total: '0', count: '0' }),
            }),
          },
        },
        {
          provide: getRepositoryToken(TransactionEntity),
          useValue: {
            createQueryBuilder: jest.fn().mockReturnValue({
              select: jest.fn().mockReturnThis(),
              addSelect: jest.fn().mockReturnThis(),
              where: jest.fn().mockReturnThis(),
              andWhere: jest.fn().mockReturnThis(),
              getRawOne: jest.fn().mockResolvedValue({ total: '500000', count: '5' }),
            }),
          },
        },
        {
          provide: DataSource,
          useValue: {
            transaction: jest.fn().mockImplementation((cb) =>
              cb(mockEntityManager),
            ),
          },
        },
      ],
    }).compile();

    service = module.get<WalletsService>(WalletsService);
  });

  describe('debit', () => {
    it('creates a debit transaction and reduces balance', async () => {
      const tx = await service.debit(
        'wallet-1',
        1_000_000, // 10,000 DZD
        1_000,     // 10 DZD fee
        TransactionCategory.P2P_SEND,
        'Test debit',
      );

      expect(mockEntityManager.save).toHaveBeenCalledTimes(2); // wallet + tx
      expect(tx.amount).toBe(1_000_000);
      expect(tx.fee).toBe(1_000);
    });

    it('throws NotFoundException when wallet not found', async () => {
      mockEntityManager.findOne = jest.fn().mockResolvedValue(null);

      await expect(
        service.debit('bad-id', 1000, 0, TransactionCategory.P2P_SEND, 'test'),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('createForUser', () => {
    it('returns existing wallet if already exists', async () => {
      const wallet = await service.createForUser('user-1');
      expect(wallet).toEqual(mockWallet);
    });
  });

  describe('serializeWallet', () => {
    it('converts centimes to DZD correctly', () => {
      const serialized = service.serializeWallet(mockWallet as WalletEntity);
      expect(serialized.balance_dzd).toBe(50_000);
      expect(serialized.balance_centimes).toBe(5_000_000);
    });
  });
});
