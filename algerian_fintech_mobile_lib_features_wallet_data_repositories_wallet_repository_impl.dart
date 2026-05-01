import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_datasource.dart';

class WalletRepositoryImpl implements WalletRepository {
  const WalletRepositoryImpl({required this.remote});

  final WalletRemoteDatasource remote;

  @override
  Future<Either<Failure, WalletStatsEntity>> getWalletWithStats() async {
    try {
      final model = await remote.getWalletStats();
      return right(WalletStatsEntity(
        wallet: model.wallet.toEntity(),
        monthlyReceivedDzd: model.monthly.totalReceivedDzd,
        monthlySpentDzd: model.monthly.totalSpentDzd,
        txCount: model.monthly.txCount,
      ));
    } on NetworkException catch (e) {
      return left(NetworkFailure(message: e.message));
    } on UnauthorizedException {
      return left(const UnauthorizedFailure());
    } on ServerException catch (e) {
      return left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions({
    int page = 1,
    int limit = 20,
    TxCategory? category,
  }) async {
    try {
      final models = await remote.getTransactions(
        page: page,
        limit: limit,
        category: category,
      );
      return right(models.map((m) => m.toEntity()).toList());
    } on NetworkException catch (e) {
      return left(NetworkFailure(message: e.message));
    } on UnauthorizedException {
      return left(const UnauthorizedFailure());
    } on ServerException catch (e) {
      return left(ServerFailure(message: e.message));
    }
  }
}
