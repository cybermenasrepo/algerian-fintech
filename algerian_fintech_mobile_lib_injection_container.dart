import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'core/network/dio_client.dart';
import 'core/storage/secure_storage.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/send_otp_usecase.dart'
    show SendOtpUsecase, VerifyOtpUsecase;
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'features/wallet/data/repositories/wallet_repository_impl.dart';
import 'features/wallet/domain/repositories/wallet_repository.dart';
import 'features/wallet/domain/usecases/get_wallet_usecase.dart';
import 'features/wallet/presentation/cubit/wallet_cubit.dart';
import 'router/app_router.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ── External ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );

  // ── Core ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SecureStorage>(
    () => SecureStorage(sl<FlutterSecureStorage>()),
  );

  sl.registerLazySingleton<Dio>(
    () => DioClient.create(
      storage: sl<SecureStorage>(),
      onSessionExpired: () => sl<AuthBloc>().add(const AuthLogoutRequested()),
    ),
  );

  // ── Auth — Data ───────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remote: sl(), storage: sl()),
  );
  sl.registerLazySingleton(() => SendOtpUsecase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => VerifyOtpUsecase(sl<AuthRepository>()));
  sl.registerSingleton<AuthBloc>(
    AuthBloc(
      sendOtp: sl<SendOtpUsecase>(),
      verifyOtp: sl<VerifyOtpUsecase>(),
      repository: sl<AuthRepository>(),
    ),
  );

  // ── Wallet — Data ─────────────────────────────────────────────────────────
  sl.registerLazySingleton<WalletRemoteDatasource>(
    () => WalletRemoteDatasourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(remote: sl()),
  );
  sl.registerLazySingleton(() => GetWalletUsecase(sl<WalletRepository>()));
  sl.registerLazySingleton(
    () => GetTransactionsUsecase(sl<WalletRepository>()),
  );

  // WalletCubit is a factory — fresh instance per screen mount
  sl.registerFactory(
    () => WalletCubit(
      getWallet: sl<GetWalletUsecase>(),
      getTransactions: sl<GetTransactionsUsecase>(),
    ),
  );

  // ── Router ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => createRouter(sl<AuthBloc>()));
}
