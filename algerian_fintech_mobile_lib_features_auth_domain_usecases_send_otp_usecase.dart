import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

// ─── Send OTP ─────────────────────────────────────────────────────────────────

class SendOtpUsecase {
  const SendOtpUsecase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call(String phone) {
    final normalized = _normalizePhone(phone);
    if (!_isValidAlgerianPhone(normalized)) {
      return Future.value(
        Left(
          const ValidationFailure(
            message: 'Numéro de téléphone invalide',
            errors: {'phone': ['Le numéro doit être un numéro algérien valide']},
          ),
        ),
      );
    }
    return _repository.sendOtp(normalized);
  }

  String _normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.startsWith('0')) return '+213${digits.substring(1)}';
    if (!digits.startsWith('+')) return '+213$digits';
    return digits;
  }

  bool _isValidAlgerianPhone(String phone) =>
      RegExp(r'^\+213[567]\d{8}$').hasMatch(phone);
}

// ─── Verify OTP ───────────────────────────────────────────────────────────────

class VerifyOtpParams {
  const VerifyOtpParams({required this.phone, required this.code});
  final String phone;
  final String code;
}

class VerifyOtpUsecase {
  const VerifyOtpUsecase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserEntity>> call(VerifyOtpParams params) {
    if (params.code.length != 6 || int.tryParse(params.code) == null) {
      return Future.value(
        Left(
          const ValidationFailure(
            message: 'Code invalide',
            errors: {'code': ['Le code doit contenir 6 chiffres']},
          ),
        ),
      );
    }
    return _repository.verifyOtp(phone: params.phone, code: params.code);
  }
}
