#!/usr/bin/env bash
# ============================================================
# Bar Code App - Development Start Script
# Starts all infrastructure containers and optionally services
# ============================================================
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "========================================"
echo "  Bar Code App - Dev Environment"
echo "========================================"
echo ""

# Start all infra
echo "→ Starting infrastructure..."
docker compose up -d postgres redis kafka kafka-ui pgadmin prometheus grafana

echo ""
echo "✅ Infrastructure started!"
echo ""
echo "Available tools:"
echo "  PgAdmin:    http://localhost:5050  (admin@barcode.com / admin123)"
echo "  Kafka UI:   http://localhost:8090"
echo "  Prometheus: http://localhost:9090"
echo "  Grafana:    http://localhost:3001  (admin / admin123)"
echo ""
echo "Service ports:"
echo "  Auth:          http://localhost:8081/swagger-ui.html"
echo "  Product:       http://localhost:8082/swagger-ui.html"
echo "  Barcode:       http://localhost:8083/swagger-ui.html"
echo "  Inventory:     http://localhost:8084/swagger-ui.html"
echo "  Scan History:  http://localhost:8085/swagger-ui.html"
echo "  Notification:  http://localhost:8086/swagger-ui.html"
echo "  Analytics:     http://localhost:8087/swagger-ui.html"
echo "  Admin:         http://localhost:8088/swagger-ui.html"
echo ""
echo "To start a service, run:"
echo "  cd backend && mvn spring-boot:run -pl services/auth-service"
echo ""
echo "To start mobile:"
echo "  cd mobile-app && npx expo start"
echo ""
