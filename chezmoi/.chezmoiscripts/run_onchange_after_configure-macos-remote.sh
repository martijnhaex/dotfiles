#!/bin/sh

set -euo pipefail

echo "🚀 Configuring Mac for remote development..."

# AC power: never sleep, but allow display to turn off.
echo "🔋 Configuring AC power and sleep settings..."
sudo pmset -c sleep 0
sudo pmset -c disksleep 0
sudo pmset -c displaysleep 5

# Network availability.
echo "🌐 Enabling network availability and wake-up..."
sudo pmset -a womp 1
sudo pmset -a tcpkeepalive 1

# Keep Power Nap enabled where supported.
echo "💤 Enabling Power Nap..."
sudo pmset -a powernap 1 || true

# Override lid-close sleep while on AC power.
echo "🔒 Disabling sleep while connected to power..."
sudo pmset -c disablesleep 1

echo "✅ macOS remote development configuration complete."

echo "📋 Current power management settings:"
pmset -g custom

echo "🎉 Your Mac is ready for remote development!"
