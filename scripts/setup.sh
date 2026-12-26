#!/usr/bin/env bash
# ============================================================
# Bar Code App - Project Setup Script
# Run from: bar-code-app/ root directory
# ============================================================
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "========================================"
echo "  Bar Code App - Setup Script"
echo "========================================"
echo ""

# 1. Check Docker
echo "→ Checking Docker..."
if ! docker info &>/dev/null; then
  echo "❌ Docker is not running. Please start Docker and retry."
  exit 1
fi
echo "✅ Docker is running"

# 2. Check required tools
echo "→ Checking required tools..."
for cmd in java mvn node npm; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "⚠️  Warning: '$cmd' not found. Some steps may fail."
  else
    echo "  ✅ $cmd: $(${cmd} --version 2>&1 | head -1)"
  fi
done

# 3. Environment file
echo ""
echo "→ Setting up environment..."
if [ ! -f ".env" ]; then
  cp .env.example .env
  echo "✅ Created .env from .env.example"
  echo "⚠️  Review and update .env with your credentials before continuing."
else
  echo "✅ .env already exists"
fi

# 4. Start infrastructure
echo ""
echo "→ Starting PostgreSQL, Redis, and Kafka..."
docker compose up -d postgres redis kafka

# 5. Wait for PostgreSQL
echo "→ Waiting for PostgreSQL to be ready..."
RETRIES=20
until docker exec barcode-postgres pg_isready -U barcode_user -d barcode_db &>/dev/null || [ $RETRIES -eq 0 ]; do
  echo "  Waiting... ($RETRIES retries left)"
  sleep 3
  RETRIES=$((RETRIES-1))
done

if [ $RETRIES -eq 0 ]; then
  echo "❌ PostgreSQL failed to start. Check: docker compose logs postgres"
  exit 1
fi
echo "✅ PostgreSQL is ready"

# 6. Build backend
echo ""
echo "→ Building backend (Maven multi-module)..."
cd backend
mvn clean install -DskipTests -q
echo "✅ Backend built successfully"
cd ..

# 7. Install mobile dependencies
echo ""
echo "→ Installing mobile app dependencies..."
cd mobile-app
npm install --silent
echo "✅ Mobile dependencies installed"
cd ..

echo ""
echo "========================================"
echo "  ✅ Setup Complete!"
echo "========================================"
echo ""
echo "Next steps:"
echo "  1. Start infrastructure:  docker compose up -d"
echo "  2. Start a service:       cd backend && mvn spring-boot:run -pl services/auth-service"
echo "  3. Start mobile app:      cd mobile-app && npx expo start"
echo ""
echo "URLs:"
echo "  PgAdmin:    http://localhost:5050"
echo "  Kafka UI:   http://localhost:8090"
echo "  Prometheus: http://localhost:9090"
echo "  Grafana:    http://localhost:3001"
echo ""
