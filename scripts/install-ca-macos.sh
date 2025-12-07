#!/bin/bash

# =============================================================================
# CA Certificate Installation Script for macOS
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CA_CERT="$PROJECT_DIR/nginx/certs/ca.crt"

echo "=============================================="
echo "Installing CA Certificate on macOS"
echo "=============================================="
echo ""

if [ ! -f "$CA_CERT" ]; then
    echo "Error: CA certificate not found at $CA_CERT"
    echo "Please run generate-certs.sh first."
    exit 1
fi

echo "Installing CA certificate to System Keychain..."
echo "You may be prompted for your administrator password."
echo ""

sudo security add-trusted-cert -d -r trustRoot \
    -k /Library/Keychains/System.keychain "$CA_CERT"

echo ""
echo "Done! CA certificate has been installed."
echo ""
echo "Note: You may need to restart your browser for changes to take effect."
echo ""

