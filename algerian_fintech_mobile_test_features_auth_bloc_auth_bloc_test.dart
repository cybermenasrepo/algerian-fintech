import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:selek_cash/core/errors/failures.dart';
import 'package:selek_cash/features/auth/domain/entities/user_entity.dart';
import 'package:selek_cash/features/auth/domain/repositories/auth_repository.dart';
import 'package:selek_cash/features/auth/domain/usecases/send_otp_usecase.dart';
import 'package:selek_cash/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:selek_cash/features/auth/presentation/bloc/auth_event.dart';
import 'package:selek_cash/features/auth/presentation/bloc/auth_state.dart';

// ── Mocks ──────────────────────────────────────────────────────────────────────
class MockAuthRepository extends Mock implements AuthRepository {}
class MockSendOtpUsecase extends Mock implements SendOtpUsecase {}
class MockVerifyOtpUsecase extends Mock implements VerifyOtpUsecase {}

// ── Fakes ─────────────────────────────────────────────────────────────────────
class FakeVerifyOtpParams extends Fake implements VerifyOtpParams {}

void main() {
  late MockAuthRepository mockRepo;
  late MockSendOtpUsecase mockSendOtp;
  late MockVerifyOtpUsecase mockVerifyOtp;

  const testPhone = '+213550123456';
  const testCode  = '482917';
  const testUser = UserEntity(
    id: 'user-1',
    phone: testPhone,
    fullName: 'Amine Meziane',
    kycStatus: KycStatus.approved,
    kycLevel: 2,
    isPhoneVerified: true,
    isActive: true,
    preferredLang: 'fr',
  );

  setUpAll(() {
    registerFallbackValue(FakeVerifyOtpParams());
  });

  setUp(() {
    mockRepo      = MockAuthRepository();
    mockSendOtp   = MockSendOtpUsecase();
    mockVerifyOtp = MockVerifyOtpUsecase();
  });

  AuthBloc buildBloc() => AuthBloc(
        sendOtp: mockSendOtp,
        verifyOtp: mockVerifyOtp,
        repository: mockRepo,
      );

  group('AuthCheckSessionRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Authenticated] when session exists',
      build: () {
        when(() => mockRepo.hasSession).thenAnswer((_) async => true);
        when(() => mockRepo.getCurrentUser())
            .thenAnswer((_) async => const Right(testUser));
        return buildBloc();
      },
      act: (b) => b.add(const AuthCheckSessionRequested()),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(user: testUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Unauthenticated] when no session',
      build: () {
        when(() => mockRepo.hasSession).thenAnswer((_) async => false);
        return buildBloc();
      },
      act: (b) => b.add(const AuthCheckSessionRequested()),
      expect: () => [
        const AuthLoading(),
        const AuthUnauthenticated(),
      ],
    );
  });

  group('AuthSendOtpRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, OtpSent] on success',
      build: () {
        when(() => mockSendOtp(any()))
            .thenAnswer((_) async => const Right(unit));
        return buildBloc();
      },
      act: (b) => b.add(const AuthSendOtpRequested(testPhone)),
      expect: () => [
        const AuthLoading(),
        const AuthOtpSent(phone: testPhone),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Error] on network failure',
      build: () {
        when(() => mockSendOtp(any())).thenAnswer(
            (_) async => const Left(NetworkFailure()));
        return buildBloc();
      },
      act: (b) => b.add(const AuthSendOtpRequested(testPhone)),
      expect: () => [
        const AuthLoading(),
        isA<AuthError>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Error] on rate limit',
      build: () {
        when(() => mockSendOtp(any())).thenAnswer(
            (_) async =>
                const Left(RateLimitFailure(retryAfterSeconds: 3600)));
        return buildBloc();
      },
      act: (b) => b.add(const AuthSendOtpRequested(testPhone)),
      expect: () => [
        const AuthLoading(),
        isA<AuthError>().having(
            (e) => e.retryAfterSeconds, 'retryAfterSeconds', 3600),
      ],
    );
  });

  group('AuthVerifyOtpRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Authenticated] on valid OTP',
      build: () {
        when(() => mockVerifyOtp(any()))
            .thenAnswer((_) async => const Right(testUser));
        return buildBloc();
      },
      act: (b) => b.add(
        const AuthVerifyOtpRequested(phone: testPhone, code: testCode),
      ),
      expect: () => [
        const AuthLoading(),
        const AuthAuthenticated(user: testUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Error] on wrong OTP',
      build: () {
        when(() => mockVerifyOtp(any())).thenAnswer(
            (_) async => const Left(OtpFailure(
                  message: 'Code incorrect',
                  attemptsRemaining: 2,
                )));
        return buildBloc();
      },
      act: (b) => b.add(
        const AuthVerifyOtpRequested(phone: testPhone, code: '000000'),
      ),
      expect: () => [
        const AuthLoading(),
        isA<AuthError>().having(
            (e) => e.attemptsRemaining, 'attemptsRemaining', 2),
      ],
    );
  });

  group('AuthLogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Unauthenticated] after logout',
      build: () {
        when(() => mockRepo.logout())
            .thenAnswer((_) async => const Right(unit));
        return buildBloc();
      },
      act: (b) => b.add(const AuthLogoutRequested()),
      expect: () => [const AuthUnauthenticated()],
    );
  });
}
