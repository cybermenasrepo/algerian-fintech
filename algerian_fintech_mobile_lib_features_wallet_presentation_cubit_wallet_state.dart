import 'package:equatable/equatable.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/entities/transaction_entity.dart';

// ── States ────────────────────────────────────────────────────────────────────

abstract class WalletState extends Equatable {
  const WalletState();
  @override List<Object?> get props => [];
}

class WalletInitial extends WalletState {
  const WalletInitial();
}

class WalletLoading extends WalletState {
  const WalletLoading();
}

class WalletLoaded extends WalletState {
  const WalletLoaded({
    required this.stats,
    required this.recentTransactions,
    this.isBalanceVisible = true,
    this.isRefreshing = false,
  });

  final WalletStatsEntity stats;
  final List<TransactionEntity> recentTransactions;
  final bool isBalanceVisible;
  final bool isRefreshing;

  WalletEntity get wallet => stats.wallet;
  int get balanceDzd => stats.wallet.balanceDzd;

  WalletLoaded copyWith({
    WalletStatsEntity? stats,
    List<TransactionEntity>? recentTransactions,
    bool? isBalanceVisible,
    bool? isRefreshing,
  }) {
    return WalletLoaded(
      stats: stats ?? this.stats,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      isBalanceVisible: isBalanceVisible ?? this.isBalanceVisible,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props =>
      [stats, recentTransactions, isBalanceVisible, isRefreshing];
}

class WalletError extends WalletState {
  const WalletError({required this.message});
  final String message;
  @override List<Object?> get props => [message];
}
