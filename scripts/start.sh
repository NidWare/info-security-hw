#!/bin/bash

# =============================================================================
# Startup Script for Secure Portal
# This script sets up and starts the entire application
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

echo "=============================================="
echo "Secure Portal - Startup Script"
echo "=============================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if certificates exist
if [ ! -f "nginx/certs/ca.crt" ] || [ ! -f "nginx/certs/server.crt" ]; then
    echo "Certificates not found. Generating..."
    ./scripts/generate-certs.sh
    echo ""
fi

# Check /etc/hosts
if ! grep -q "example.com" /etc/hosts 2>/dev/null; then
    echo "DNS entries not found in /etc/hosts."
    echo "Please run: sudo ./scripts/setup-hosts.sh"
    echo "Or add manually: 127.0.0.1 example.com api.example.com auth.example.com"
    echo ""
    read -p "Continue anyway? (y/n): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "Starting Docker Compose..."
docker compose up -d --build

echo ""
echo "Waiting for services to start..."
echo "This may take 2-3 minutes for Keycloak to fully initialize."
echo ""

# Wait for services
echo -n "Waiting for Keycloak"
for i in {1..60}; do
    if docker compose exec -T keycloak curl -sf http://localhost:8080/health/ready > /dev/null 2>&1; then
        echo " Ready!"
        break
    fi
    echo -n "."
    sleep 5
done

echo -n "Waiting for Application"
for i in {1..30}; do
    if docker compose exec -T app wget -q --spider http://localhost:8080/actuator/health 2>/dev/null; then
        echo " Ready!"
        break
    fi
    echo -n "."
    sleep 3
done

echo ""
echo "=============================================="
echo "Secure Portal is now running!"
echo "=============================================="
echo ""
echo "Access the application:"
echo "  Main:     https://example.com"
echo "  API:      https://api.example.com"
echo "  Keycloak: https://auth.example.com"
echo ""
echo "Test users:"
echo "  admin / admin123 (admin role)"
echo "  user / user123   (user role)"
echo ""
echo "Keycloak Admin Console:"
echo "  URL:      https://auth.example.com"
echo "  Username: admin"
echo "  Password: admin123"
echo ""
echo "Note: If you see certificate errors, make sure to:"
echo "  1. Install CA certificate: ./scripts/install-ca-macos.sh"
echo "  2. Install client certificate: ./scripts/install-client-cert-macos.sh"
echo ""
echo "View logs: docker compose logs -f"
echo "Stop: docker compose down"
echo ""

