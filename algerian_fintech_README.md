# Algerian Fintech — SELEK Cash

> Le Portefeuille Numérique de l'Algérie

Full-stack mobile payment application built for the Algerian market.
Covers P2P transfers, bill payments (Sonelgaz, ADE, telecom), tax/fine payments, and SATIM QR Pay.

---

## Project Structure

```
algerian_fintech/
├── docs/
│   └── tech_specification.md   ← Full architecture & API spec
├── backend/                    ← NestJS REST API (Node.js + TypeScript)
│   ├── README.md
│   ├── .env.example
│   └── src/
│       ├── modules/auth/       ← Twilio OTP + JWT authentication
│       ├── modules/users/      ← User profiles & KYC
│       ├── modules/wallets/    ← Balance, debit/credit (atomic)
│       ├── modules/transfers/  ← P2P money transfers
│       └── modules/transactions/ ← Paginated history
└── mobile/                     ← Flutter app (iOS + Android)
    ├── pubspec.yaml
    └── lib/
        ├── core/               ← Network, storage, errors, constants
        ├── features/
        │   ├── auth/           ← Splash → Onboarding → Login → OTP
        │   └── wallet/         ← Home dashboard + live balance
        ├── router/             ← GoRouter with auth guards
        └── shared/             ← Theme, widgets, design tokens
```

---

## Quick Start

### Backend
```bash
cd backend
cp .env.example .env        # add Twilio + DB credentials
docker compose up -d        # PostgreSQL + Redis
npm install && npm run start:dev
# → http://localhost:3000/v1
```

**Dev test credentials** (no real Twilio needed):
- Phone: `+213550000000` / OTP: `123456`

### Mobile
```bash
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.x + BLoC + GoRouter |
| Backend | NestJS + TypeScript |
| Database | PostgreSQL 16 |
| Cache / OTP | Redis 7 |
| Authentication | Twilio Verify + JWT (RS256) |
| Payments | SATIM (mock → live when credentials obtained) |

---

## Development Phases

| Phase | Status | Scope |
|---|---|---|
| 1 — Auth + Home | ✅ Complete | OTP login, balance card, transactions |
| 2 — Transfers + Bills | 🔲 Next | Send money, bill payments |
| 3 — QR + NFC | 🔲 Planned | SATIM QR Pay, Tap to Pay |
| 4 — KYC + Admin | 🔲 Planned | Document upload, admin dashboard |

---

*Contact: contacte@selekcash.com*
*Regulated by Banque d'Algérie — Règlement 12-03*
