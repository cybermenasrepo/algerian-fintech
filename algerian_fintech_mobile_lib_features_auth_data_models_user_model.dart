import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  const UserModel({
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

  @JsonKey(name: 'full_name')
  final String fullName;

  final String? email;

  @JsonKey(name: 'kyc_status')
  final String kycStatus;

  @JsonKey(name: 'kyc_level')
  final int kycLevel;

  @JsonKey(name: 'is_phone_verified')
  final bool isPhoneVerified;

  @JsonKey(name: 'is_active')
  final bool isActive;

  @JsonKey(name: 'preferred_lang')
  final String preferredLang;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserEntity toEntity() => UserEntity(
        id: id,
        phone: phone,
        fullName: fullName,
        email: email,
        kycStatus: _mapKycStatus(kycStatus),
        kycLevel: kycLevel,
        isPhoneVerified: isPhoneVerified,
        isActive: isActive,
        preferredLang: preferredLang,
      );

  static KycStatus _mapKycStatus(String raw) => switch (raw) {
        'approved' => KycStatus.approved,
        'submitted' => KycStatus.submitted,
        'rejected'  => KycStatus.rejected,
        _           => KycStatus.pending,
      };
}
