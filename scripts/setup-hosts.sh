#!/bin/bash

# =============================================================================
# /etc/hosts Setup Script
# Adds required DNS entries for Secure Portal
# =============================================================================

set -e

HOSTS_ENTRIES="127.0.0.1 example.com api.example.com auth.example.com"

echo "=============================================="
echo "Setting up /etc/hosts entries"
echo "=============================================="
echo ""

# Check if entries already exist
if grep -q "example.com" /etc/hosts 2>/dev/null; then
    echo "Entries already exist in /etc/hosts:"
    grep "example.com" /etc/hosts
    echo ""
    read -p "Do you want to update them? (y/n): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping /etc/hosts update."
        exit 0
    fi
    # Remove existing entries
    sudo sed -i.bak '/example\.com/d' /etc/hosts
fi

echo "Adding entries to /etc/hosts..."
echo "$HOSTS_ENTRIES" | sudo tee -a /etc/hosts > /dev/null

echo ""
echo "Done! Added the following entry:"
echo "  $HOSTS_ENTRIES"
echo ""
echo "You can verify with: cat /etc/hosts | grep example"

