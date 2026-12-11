#!/bin/zsh
set -e

echo "☕ Preparing Java installation..."

export SDKMAN_DIR="$(brew --prefix sdkman-cli)/libexec"
if [[ ! -s "${SDKMAN_DIR}/bin/sdkman-init.sh" ]]; then
  echo "⚠️ SDKMAN initialization script not found: ${SDKMAN_DIR}/bin/sdkman-init.sh" >&2
  exit 1
fi

source "${SDKMAN_DIR}/bin/sdkman-init.sh"

echo "🔄 Updating SDKMAN..."
sdk update

source "${SDKMAN_DIR}/bin/sdkman-init.sh"

echo "☕ Installing Java 27.0.1.1+5-librca..."
if ! sdk install java 27.0.1.1+5-librca; then
  echo "⚠️ Failed to install Java 27.0.1.1+5-librca." >&2
  exit 1
fi

echo "✅ Java installation complete."
