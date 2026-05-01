# SELEK Cash — Demo Launch Guide

Get the full app running locally in under 10 minutes.

---

## Prerequisites

Install these before starting:

| Tool | Install |
|---|---|
| Docker Desktop | https://www.docker.com/products/docker-desktop |
| Flutter 3.x | https://docs.flutter.dev/get-started/install |
| Android Studio (for emulator) | https://developer.android.com/studio |

Verify everything is ready:
```bash
docker --version     # Docker version 24+
flutter --version    # Flutter 3.x
flutter doctor       # Should show no critical errors
```

---

## Option 1 — One Command (Recommended)

```bash
unzip algerian_fintech.zip
cd algerian_fintech
chmod +x launch.sh
./launch.sh
```

That's it. The script:
1. Starts Postgres + Redis + NestJS API in Docker
2. Waits for the API to pass its health check
3. Prints demo login credentials
4. Launches the Flutter app on your connected device/emulator

---

## Option 2 — Step by Step

### Step 1: Start the backend

```bash
cd algerian_fintech/demo
docker compose up -d --build
```

Watch the logs:
```bash
docker compose logs -f api
```

Wait until you see:
```
🚀  SELEK Cash API running on http://localhost:3000/v1
```

Verify it's working:
```bash
curl http://localhost:3000/v1/health
```

Expected response:
```json
{
  "status": "ok",
  "database": "connected",
  "demo_mode": true,
  "demo_credentials": {
    "test_phones": ["+213550000001 (Amine Meziane — 24,750 DZD)", "..."],
    "otp_code": "123456"
  }
}
```

### Step 2: Start an Android emulator

Open Android Studio → Device Manager → Start an emulator.

Or via command line:
```bash
# List available emulators
flutter emulators

# Start one
flutter emulators --launch <emulator_id>
```

### Step 3: Run the Flutter app

```bash
cd algerian_fintech/mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/v1
```

---

## Demo Login Credentials

All demo accounts use the same OTP code: **123456**
No SMS is sent — the backend accepts this code for all demo phones.

| Phone | Name | Balance |
|---|---|---|
| +213 550 000 001 | Amine Meziane | 24,750 DZD |
| +213 550 000 002 | Yacine Benali | 8,500 DZD |
| +213 550 000 003 | Sara Mammeri | 1,200 DZD |
| +213 550 000 004 | Karim Aït Ouali | 3,200 DZD |

**To test a P2P transfer:** log in as Amine (+001), send money to Yacine (+002).

---

## URLs & Tools

| Service | URL | Credentials |
|---|---|---|
| API | http://localhost:3000/v1 | — |
| API Health | http://localhost:3000/v1/health | — |
| pgAdmin (DB browser) | http://localhost:5050 | admin@selekcash.com / admin |

---

## Physical Device (Android/iOS)

If running on a real phone on the same WiFi network:

1. Find your computer's LAN IP:
   ```bash
   # macOS/Linux
   ifconfig | grep "inet " | grep -v 127.0.0.1
   # Windows
   ipconfig | findstr IPv4
   ```

2. Run Flutter with your LAN IP:
   ```bash
   flutter run --dart-define=API_BASE_URL=http://192.168.1.X:3000/v1
   ```

3. On iOS, also allow HTTP in `ios/Runner/Info.plist`:
   ```xml
   <key>NSAppTransportSecurity</key>
   <dict>
     <key>NSAllowsArbitraryLoads</key>
     <true/>
   </dict>
   ```

---

## Stopping the Demo

```bash
./stop.sh            # stops containers, keeps data
cd demo && docker compose down -v   # stops + wipes database
```

---

## Troubleshooting

**API won't start:**
```bash
docker compose -f demo/docker-compose.yml logs api
```
Common fix: ensure ports 3000, 5432, 6379, 5050 are not in use.

**Flutter can't connect to API:**
- Android emulator: use `10.0.2.2` (not `localhost`)
- iOS simulator: use `127.0.0.1`
- Physical device: use your computer's LAN IP

**"No module found" errors in Flutter:**
```bash
cd mobile
dart run build_runner build --delete-conflicting-outputs
```

**Database is empty after restart:**
The seed SQL runs only on first boot. If you wiped volumes (`down -v`), restart with `docker compose up -d` and the seed will re-run.

---

## What's Mocked in Demo Mode

| Feature | Demo Behaviour |
|---|---|
| Twilio OTP | Any phone accepts code `123456`. No SMS sent. |
| SATIM payments | Returns mock `approved` response. No real card charged. |
| Push notifications | FCM disabled. Success is shown in-app only. |
| KYC document upload | Endpoint accepts any file, always returns `approved`. |

Everything else — balance, transfers, bill payments, transaction history — runs against the real PostgreSQL database with real business logic.
