import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/wallet_entity.dart';

part 'wallet_model.g.dart';

@JsonSerializable()
class WalletModel {
  const WalletModel({
    required this.id,
    required this.balanceCentimes,
    required this.balanceDzd,
    required this.currency,
    required this.status,
    this.cardNumber,
    required this.dailySpentDzd,
    required this.dailyLimitDzd,
    required this.dailyRemainingDzd,
  });

  final String id;

  @JsonKey(name: 'balance_centimes')
  final int balanceCentimes;

  @JsonKey(name: 'balance_dzd')
  final int balanceDzd;

  final String currency;
  final String status;

  @JsonKey(name: 'card_number')
  final String? cardNumber;

  @JsonKey(name: 'daily_spent_dzd')
  final int dailySpentDzd;

  @JsonKey(name: 'daily_limit_dzd')
  final int dailyLimitDzd;

  @JsonKey(name: 'daily_remaining_dzd')
  final int dailyRemainingDzd;

  factory WalletModel.fromJson(Map<String, dynamic> json) =>
      _$WalletModelFromJson(json);
  Map<String, dynamic> toJson() => _$WalletModelToJson(this);

  WalletEntity toEntity() => WalletEntity(
        id: id,
        balanceCentimes: balanceCentimes,
        currency: currency,
        status: _mapStatus(status),
        cardNumber: cardNumber,
        dailySpentDzd: dailySpentDzd,
        dailyLimitDzd: dailyLimitDzd,
        dailyRemainingDzd: dailyRemainingDzd,
      );

  static WalletStatus _mapStatus(String s) => switch (s) {
        'frozen'    => WalletStatus.frozen,
        'suspended' => WalletStatus.suspended,
        'closed'    => WalletStatus.closed,
        _           => WalletStatus.active,
      };
}

@JsonSerializable()
class WalletStatsModel {
  const WalletStatsModel({
    required this.wallet,
    required this.monthly,
  });

  final WalletModel wallet;
  final MonthlyStatsModel monthly;

  factory WalletStatsModel.fromJson(Map<String, dynamic> json) =>
      _$WalletStatsModelFromJson(json);
  Map<String, dynamic> toJson() => _$WalletStatsModelToJson(this);

  WalletStatsEntity toEntity() => WalletStatsEntity(
        wallet: wallet.toEntity(),
        monthlyReceivedDzd: monthly.totalReceivedDzd,
        monthlySpentDzd: monthly.totalSpentDzd,
        txCount: monthly.txCount,
      );
}

@JsonSerializable()
class MonthlyStatsModel {
  const MonthlyStatsModel({
    required this.totalReceivedDzd,
    required this.totalSpentDzd,
    required this.txCount,
  });

  @JsonKey(name: 'total_received_dzd')
  final int totalReceivedDzd;

  @JsonKey(name: 'total_spent_dzd')
  final int totalSpentDzd;

  @JsonKey(name: 'tx_count')
  final int txCount;

  factory MonthlyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$MonthlyStatsModelFromJson(json);
  Map<String, dynamic> toJson() => _$MonthlyStatsModelToJson(this);
}
