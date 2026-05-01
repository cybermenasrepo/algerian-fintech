import 'package:equatable/equatable.dart';

enum WalletStatus { active, frozen, suspended, closed }

class WalletEntity extends Equatable {
  const WalletEntity({
    required this.id,
    required this.balanceCentimes,
    required this.currency,
    required this.status,
    this.cardNumber,
    required this.dailySpentDzd,
    required this.dailyLimitDzd,
    required this.dailyRemainingDzd,
  });

  final String id;
  final int balanceCentimes;
  final String currency;
  final WalletStatus status;
  final String? cardNumber;
  final int dailySpentDzd;
  final int dailyLimitDzd;
  final int dailyRemainingDzd;

  int get balanceDzd => balanceCentimes ~/ 100;
  bool get isActive => status == WalletStatus.active;

  @override
  List<Object?> get props =>
      [id, balanceCentimes, status, cardNumber, dailySpentDzd];
}

class WalletStatsEntity extends Equatable {
  const WalletStatsEntity({
    required this.wallet,
    required this.monthlyReceivedDzd,
    required this.monthlySpentDzd,
    required this.txCount,
  });

  final WalletEntity wallet;
  final int monthlyReceivedDzd;
  final int monthlySpentDzd;
  final int txCount;

  @override
  List<Object?> get props =>
      [wallet, monthlyReceivedDzd, monthlySpentDzd, txCount];
}
