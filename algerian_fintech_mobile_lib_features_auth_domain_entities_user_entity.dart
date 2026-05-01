import 'package:equatable/equatable.dart';

enum KycStatus { pending, submitted, approved, rejected }

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.phone,
    required this.fullName,
    this.email,
    required this.kycStatus,
    required this.kycLevel,
    required this.isPhoneVerified,
    required this.isActive,
    required this.preferredLang,
  });

  final String id;
  final String phone;
  final String fullName;
  final String? email;
  final KycStatus kycStatus;
  final int kycLevel; // 0–3
  final bool isPhoneVerified;
  final bool isActive;
  final String preferredLang; // 'fr' | 'ar' | 'en'

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.substring(0, 2).toUpperCase();
  }

  bool get isKycApproved => kycStatus == KycStatus.approved;
  bool get canTransfer => isPhoneVerified && kycLevel >= 1;

  @override
  List<Object?> get props => [id, phone, fullName, email, kycStatus, kycLevel];
}
