import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/usecases/get_wallet_usecase.dart';
import 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  WalletCubit({
    required GetWalletUsecase getWallet,
    required GetTransactionsUsecase getTransactions,
  })  : _getWallet = getWallet,
        _getTransactions = getTransactions,
        super(const WalletInitial());

  final GetWalletUsecase _getWallet;
  final GetTransactionsUsecase _getTransactions;

  // ── Load wallet + recent transactions ─────────────────────────────────────
  Future<void> load() async {
    emit(const WalletLoading());
    await _fetchAll();
  }

  // ── Pull-to-refresh (keeps current data visible while refreshing) ─────────
  Future<void> refresh() async {
    if (state is WalletLoaded) {
      emit((state as WalletLoaded).copyWith(isRefreshing: true));
    }
    await _fetchAll();
  }

  // ── Toggle balance visibility ─────────────────────────────────────────────
  void toggleBalanceVisibility() {
    if (state is WalletLoaded) {
      final current = state as WalletLoaded;
      emit(current.copyWith(isBalanceVisible: !current.isBalanceVisible));
    }
  }

  // ── Update balance after a transfer (optimistic update) ───────────────────
  void deductBalance(int amountDzd, int feeDzd) {
    if (state is! WalletLoaded) return;
    final current = state as WalletLoaded;
    final oldWallet = current.wallet;
    final newBalance = (oldWallet.balanceCentimes - (amountDzd + feeDzd) * 100)
        .clamp(0, double.maxFinite.toInt());

    final updatedWallet = WalletEntity(
      id: oldWallet.id,
      balanceCentimes: newBalance,
      currency: oldWallet.currency,
      status: oldWallet.status,
      cardNumber: oldWallet.cardNumber,
      dailySpentDzd: oldWallet.dailySpentDzd + amountDzd + feeDzd,
      dailyLimitDzd: oldWallet.dailyLimitDzd,
      dailyRemainingDzd:
          (oldWallet.dailyRemainingDzd - amountDzd - feeDzd).clamp(0, oldWallet.dailyLimitDzd),
    );

    emit(
      current.copyWith(
        stats: WalletStatsEntity(
          wallet: updatedWallet,
          monthlyReceivedDzd: current.stats.monthlyReceivedDzd,
          monthlySpentDzd: current.stats.monthlySpentDzd + amountDzd + feeDzd,
          txCount: current.stats.txCount + 1,
        ),
      ),
    );
  }

  // ── Private ───────────────────────────────────────────────────────────────
  Future<void> _fetchAll() async {
    final walletResult = await _getWallet();
    if (walletResult.isLeft()) {
      final failure = walletResult.fold((f) => f, (_) => null)!;
      emit(WalletError(message: failure.message));
      return;
    }
    final stats = walletResult.getOrElse(() => throw StateError('unreachable'));

    final txResult = await _getTransactions(
      const GetTransactionsParams(page: 1, limit: 10),
    );
    final transactions = txResult.fold(
      (_) => <TransactionEntity>[],
      (txns) => txns,
    );

    emit(WalletLoaded(
      stats: stats,
      recentTransactions: transactions,
    ));
  }
}


