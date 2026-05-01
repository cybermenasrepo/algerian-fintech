import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/transaction_entity.dart';

part 'transaction_model.g.dart';

@JsonSerializable()
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.category,
    required this.amountDzd,
    required this.feeDzd,
    required this.balanceAfterDzd,
    required this.reference,
    this.description,
    required this.status,
    required this.createdAt,
    this.metadata = const {},
  });

  final String id;
  final String type;
  final String category;

  @JsonKey(name: 'amount_dzd')
  final int amountDzd;

  @JsonKey(name: 'fee_dzd')
  final int feeDzd;

  @JsonKey(name: 'balance_after_dzd')
  final int balanceAfterDzd;

  final String reference;
  final String? description;
  final String status;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  final Map<String, dynamic> metadata;

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionModelToJson(this);

  TransactionEntity toEntity() => TransactionEntity(
        id: id,
        type: _mapType(type),
        category: _mapCategory(category),
        amountDzd: amountDzd,
        feeDzd: feeDzd,
        balanceAfterDzd: balanceAfterDzd,
        reference: reference,
        description: description,
        status: _mapStatus(status),
        createdAt: createdAt,
        metadata: metadata,
      );

  static TxType _mapType(String s) =>
      s == 'credit' ? TxType.credit : TxType.debit;

  static TxCategory _mapCategory(String s) => switch (s) {
        'p2p_send'    => TxCategory.p2pSend,
        'p2p_receive' => TxCategory.p2pReceive,
        'bill'        => TxCategory.bill,
        'qr_pay'      => TxCategory.qrPay,
        'recharge'    => TxCategory.recharge,
        'fee'         => TxCategory.fee,
        _             => TxCategory.refund,
      };

  static TxStatus _mapStatus(String s) => switch (s) {
        'pending'  => TxStatus.pending,
        'failed'   => TxStatus.failed,
        'reversed' => TxStatus.reversed,
        _          => TxStatus.completed,
      };
}
