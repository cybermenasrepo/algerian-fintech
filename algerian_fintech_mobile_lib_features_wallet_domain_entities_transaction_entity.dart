import 'package:equatable/equatable.dart';

enum TxType { credit, debit }

enum TxCategory {
  p2pSend,
  p2pReceive,
  bill,
  qrPay,
  recharge,
  fee,
  refund,
}

enum TxStatus { pending, completed, failed, reversed }

class TransactionEntity extends Equatable {
  const TransactionEntity({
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
  final TxType type;
  final TxCategory category;
  final int amountDzd;
  final int feeDzd;
  final int balanceAfterDzd;
  final String reference;
  final String? description;
  final TxStatus status;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  bool get isCredit => type == TxType.credit;
  bool get isDebit  => type == TxType.debit;

  /// Display name derived from category + metadata
  String get displayName {
    return switch (category) {
      TxCategory.p2pSend    => metadata['to_phone']?.toString() ?? 'Envoi',
      TxCategory.p2pReceive => description ?? 'Reçu',
      TxCategory.bill       => metadata['provider']?.toString() ?? 'Facture',
      TxCategory.qrPay      => metadata['merchant']?.toString() ?? 'QR Pay',
      TxCategory.recharge   => 'Recharge',
      TxCategory.fee        => 'Frais',
      TxCategory.refund     => 'Remboursement',
    };
  }

  @override
  List<Object?> get props => [id, type, category, amountDzd, createdAt];
}
