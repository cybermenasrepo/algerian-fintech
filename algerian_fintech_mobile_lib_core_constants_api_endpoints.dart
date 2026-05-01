// ─── API Endpoints ────────────────────────────────────────────────────────────
// kDemoMode = true  → talks to http://10.0.2.2:3000/v1 (Android emulator)
// kDemoMode = false → talks to https://api.selekcash.com/v1 (production)
//
// For iOS simulator:  set API_BASE_URL=http://127.0.0.1:3000/v1
// For physical device: set API_BASE_URL=http://YOUR_LAN_IP:3000/v1
// ─────────────────────────────────────────────────────────────────────────────

const bool kDemoMode = true; // ← flip to false for production

abstract class ApiEndpoints {
  static String get baseUrl {
    if (!kDemoMode) return 'https://api.selekcash.com/v1';
    return const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:3000/v1',
    );
  }

  // ── Auth ─────────────────────────────────────────────────
  static const String sendOtp    = '/auth/send-otp';
  static const String verifyOtp  = '/auth/verify-otp';
  static const String refresh    = '/auth/refresh';
  static const String logout     = '/auth/logout';
  static const String setPin     = '/auth/set-pin';
  static const String verifyPin  = '/auth/verify-pin';

  // ── Health ────────────────────────────────────────────────
  static const String health     = '/health';

  // ── Users ─────────────────────────────────────────────────
  static const String me         = '/users/me';
  static const String userSearch = '/users/search';

  // ── Wallet ────────────────────────────────────────────────
  static const String wallet      = '/wallet';
  static const String walletStats = '/wallet/stats';

  // ── Transfers ─────────────────────────────────────────────
  static const String transfers  = '/transfers';

  // ── Bills ─────────────────────────────────────────────────
  static const String billProviders = '/bills/providers';
  static const String billValidate  = '/bills/validate';
  static const String billPay       = '/bills/pay';

  // ── QR ────────────────────────────────────────────────────
  static const String qrGenerate = '/qr/generate';
  static const String qrScan     = '/qr/scan';

  // ── Transactions ──────────────────────────────────────────
  static const String transactions      = '/transactions';
  static const String transactionExport = '/transactions/export/pdf';

  // ── Notifications ─────────────────────────────────────────
  static const String notifications = '/notifications';

  // ── KYC ───────────────────────────────────────────────────
  static const String kycSubmit = '/kyc/submit';
  static const String kycStatus = '/kyc/status';
}
