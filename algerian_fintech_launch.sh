#!/usr/bin/env bash
# ─── SELEK Cash — Demo Launcher ───────────────────────────────────────────────
# Starts the full demo stack and the Flutter app in one command.
# Usage:  ./launch.sh
# ─────────────────────────────────────────────────────────────────────────────
set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEMO_DIR="$SCRIPT_DIR/demo"
MOBILE_DIR="$SCRIPT_DIR/mobile"

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║        SELEK Cash — Demo Launcher            ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════╝${NC}"
echo ""

# ── Check prerequisites ───────────────────────────────────────────────────────
check_cmd() {
  if ! command -v "$1" &> /dev/null; then
    echo -e "${RED}✗ $1 is not installed. Please install it first.${NC}"
    exit 1
  fi
  echo -e "${GREEN}✓ $1 found${NC}"
}

echo "Checking prerequisites..."
check_cmd docker
check_cmd flutter

# ── Step 1: Start backend stack ───────────────────────────────────────────────
echo ""
echo -e "${YELLOW}▶ Starting backend (Postgres + Redis + API)...${NC}"
cd "$DEMO_DIR"
docker compose up -d --build

# ── Step 2: Wait for API to be healthy ───────────────────────────────────────
echo ""
echo -e "${YELLOW}⏳ Waiting for API to be ready...${NC}"
MAX_WAIT=90
WAITED=0
until curl -sf http://localhost:3000/v1/health > /dev/null 2>&1; do
  sleep 2
  WAITED=$((WAITED + 2))
  echo -n "."
  if [ $WAITED -ge $MAX_WAIT ]; then
    echo ""
    echo -e "${RED}✗ API did not start within ${MAX_WAIT}s. Check logs:${NC}"
    echo "  docker compose -f demo/docker-compose.yml logs api"
    exit 1
  fi
done

echo ""
echo -e "${GREEN}✓ API is healthy!${NC}"

# ── Step 3: Print demo info ───────────────────────────────────────────────────
echo ""
echo -e "${CYAN}┌─────────────────────────────────────────────────────────┐${NC}"
echo -e "${CYAN}│  Demo Environment Ready                                 │${NC}"
echo -e "${CYAN}├─────────────────────────────────────────────────────────┤${NC}"
echo -e "${CYAN}│  API:      ${GREEN}http://localhost:3000/v1${CYAN}                     │${NC}"
echo -e "${CYAN}│  Health:   ${GREEN}http://localhost:3000/v1/health${CYAN}              │${NC}"
echo -e "${CYAN}│  pgAdmin:  ${GREEN}http://localhost:5050${CYAN}                        │${NC}"
echo -e "${CYAN}├─────────────────────────────────────────────────────────┤${NC}"
echo -e "${CYAN}│  Demo Login Credentials:                                │${NC}"
echo -e "${CYAN}│  Phone:  +213550000001  (Amine — 24,750 DZD)           │${NC}"
echo -e "${CYAN}│  Phone:  +213550000002  (Yacine — 8,500 DZD)           │${NC}"
echo -e "${CYAN}│  Phone:  +213550000003  (Sara — 1,200 DZD)             │${NC}"
echo -e "${CYAN}│  OTP:    123456  (same for all demo accounts)           │${NC}"
echo -e "${CYAN}└─────────────────────────────────────────────────────────┘${NC}"
echo ""

# ── Step 4: Detect connected device / emulator ───────────────────────────────
cd "$MOBILE_DIR"
DEVICES=$(flutter devices 2>/dev/null | grep -v "^$\|No devices\|^Flutter\|^•\|^$" | tail -n +2 | head -5)

if [ -z "$DEVICES" ]; then
  echo -e "${YELLOW}⚠ No Flutter device found.${NC}"
  echo "  Start an Android emulator or connect a device, then run:"
  echo -e "  ${GREEN}cd mobile && flutter run${NC}"
  echo ""
  echo "  For physical Android device on LAN, set the API URL:"
  echo -e "  ${GREEN}flutter run --dart-define=API_BASE_URL=http://YOUR_LAN_IP:3000/v1${NC}"
else
  echo -e "${GREEN}✓ Device found. Starting Flutter app...${NC}"
  echo ""
  flutter pub get
  flutter run \
    --dart-define=API_BASE_URL=http://10.0.2.2:3000/v1 \
    --flavor demo 2>/dev/null \
  || flutter run \
    --dart-define=API_BASE_URL=http://10.0.2.2:3000/v1
fi
