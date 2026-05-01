# SELEK Cash — Technical Specification
**Version 1.0 — May 2026**
*Portefeuille Numérique de l'Algérie*

---

## Table of Contents
1. [Architecture Overview](#1-architecture-overview)
2. [Flutter App Structure](#2-flutter-app-structure)
3. [Backend Design](#3-backend-design)
4. [Database Schema](#4-database-schema)
5. [REST API Endpoints](#5-rest-api-endpoints)
6. [Authentication Flow — Twilio](#6-authentication-flow--twilio)
7. [SATIM Integration Strategy](#7-satim-integration-strategy)
8. [Design System](#8-design-system)
9. [Development Roadmap](#9-development-roadmap)

---

## 1. Architecture Overview

### Stack Decision

| Layer | Technology | Rationale |
|---|---|---|
| Mobile | Flutter 3.x (Dart) | Single codebase for iOS + Android, excellent for fintech UI |
| State Management | BLoC + Cubit | Industry standard for fintech — predictable, testable |
| Navigation | GoRouter 13.x | Declarative, deep linking, auth-aware guards |
| HTTP Client | Dio + Retrofit | Type-safe API calls, interceptors for JWT refresh |
| Local Storage | Hive + flutter_secure_storage | Hive for non-sensitive cache, secure storage for tokens/PIN |
| Backend | NestJS (Node.js + TypeScript) | Enterprise-grade, modular, decorator-based, excellent DX |
| Database | PostgreSQL 16 | Relational integrity for financial transactions, JSONB for metadata |
| Cache / OTP | Redis 7 | OTP TTL, session management, rate limiting |
| Auth | Twilio Verify + JWT | OTP via SMS, RS256 JWT with refresh rotation |
| File Storage | AWS S3 (or Cloudflare R2) | KYC document uploads |
| Deployment | Docker + Railway / Render | Simple containerized deployment for Algeria region |

### System Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        Flutter App                               │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────────┐   │
│  │  BLoC    │  │GoRouter  │  │   Dio    │  │Secure Storage│   │
│  │ /Cubit   │  │  Guards  │  │Interceptor│  │ (JWT / PIN)  │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────────┘   │
└────────────────────────────────┬────────────────────────────────┘
                                 │ HTTPS / REST
┌────────────────────────────────▼────────────────────────────────┐
│                     NestJS API Gateway                           │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────────┐   │
│  │Auth Guard│  │Rate Limit│  │  Logger  │  │  Validation  │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────────┘   │
│                                                                  │
│  /auth  /wallet  /transfer  /bills  /qr  /kyc  /notifications  │
└──────┬─────────────────────────────────────────────────┬────────┘
       │                                                  │
┌──────▼──────┐  ┌──────────────┐             ┌──────────▼──────┐
│ PostgreSQL  │  │    Redis     │             │   Twilio Verify  │
│ (main data) │  │ (OTP/cache)  │             │   (SMS OTP)      │
└─────────────┘  └──────────────┘             └─────────────────┘
```

---

## 2. Flutter App Structure

### Folder Structure (Clean Architecture)

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart          # Design tokens
│   │   ├── app_typography.dart      # Text styles
│   │   └── api_endpoints.dart       # Base URLs & paths
│   ├── errors/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── network/
│   │   ├── dio_client.dart          # Dio + interceptors
│   │   └── jwt_interceptor.dart     # Auto token refresh
│   ├── storage/
│   │   ├── secure_storage.dart      # flutter_secure_storage wrapper
│   │   └── hive_storage.dart        # Local cache
│   └── utils/
│       ├── currency_formatter.dart  # DZD formatting
│       └── validators.dart
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   ├── user_model.dart
│   │   │   │   └── token_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart    # abstract
│   │   │   └── usecases/
│   │   │       ├── send_otp_usecase.dart
│   │   │       ├── verify_otp_usecase.dart
│   │   │       └── logout_usecase.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── auth_bloc.dart
│   │       │   ├── auth_event.dart
│   │       │   └── auth_state.dart
│   │       └── pages/
│   │           ├── splash_page.dart
│   │           ├── onboarding_page.dart
│   │           ├── login_page.dart
│   │           └── otp_page.dart
│   │
│   ├── wallet/
│   │   └── ...   (same pattern: data/domain/presentation)
│   ├── transfer/
│   │   └── ...
│   ├── bills/
│   │   └── ...
│   ├── qr_pay/
│   │   └── ...
│   ├── history/
│   │   └── ...
│   └── kyc/
│       └── ...
│
├── shared/
│   ├── widgets/
│   │   ├── selek_button.dart        # Primary / Ghost buttons
│   │   ├── selek_card.dart          # Balance / Surface cards
│   │   ├── amount_input.dart        # Formatted DZD input
│   │   ├── transaction_tile.dart
│   │   └── pin_input.dart           # 6-digit PIN widget
│   └── theme/
│       └── app_theme.dart           # MaterialTheme override
│
├── router/
│   └── app_router.dart              # GoRouter config + guards
│
└── main.dart
```

### Key Flutter Dependencies (pubspec.yaml)

```yaml
dependencies:
  # State
  flutter_bloc: ^8.1.5
  equatable: ^2.0.5

  # Navigation
  go_router: ^13.0.0

  # Network
  dio: ^5.4.3
  retrofit: ^4.1.0
  json_annotation: ^4.9.0

  # Storage
  flutter_secure_storage: ^9.0.0
  hive_flutter: ^1.1.0

  # Auth / Biometrics
  local_auth: ^2.2.0        # Face ID / fingerprint
  pin_code_fields: ^8.0.1

  # QR
  mobile_scanner: ^5.1.0   # QR scanner
  qr_flutter: ^4.1.0       # QR code generator

  # NFC (Tap to Pay)
  flutter_nfc_kit: ^3.4.0

  # UI / Utilities
  intl: ^0.19.0             # DZD number formatting
  image_picker: ^1.0.7      # KYC document upload
  flutter_svg: ^2.0.10
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0           # Loading skeletons
  lottie: ^3.1.0            # Success/error animations

dev_dependencies:
  build_runner: ^2.4.9
  retrofit_generator: ^8.1.0
  json_serializable: ^6.8.0
  bloc_test: ^9.1.7
  mocktail: ^1.0.3
```

### BLoC Example — Wallet Feature

```dart
// wallet_state.dart
abstract class WalletState extends Equatable {}

class WalletInitial extends WalletState { ... }
class WalletLoading extends WalletState { ... }
class WalletLoaded extends WalletState {
  final WalletEntity wallet;
  final List<TransactionEntity> recentTransactions;
  // ...
}
class WalletError extends WalletState {
  final String message;
  // ...
}

// wallet_cubit.dart
class WalletCubit extends Cubit<WalletState> {
  WalletCubit(this._getWalletUsecase) : super(WalletInitial());

  final GetWalletUsecase _getWalletUsecase;

  Future<void> loadWallet() async {
    emit(WalletLoading());
    final result = await _getWalletUsecase();
    result.fold(
      (failure) => emit(WalletError(message: failure.message)),
      (wallet)  => emit(WalletLoaded(wallet: wallet, ...)),
    );
  }
}
```

### GoRouter Auth Guard

```dart
// app_router.dart
final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final authState = context.read<AuthBloc>().state;
    final isLoggedIn = authState is AuthAuthenticated;
    final isOnAuthRoute = state.matchedLocation.startsWith('/auth');

    if (!isLoggedIn && !isOnAuthRoute) return '/auth/onboarding';
    if (isLoggedIn && isOnAuthRoute) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/auth/onboarding', builder: (_, __) => const OnboardingPage()),
    GoRoute(path: '/auth/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/auth/otp', builder: (_, state) => OtpPage(phone: state.extra as String)),
    ShellRoute(
      builder: (_, __, child) => MainScaffold(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomePage()),
        GoRoute(path: '/send', builder: (_, __) => const SendPage()),
        GoRoute(path: '/qr', builder: (_, __) => const QrPayPage()),
        GoRoute(path: '/bills', builder: (_, __) => const BillsPage()),
        GoRoute(path: '/history', builder: (_, __) => const HistoryPage()),
      ],
    ),
  ],
);
```

---

## 3. Backend Design

### NestJS Module Structure

```
src/
├── modules/
│   ├── auth/              # OTP, JWT, session
│   ├── users/             # Profile, KYC status
│   ├── wallets/           # Balance, freeze/unfreeze
│   ├── transfers/         # P2P transactions
│   ├── bills/             # Bill payments (Sonelgaz, ADE, etc.)
│   ├── qr/                # QR code generation & validation
│   ├── notifications/     # Push notifications (FCM)
│   └── kyc/               # Document uploads, status
├── common/
│   ├── guards/            # JwtAuthGuard, RolesGuard
│   ├── interceptors/      # LoggingInterceptor, TransformInterceptor
│   ├── filters/           # GlobalExceptionFilter
│   ├── decorators/        # @CurrentUser(), @Roles()
│   └── dto/               # Shared DTOs
├── config/
│   ├── database.config.ts
│   ├── redis.config.ts
│   └── twilio.config.ts
└── main.ts
```

### Environment Variables (.env)

```bash
# App
NODE_ENV=production
PORT=3000
APP_URL=https://api.selekcash.com

# Database
DATABASE_URL=postgresql://user:password@host:5432/selekcash
REDIS_URL=redis://host:6379

# JWT
JWT_PRIVATE_KEY=<RS256 private key>
JWT_PUBLIC_KEY=<RS256 public key>
JWT_ACCESS_EXPIRES=15m
JWT_REFRESH_EXPIRES=30d

# Twilio
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=xxxxxxxxxxxxxxxx
TWILIO_VERIFY_SERVICE_SID=VAxxxxxxxxxxxxxxxx

# S3 / R2 (KYC uploads)
AWS_ACCESS_KEY_ID=xxxx
AWS_SECRET_ACCESS_KEY=xxxx
AWS_BUCKET_NAME=selekcash-kyc
AWS_REGION=eu-west-1

# Security
BCRYPT_SALT_ROUNDS=12
OTP_TTL_SECONDS=300       # 5 minutes
OTP_MAX_ATTEMPTS=3
RATE_LIMIT_TTL=60
RATE_LIMIT_MAX=20

# Transaction
TRANSACTION_FEE_DZD=10
DAILY_TRANSFER_LIMIT_DZD=200000
SINGLE_TRANSFER_LIMIT_DZD=50000
```

---

## 4. Database Schema

### Entity Relationship Overview

```
users ──< wallets ──< transactions
  │               └──< p2p_transfers
  ├──< kyc_documents
  ├──< sessions
  ├──< notifications
  └──< bill_payments
```

### SQL Schema

```sql
-- ============================================================
-- USERS
-- ============================================================
CREATE TABLE users (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  phone           VARCHAR(20) UNIQUE NOT NULL,         -- +213XXXXXXXXX
  email           VARCHAR(255) UNIQUE,
  full_name       VARCHAR(255) NOT NULL,
  password_hash   VARCHAR(255),                        -- optional (PIN-first)
  pin_hash        VARCHAR(255),                        -- bcrypt hashed 6-digit PIN
  is_active       BOOLEAN DEFAULT true,
  is_phone_verified BOOLEAN DEFAULT false,
  kyc_status      VARCHAR(20) DEFAULT 'pending'        -- pending, submitted, approved, rejected
                  CHECK (kyc_status IN ('pending','submitted','approved','rejected')),
  kyc_level       SMALLINT DEFAULT 0,                  -- 0=none, 1=phone, 2=id, 3=full
  preferred_lang  VARCHAR(5) DEFAULT 'fr'              -- fr, ar, en
                  CHECK (preferred_lang IN ('fr','ar','en')),
  fcm_token       TEXT,                                -- Firebase push token
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- WALLETS
-- ============================================================
CREATE TABLE wallets (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  balance         BIGINT NOT NULL DEFAULT 0,           -- stored in centimes (1 DZD = 100 centimes)
  currency        CHAR(3) DEFAULT 'DZD',
  status          VARCHAR(20) DEFAULT 'active'
                  CHECK (status IN ('active','frozen','suspended','closed')),
  daily_spent     BIGINT DEFAULT 0,                    -- reset daily via cron
  daily_limit     BIGINT DEFAULT 20000000,             -- 200,000 DZD in centimes
  card_number     VARCHAR(4),                          -- last 4 digits display only
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id)                                      -- one wallet per user
);

-- ============================================================
-- TRANSACTIONS  (immutable audit log)
-- ============================================================
CREATE TABLE transactions (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  wallet_id       UUID NOT NULL REFERENCES wallets(id),
  type            VARCHAR(10) NOT NULL CHECK (type IN ('credit','debit')),
  category        VARCHAR(20) NOT NULL
                  CHECK (category IN ('p2p_send','p2p_receive','bill','qr_pay','recharge','fee','refund')),
  amount          BIGINT NOT NULL,                     -- in centimes, always positive
  fee             BIGINT NOT NULL DEFAULT 0,           -- in centimes
  balance_before  BIGINT NOT NULL,
  balance_after   BIGINT NOT NULL,
  reference       VARCHAR(100) UNIQUE NOT NULL,        -- internal ref, e.g. TXN-2026-XXXXX
  external_ref    VARCHAR(255),                        -- provider reference
  description     TEXT,
  status          VARCHAR(20) DEFAULT 'completed'
                  CHECK (status IN ('pending','completed','failed','reversed')),
  metadata        JSONB DEFAULT '{}',                  -- provider-specific data
  created_at      TIMESTAMPTZ DEFAULT NOW(),

  -- No updates allowed — transactions are immutable
  CONSTRAINT amount_positive CHECK (amount > 0)
);
CREATE INDEX idx_transactions_wallet_id ON transactions(wallet_id);
CREATE INDEX idx_transactions_created_at ON transactions(created_at DESC);
CREATE INDEX idx_transactions_category ON transactions(category);

-- ============================================================
-- P2P TRANSFERS
-- ============================================================
CREATE TABLE p2p_transfers (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  from_wallet_id      UUID NOT NULL REFERENCES wallets(id),
  to_wallet_id        UUID NOT NULL REFERENCES wallets(id),
  debit_tx_id         UUID REFERENCES transactions(id),  -- sender's transaction
  credit_tx_id        UUID REFERENCES transactions(id),  -- recipient's transaction
  amount              BIGINT NOT NULL,                   -- in centimes
  fee                 BIGINT NOT NULL DEFAULT 1000,      -- 10 DZD = 1000 centimes
  note                TEXT,
  status              VARCHAR(20) DEFAULT 'completed'
                      CHECK (status IN ('pending','completed','failed')),
  created_at          TIMESTAMPTZ DEFAULT NOW(),

  CONSTRAINT no_self_transfer CHECK (from_wallet_id != to_wallet_id)
);
CREATE INDEX idx_p2p_from ON p2p_transfers(from_wallet_id);
CREATE INDEX idx_p2p_to ON p2p_transfers(to_wallet_id);

-- ============================================================
-- BILL PAYMENTS
-- ============================================================
CREATE TABLE bill_payments (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES users(id),
  wallet_id       UUID NOT NULL REFERENCES wallets(id),
  transaction_id  UUID REFERENCES transactions(id),
  provider        VARCHAR(50) NOT NULL,                -- 'sonelgaz', 'ade', 'mobilis', etc.
  service_type    VARCHAR(30) NOT NULL,                -- 'electricity', 'water', 'mobile', 'tax', 'fine'
  contract_ref    VARCHAR(100) NOT NULL,               -- user's contract/account number
  amount          BIGINT NOT NULL,
  fee             BIGINT NOT NULL DEFAULT 1000,
  provider_ref    VARCHAR(255),                        -- confirmation from provider
  status          VARCHAR(20) DEFAULT 'pending'
                  CHECK (status IN ('pending','processing','completed','failed')),
  metadata        JSONB DEFAULT '{}',
  created_at      TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_bills_user_id ON bill_payments(user_id);
CREATE INDEX idx_bills_provider ON bill_payments(provider);

-- ============================================================
-- QR PAY SESSIONS
-- ============================================================
CREATE TABLE qr_sessions (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  wallet_id       UUID NOT NULL REFERENCES wallets(id),
  qr_token        VARCHAR(64) UNIQUE NOT NULL,         -- one-time token embedded in QR
  amount          BIGINT,                              -- null = any amount
  status          VARCHAR(20) DEFAULT 'active'
                  CHECK (status IN ('active','used','expired')),
  expires_at      TIMESTAMPTZ NOT NULL DEFAULT NOW() + INTERVAL '5 minutes',
  used_by_wallet  UUID REFERENCES wallets(id),
  transaction_id  UUID REFERENCES transactions(id),
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- KYC DOCUMENTS
-- ============================================================
CREATE TABLE kyc_documents (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES users(id),
  doc_type        VARCHAR(30) NOT NULL
                  CHECK (doc_type IN ('national_id','passport','driving_license')),
  id_number       VARCHAR(50),
  front_url       TEXT,                                -- S3 presigned or path
  back_url        TEXT,
  selfie_url      TEXT,
  status          VARCHAR(20) DEFAULT 'pending'
                  CHECK (status IN ('pending','approved','rejected')),
  rejection_reason TEXT,
  reviewed_at     TIMESTAMPTZ,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- REFRESH TOKEN SESSIONS
-- ============================================================
CREATE TABLE sessions (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  refresh_token   VARCHAR(512) UNIQUE NOT NULL,        -- hashed
  device_info     JSONB DEFAULT '{}',                  -- OS, model, app version
  ip_address      INET,
  is_revoked      BOOLEAN DEFAULT false,
  expires_at      TIMESTAMPTZ NOT NULL,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_sessions_user_id ON sessions(user_id);

-- ============================================================
-- NOTIFICATIONS
-- ============================================================
CREATE TABLE notifications (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type            VARCHAR(50) NOT NULL,                -- 'transfer_received', 'bill_paid', etc.
  title           VARCHAR(255) NOT NULL,
  body            TEXT NOT NULL,
  data            JSONB DEFAULT '{}',
  is_read         BOOLEAN DEFAULT false,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_notifs_user_id ON notifications(user_id, is_read);
```

---

## 5. REST API Endpoints

### Base URL: `https://api.selekcash.com/v1`

### Auth Endpoints

```
POST   /auth/send-otp              # Send SMS OTP via Twilio
POST   /auth/verify-otp            # Verify OTP, return tokens
POST   /auth/refresh               # Refresh access token
POST   /auth/logout                # Revoke refresh token
POST   /auth/set-pin               # Set 6-digit PIN (after first login)
POST   /auth/verify-pin            # Verify PIN before sensitive actions
```

### User Endpoints

```
GET    /users/me                   # Get current user profile
PATCH  /users/me                   # Update profile (name, email, lang)
GET    /users/search?phone=        # Find user by phone (for P2P)
```

### Wallet Endpoints

```
GET    /wallet                     # Get balance + status
GET    /wallet/stats               # Monthly summary (spent/received)
```

### Transfer Endpoints

```
POST   /transfers                  # Initiate P2P transfer
  Body: { to_phone, amount_dzd, note?, pin }

GET    /transfers/:id              # Get transfer details
```

### Bills Endpoints

```
GET    /bills/providers            # List available providers + services
POST   /bills/validate             # Validate contract ref with provider (pre-payment check)
  Body: { provider, service_type, contract_ref }

POST   /bills/pay                  # Pay a bill
  Body: { provider, service_type, contract_ref, amount_dzd, pin }

GET    /bills/:id                  # Get payment detail
```

### QR Pay Endpoints

```
POST   /qr/generate                # Generate one-time QR token
  Body: { amount_dzd? }            # optional fixed amount

POST   /qr/scan                    # Process a QR payment (scanner side)
  Body: { qr_token, amount_dzd, pin }
```

### Transactions Endpoints

```
GET    /transactions               # Paginated list
  Query: ?page=1&limit=20&category=p2p_send&from=2026-01-01&to=2026-12-31

GET    /transactions/:id           # Single transaction detail
GET    /transactions/export/pdf    # Export statement as PDF
```

### Notifications Endpoints

```
GET    /notifications              # Paginated list
PATCH  /notifications/:id/read     # Mark as read
PATCH  /notifications/read-all     # Mark all as read
```

### KYC Endpoints

```
POST   /kyc/submit                 # Upload documents (multipart/form-data)
GET    /kyc/status                 # Get KYC verification status
```

### Example Request/Response

**POST /auth/send-otp**
```json
// Request
{ "phone": "+213550981234" }

// Response 200
{
  "message": "OTP envoyé au +213550981234",
  "expires_in": 300,
  "channel": "sms"
}
```

**POST /auth/verify-otp**
```json
// Request
{ "phone": "+213550981234", "code": "482917" }

// Response 200
{
  "access_token": "eyJhbGciOiJSUzI1NiJ9...",
  "refresh_token": "def502...",
  "token_type": "Bearer",
  "expires_in": 900,
  "user": {
    "id": "uuid",
    "full_name": "Amine Meziane",
    "phone": "+213550981234",
    "kyc_status": "approved",
    "kyc_level": 2
  },
  "is_new_user": false
}
```

**POST /transfers**
```json
// Request
{
  "to_phone": "+213661987654",
  "amount_dzd": 5000,
  "note": "Remboursement",
  "pin": "482917"
}

// Response 201
{
  "transfer_id": "uuid",
  "reference": "TXN-2026-00491",
  "amount_dzd": 5000,
  "fee_dzd": 10,
  "total_dzd": 5010,
  "recipient": { "full_name": "Yacine B.", "phone": "+213661987654" },
  "new_balance_dzd": 19740,
  "created_at": "2026-05-01T09:41:00Z",
  "status": "completed"
}
```

---

## 6. Authentication Flow — Twilio

### Flow Diagram

```
Flutter App                     NestJS API                   Twilio Verify
    │                               │                              │
    │── POST /auth/send-otp ──────► │                              │
    │   { phone: "+213..." }        │── Create/Start Verification ►│
    │                               │   (channel: sms)             │── SMS ──► User Phone
    │◄── 200 { expires_in: 300 } ──│◄── { status: "pending" } ───│
    │                               │                              │
    │ [User enters 6-digit OTP]     │                              │
    │                               │                              │
    │── POST /auth/verify-otp ────► │                              │
    │   { phone, code: "XXXXXX" }   │── Check Verification ───────►│
    │                               │◄── { status: "approved" } ──│
    │                               │                              │
    │                               │ [Create/get user in DB]      │
    │                               │ [Generate JWT pair]          │
    │◄── 200 { access_token,        │                              │
    │         refresh_token, user } │                              │
    │                               │                              │
    │ [Store tokens securely]       │                              │
    │ [If new user → SET PIN page]  │                              │
```

### NestJS Twilio Service

```typescript
// twilio.service.ts
@Injectable()
export class TwilioService {
  private client: Twilio;

  constructor(private config: ConfigService) {
    this.client = twilio(
      config.get('TWILIO_ACCOUNT_SID'),
      config.get('TWILIO_AUTH_TOKEN'),
    );
  }

  async sendOtp(phone: string): Promise<void> {
    await this.client.verify.v2
      .services(this.config.get('TWILIO_VERIFY_SERVICE_SID'))
      .verifications.create({ to: phone, channel: 'sms' });
  }

  async verifyOtp(phone: string, code: string): Promise<boolean> {
    const check = await this.client.verify.v2
      .services(this.config.get('TWILIO_VERIFY_SERVICE_SID'))
      .verificationChecks.create({ to: phone, code });
    return check.status === 'approved';
  }
}
```

### JWT Token Strategy

```typescript
// Access Token: RS256, 15 minutes TTL
// Payload:
{
  sub: "user-uuid",
  phone: "+213550981234",
  kyc_level: 2,
  iat: 1746000000,
  exp: 1746000900
}

// Refresh Token: Stored hashed in DB sessions table, 30 days TTL
// Rotation: Each refresh issues new pair, old token invalidated
// Revocation: Logout deletes session row (instant invalidation)
```

### Flutter Dio Interceptor

```dart
// jwt_interceptor.dart
class JwtInterceptor extends Interceptor {
  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await _secureStorage.read(key: 'refresh_token');
        final response = await _dio.post('/auth/refresh',
            data: {'refresh_token': refreshToken});

        // Store new tokens
        await _secureStorage.write(
          key: 'access_token', value: response.data['access_token']);
        await _secureStorage.write(
          key: 'refresh_token', value: response.data['refresh_token']);

        // Retry original request
        handler.resolve(await _retry(err.requestOptions));
      } catch (_) {
        // Refresh failed → logout user
        _authBloc.add(AuthLogoutRequested());
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }
}
```

### Rate Limiting (Redis)

```typescript
// OTP is rate-limited per phone:
// - Max 3 attempts per 5-minute window
// - 1-hour lockout after 3 failed OTP checks
// Redis keys:
//   otp:attempts:{phone}  → count, TTL 1h
//   otp:locked:{phone}    → bool, TTL 1h
```

---

## 7. SATIM Integration Strategy

> SATIM (Société d'Automatisation des Transactions Interbancaires et de Monétique) is the Algerian interbank payment authority. Integration requires an official partnership agreement.

### Current Status: Simulation Mode

Since no SATIM credentials are available, the app will launch with a **mock SATIM layer** that can be swapped for real integration once credentials are obtained.

### Mock Layer Architecture

```typescript
// satim.service.ts
@Injectable()
export class SatimService {
  constructor(private config: ConfigService) {}

  private get isMock(): boolean {
    return this.config.get('SATIM_MODE') === 'mock';
  }

  async initiateQrPayment(qrToken: string, amount: number): Promise<PaymentResult> {
    if (this.isMock) return this._mockSuccess(qrToken, amount);

    // Real SATIM API call (when credentials available):
    return await this._satimRequest('/payment/qr', { token: qrToken, amount });
  }

  private _mockSuccess(ref: string, amount: number): PaymentResult {
    return {
      status: 'approved',
      satim_ref: `MOCK-${Date.now()}`,
      amount,
      merchant: 'Boulangerie Al Amir (DEMO)',
      timestamp: new Date().toISOString(),
    };
  }
}
```

### Steps to Get SATIM Integration

1. Register SELEK Cash as a **Payment Institution** with Banque d'Algérie (Regulation 12-03)
2. Contact SATIM's API department: [www.satim-dz.com](https://www.satim-dz.com)
3. Sign partnership agreement + obtain merchant credentials
4. Request access to SATIM's test environment (sandbox)
5. Complete PCI DSS Level 1 certification
6. Go live via SATIM Gateway (typically HTTPS REST or ISO 8583 messages)

### Integration Touchpoints (Future)

| Feature | SATIM Integration | Status |
|---|---|---|
| QR Pay (TPE) | SATIM QR Payment Gateway | Mocked |
| NFC Tap to Pay | SATIM EMV Contactless | Mocked |
| Wallet Top-up | SATIM ATM / Post Office | Via Algérie Poste (manual) |
| Card Issuance | SATIM Virtual Card API | Future Phase |

---

## 8. Design System

### Color Palette

```dart
// app_colors.dart
class AppColors {
  // Primary
  static const green       = Color(0xFF00D97E);   // #00d97e — CTAs, active states
  static const greenDim    = Color(0x1A00D97E);   // 10% opacity — icon backgrounds
  static const greenBorder = Color(0x3800D97E);   // 22% opacity — card borders

  // Semantic
  static const red         = Color(0xFFFF3D5A);   // errors, negative amounts
  static const gold        = Color(0xFFFFC200);   // warnings, fees
  static const blue        = Color(0xFF3B82F6);   // receive, info

  // Backgrounds (dark theme only)
  static const bg          = Color(0xFF07101E);   // app background
  static const surface1    = Color(0xFF0D1929);   // cards, bottom sheets
  static const surface2    = Color(0xFF142336);   // elevated cards (balance)

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecond  = Color(0xFF7A8799);   // labels, subtitles
  static const textDim     = Color(0xFF28394D);   // placeholders, disabled

  // Borders
  static const border      = Color(0x12FFFFFF);   // 7% white
  static const border2     = Color(0x21FFFFFF);   // 13% white — elevated borders
}
```

### Typography

```dart
// app_typography.dart
// Recommended: DM Sans (Google Fonts) — clean, modern, fintech-friendly
// Fallback: SF Pro (iOS) / Roboto (Android)

class AppTypography {
  static const displayLg = TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static const displayMd = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.3);
  static const headingLg = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
  static const headingMd = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
  static const bodyLg    = TextStyle(fontSize: 15, fontWeight: FontWeight.w400);
  static const bodyMd    = TextStyle(fontSize: 14, fontWeight: FontWeight.w400);
  static const bodySm    = TextStyle(fontSize: 13, fontWeight: FontWeight.w400);
  static const label     = TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5);
  static const caption   = TextStyle(fontSize: 10, fontWeight: FontWeight.w400);
}
```

### Component Specs

```
BUTTONS
─────────────────────────────────────────────────────
Primary (Green)   height: 52dp, radius: 14, full-width
Ghost             height: 52dp, radius: 14, border: 1dp border2
Danger (Red)      height: 52dp, radius: 14, bg: red 8%

CARDS
─────────────────────────────────────────────────────
Balance Card      radius: 20, bg: surface2, border: greenBorder
Surface Card      radius: 16, bg: surface1, border: border
Service Chip      radius: 12, min-width: 62dp, icon + label
Transaction Row   height: 64dp, icon 42x42 radius:13, divider

INPUTS
─────────────────────────────────────────────────────
Default           height: 52dp, radius: 12, bg: white 5%, border: border
Focused           border: greenBorder
Amount Input      large centered, 40sp font, bottom-border only

BOTTOM NAV
─────────────────────────────────────────────────────
Height: 72dp + safe-area  |  5 items  |  QR center = floating button
Active icon color: green  |  Active label: 600 weight
```

### Recommended Font: DM Sans

```yaml
# pubspec.yaml
google_fonts: ^6.2.1
```

```dart
// In MaterialApp theme:
theme: ThemeData(
  fontFamily: GoogleFonts.dmSans().fontFamily,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.bg,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.green,
    surface: AppColors.surface1,
    background: AppColors.bg,
  ),
)
```

### App Icon & Branding

- **App Icon:** Dark square (#07101E) with centered "S" in SELEK green (#00D97E), rounded corners (28%)
- **Splash:** Logo + wordmark on dark background, no animation longer than 2 seconds
- **Loading States:** Shimmer skeletons on balance card + transaction list (no spinners)
- **Success States:** Lottie checkmark animation (green, 0.8s), then auto-navigate
- **Error States:** Red inline message below input — never modal alerts for form errors

---

## 9. Development Roadmap

### Phase 1 — MVP (Weeks 1–8)
**Goal: Working app, core flows only**

| Week | Backend | Flutter |
|---|---|---|
| 1–2 | Project setup, DB schema, migrations | Project setup, theme, navigation skeleton |
| 3–4 | Auth module (Twilio OTP + JWT) | Splash, Onboarding, Login, OTP screens |
| 5–6 | Wallet module + Transfers API | Home dashboard, Send Money flow |
| 7–8 | Bills API (mock providers) + Notifications | Bills screen, History, Push notifications |

**MVP Deliverables:**
- OTP-based login with Twilio
- Real balance display
- P2P transfer (phone → phone)
- Bill payment UI (mock confirmations)
- Transaction history
- Push notifications on receive

---

### Phase 2 — Growth (Weeks 9–14)
**Goal: Production-ready, secure**

| Feature | Notes |
|---|---|
| PIN setup & biometric unlock | local_auth + flutter_secure_storage |
| KYC flow | Document upload, admin review panel |
| QR Pay (real SATIM when ready) | Mock until credentials |
| NFC Tap to Pay | flutter_nfc_kit, SATIM-dependent |
| PDF statement export | transactions/export/pdf endpoint |
| Multi-language (AR / FR / EN) | flutter_localizations + ARB files |
| Referral / invite system | Share link with deep link |

---

### Phase 3 — Scale (Months 4–6)
**Goal: Institutional readiness**

| Feature | Notes |
|---|---|
| SATIM live integration | Requires official credentials |
| Algérie Poste recharge | Agent network API |
| Admin dashboard | NestJS + Next.js (separate app) |
| Fraud detection | Rule-based + velocity checks |
| E-commerce SDK | Merchant checkout widget |
| Virtual card issuance | SATIM partnership required |

---

### Security Checklist

- [x] All API traffic over HTTPS (TLS 1.3)
- [x] JWT RS256 with 15-min access token lifetime
- [x] Refresh token rotation (one-time use)
- [x] PIN required for transfers above 5,000 DZD
- [x] Biometric unlock for app (not for transactions)
- [x] Rate limiting: 20 req/min, OTP max 3 attempts/hour
- [x] All amounts stored as integers (centimes) — no floating point
- [x] Transactions are immutable (no UPDATE/DELETE)
- [x] Input validation with class-validator (NestJS DTOs)
- [x] SQL injection protection via TypeORM parameterized queries
- [x] Sensitive data (PIN, tokens) only in flutter_secure_storage
- [ ] PCI DSS Level 1 (required before SATIM go-live)
- [ ] Penetration test (before production launch)

---

*Document prepared for SELEK Cash development team — May 2026*
*Contact: contacte@selekcash.com*
