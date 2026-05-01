import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/wallet_entity.dart';
import '../entities/transaction_entity.dart';
import '../repositories/wallet_repository.dart';

// ─── Get Wallet + Stats ────────────────────────────────────────────────────────
class GetWalletUsecase {
  const GetWalletUsecase(this._repository);
  final WalletRepository _repository;

  Future<Either<Failure, WalletStatsEntity>> call() =>
      _repository.getWalletWithStats();
}

// ─── Get Transactions ─────────────────────────────────────────────────────────
class GetTransactionsParams {
  const GetTransactionsParams({
    this.page = 1,
    this.limit = 20,
    this.category,
  });
  final int page;
  final int limit;
  final TxCategory? category;
}

class GetTransactionsUsecase {
  const GetTransactionsUsecase(this._repository);
  final WalletRepository _repository;

  Future<Either<Failure, List<TransactionEntity>>> call(
    GetTransactionsParams params,
  ) =>
      _repository.getTransactions(
        page: params.page,
        limit: params.limit,
        category: params.category,
      );
}
