# SELEK Cash API

NestJS backend for SELEK Cash — Le Portefeuille Numérique de l'Algérie.

## Prerequisites

- Node.js 20+
- PostgreSQL 16
- Redis 7
- Twilio account with Verify service

## Quick Start

```bash
# 1. Install dependencies
npm install

# 2. Configure environment
cp .env.example .env
# Edit .env with your credentials

# 3. Start infrastructure (Docker)
docker compose up -d postgres redis

# 4. Run in development
npm run start:dev
```

API is available at `http://localhost:3000/v1`

## Docker Compose (for local dev)

```yaml
# docker-compose.yml
version: '3.9'
services:
  postgres:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: selekcash
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

volumes:
  pgdata:
```

## Development Shortcuts

| Action | Command |
|---|---|
| Run dev server | `npm run start:dev` |
| Run tests | `npm test` |
| Run tests with coverage | `npm run test:cov` |
| Build for production | `npm run build` |
| Run production build | `npm run start:prod` |

## Test User (Development Only)

Phone: `+213550000000`  
OTP code: `123456`  
This bypasses real Twilio calls in `NODE_ENV=development`.

## Architecture

```
src/
├── common/          # Guards, decorators, filters, interceptors
├── config/          # Environment configuration
└── modules/
    ├── auth/        # OTP + JWT authentication (Twilio Verify)
    ├── users/       # User profile management
    ├── wallets/     # Balance, transactions (atomic debit/credit)
    ├── transfers/   # P2P money transfers
    └── transactions/# Transaction history with pagination
```

## Key Design Decisions

- All monetary amounts stored as **centimes** (integers). 1 DZD = 100 centimes. This eliminates floating point errors.
- Transactions are **immutable** — no UPDATE or DELETE on the transactions table. Corrections are made via reversal entries.
- Wallet debit/credit use **pessimistic row-level locking** (`SELECT FOR UPDATE`) inside DB transactions to prevent race conditions.
- Refresh tokens are stored **hashed** (bcrypt) in the sessions table and rotated on every use.

## Environment Variables

See `.env.example` for full documentation of all variables.
