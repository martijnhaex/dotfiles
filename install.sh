#!/bin/bash

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "❌ This installer supports macOS only." >&2
  exit 1
fi

script="$(mktemp)"
trap 'rm -f "$script"' EXIT

echo "📥 Downloading bootstrap script..."
curl -fsSL https://raw.githubusercontent.com/martijnhaex/dotfiles/main/bootstrap.sh -o "$script"
bash "$script" --install
