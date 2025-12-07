#!/bin/bash

# =============================================================================
# Certificate Generation Script for Secure Portal
# Homework 13-14: Information Security
# 
# This script generates:
# 1. Root CA certificate
# 2. Server certificate for NGINX (*.example.com)
# 3. Client certificate for mTLS authentication
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CERTS_DIR="$PROJECT_DIR/nginx/certs"
CLIENT_CERTS_DIR="$PROJECT_DIR/client-certs"

# Certificate validity in days
CA_VALIDITY=3650      # 10 years
SERVER_VALIDITY=365   # 1 year
CLIENT_VALIDITY=365   # 1 year

# Subject information
CA_SUBJECT="/C=RU/ST=Moscow/L=Moscow/O=Secure Portal/OU=Security/CN=Secure Portal Root CA"
SERVER_SUBJECT="/C=RU/ST=Moscow/L=Moscow/O=Secure Portal/OU=Security/CN=example.com"
CLIENT_SUBJECT="/C=RU/ST=Moscow/L=Moscow/O=Secure Portal/OU=Users/CN=Test User"

echo "=============================================="
echo "Certificate Generation for Secure Portal"
echo "=============================================="
echo ""

# Create directories
mkdir -p "$CERTS_DIR"
mkdir -p "$CLIENT_CERTS_DIR"

echo "[1/6] Generating Root CA private key..."
openssl genrsa -out "$CERTS_DIR/ca.key" 4096

echo "[2/6] Generating Root CA certificate..."
openssl req -new -x509 -days $CA_VALIDITY \
    -key "$CERTS_DIR/ca.key" \
    -out "$CERTS_DIR/ca.crt" \
    -subj "$CA_SUBJECT"

echo "[3/6] Generating Server private key..."
openssl genrsa -out "$CERTS_DIR/server.key" 2048

echo "[4/6] Generating Server CSR and certificate..."
# Create server extensions config
cat > "$CERTS_DIR/server.ext" << EOF
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
subjectAltName = @alt_names

[alt_names]
DNS.1 = example.com
DNS.2 = *.example.com
DNS.3 = api.example.com
DNS.4 = auth.example.com
DNS.5 = localhost
IP.1 = 127.0.0.1
EOF

# Generate server CSR
openssl req -new \
    -key "$CERTS_DIR/server.key" \
    -out "$CERTS_DIR/server.csr" \
    -subj "$SERVER_SUBJECT"

# Sign server certificate with CA
openssl x509 -req -days $SERVER_VALIDITY \
    -in "$CERTS_DIR/server.csr" \
    -CA "$CERTS_DIR/ca.crt" \
    -CAkey "$CERTS_DIR/ca.key" \
    -CAcreateserial \
    -out "$CERTS_DIR/server.crt" \
    -extfile "$CERTS_DIR/server.ext"

echo "[5/6] Generating Client private key..."
openssl genrsa -out "$CLIENT_CERTS_DIR/client.key" 2048

echo "[6/6] Generating Client CSR and certificate..."
# Create client extensions config
cat > "$CLIENT_CERTS_DIR/client.ext" << EOF
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = clientAuth
EOF

# Generate client CSR
openssl req -new \
    -key "$CLIENT_CERTS_DIR/client.key" \
    -out "$CLIENT_CERTS_DIR/client.csr" \
    -subj "$CLIENT_SUBJECT"

# Sign client certificate with CA
openssl x509 -req -days $CLIENT_VALIDITY \
    -in "$CLIENT_CERTS_DIR/client.csr" \
    -CA "$CERTS_DIR/ca.crt" \
    -CAkey "$CERTS_DIR/ca.key" \
    -CAcreateserial \
    -out "$CLIENT_CERTS_DIR/client.crt" \
    -extfile "$CLIENT_CERTS_DIR/client.ext"

# Create PKCS12 bundle for browser import
echo ""
echo "Creating PKCS12 bundle for browser import..."
openssl pkcs12 -export \
    -out "$CLIENT_CERTS_DIR/client.p12" \
    -inkey "$CLIENT_CERTS_DIR/client.key" \
    -in "$CLIENT_CERTS_DIR/client.crt" \
    -certfile "$CERTS_DIR/ca.crt" \
    -passout pass:changeit

# Copy CA to client directory for convenience
cp "$CERTS_DIR/ca.crt" "$CLIENT_CERTS_DIR/ca.crt"

# Cleanup temporary files
rm -f "$CERTS_DIR/server.csr" "$CERTS_DIR/server.ext"
rm -f "$CLIENT_CERTS_DIR/client.csr" "$CLIENT_CERTS_DIR/client.ext"

echo ""
echo "=============================================="
echo "Certificate generation completed!"
echo "=============================================="
echo ""
echo "Generated files:"
echo ""
echo "CA Certificate (for browser trust store):"
echo "  $CERTS_DIR/ca.crt"
echo ""
echo "Server Certificate (for NGINX):"
echo "  $CERTS_DIR/server.crt"
echo "  $CERTS_DIR/server.key"
echo ""
echo "Client Certificate (for mTLS):"
echo "  $CLIENT_CERTS_DIR/client.crt"
echo "  $CLIENT_CERTS_DIR/client.key"
echo "  $CLIENT_CERTS_DIR/client.p12 (password: changeit)"
echo ""
echo "=============================================="
echo "Next steps:"
echo "=============================================="
echo ""
echo "1. Add to /etc/hosts:"
echo "   127.0.0.1 example.com api.example.com auth.example.com"
echo ""
echo "2. Import CA certificate to your system/browser:"
echo ""
echo "   macOS:"
echo "     sudo security add-trusted-cert -d -r trustRoot \\"
echo "       -k /Library/Keychains/System.keychain $CERTS_DIR/ca.crt"
echo ""
echo "   Linux (Ubuntu/Debian):"
echo "     sudo cp $CERTS_DIR/ca.crt /usr/local/share/ca-certificates/"
echo "     sudo update-ca-certificates"
echo ""
echo "3. Import client certificate to browser:"
echo "   - Open browser settings → Certificates → Import"
echo "   - Select $CLIENT_CERTS_DIR/client.p12"
echo "   - Password: changeit"
echo ""
echo "4. Start the application:"
echo "   docker compose up -d"
echo ""
echo "5. Access the application:"
echo "   https://example.com"
echo ""

