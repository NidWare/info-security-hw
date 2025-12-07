#!/bin/bash

# =============================================================================
# Client Certificate Installation Script for macOS
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CLIENT_P12="$PROJECT_DIR/client-certs/client.p12"

echo "=============================================="
echo "Installing Client Certificate on macOS"
echo "=============================================="
echo ""

if [ ! -f "$CLIENT_P12" ]; then
    echo "Error: Client certificate not found at $CLIENT_P12"
    echo "Please run generate-certs.sh first."
    exit 1
fi

echo "Importing client certificate to login keychain..."
echo "Password for the certificate: changeit"
echo ""

security import "$CLIENT_P12" -k ~/Library/Keychains/login.keychain-db \
    -P changeit -T /Applications/Safari.app \
    -T "/Applications/Google Chrome.app" \
    -T /Applications/Firefox.app 2>/dev/null || true

echo ""
echo "Done! Client certificate has been installed."
echo ""
echo "Notes:"
echo "  - You may need to restart your browser for changes to take effect."
echo "  - When accessing https://example.com, your browser should prompt"
echo "    you to select the client certificate."
echo ""

