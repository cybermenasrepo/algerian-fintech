import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/send_otp_usecase.dart'
    show SendOtpUsecase, VerifyOtpUsecase, VerifyOtpParams;
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required SendOtpUsecase sendOtp,
    required VerifyOtpUsecase verifyOtp,
    required AuthRepository repository,
  })  : _sendOtp = sendOtp,
        _verifyOtp = verifyOtp,
        _repository = repository,
        super(const AuthInitial()) {
    on<AuthCheckSessionRequested>(_onCheckSession);
    on<AuthSendOtpRequested>(_onSendOtp);
    on<AuthVerifyOtpRequested>(_onVerifyOtp);
    on<AuthLogoutRequested>(_onLogout);
  }

  final SendOtpUsecase _sendOtp;
  final VerifyOtpUsecase _verifyOtp;
  final AuthRepository _repository;

  // ── Check Session (cold start) ───────────────────────────
  Future<void> _onCheckSession(
    AuthCheckSessionRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final hasSession = await _repository.hasSession;
    if (!hasSession) {
      return emit(const AuthUnauthenticated());
    }

    final result = await _repository.getCurrentUser();
    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (user)    => emit(AuthAuthenticated(user: user)),
    );
  }

  // ── Send OTP ─────────────────────────────────────────────
  Future<void> _onSendOtp(
    AuthSendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _sendOtp(event.phone);
    result.fold(
      (failure) => emit(AuthError(
        message: failure.message,
        retryAfterSeconds:
            failure is RateLimitFailure ? failure.retryAfterSeconds : null,
      )),
      (_) => emit(AuthOtpSent(phone: event.phone)),
    );
  }

  // ── Verify OTP ───────────────────────────────────────────
  Future<void> _onVerifyOtp(
    AuthVerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _verifyOtp(
      VerifyOtpParams(phone: event.phone, code: event.code),
    );

    result.fold(
      (failure) {
        if (failure is OtpFailure) {
          emit(AuthError(
            message: failure.message,
            attemptsRemaining: failure.attemptsRemaining,
          ));
        } else {
          emit(AuthError(message: failure.message));
        }
      },
      (user) => emit(AuthAuthenticated(user: user)),
    );
  }

  // ── Logout ───────────────────────────────────────────────
  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(const AuthUnauthenticated());
  }
}
