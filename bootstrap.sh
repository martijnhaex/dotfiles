#!/bin/bash

set -eo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

if [ "$#" -gt 1 ] || { [ "$#" -eq 1 ] && [ "$1" != "--install" ]; }; then
  echo "⚠️ Usage: bash bootstrap.sh [--install]" >&2
  exit 1
fi

if [ "${1:-}" = "--install" ] && { [ -e "$HOME/dotfiles" ] || [ -L "$HOME/dotfiles" ]; }; then
  echo "❌ $HOME/dotfiles already exists. Move it before installing." >&2
  exit 1
fi

# ---------------------------------------------------------
# Homebrew
# ---------------------------------------------------------
if ! command -v brew > /dev/null 2>&1; then
  echo "🍺 Installing Homebrew..."
  installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  /bin/bash -c "$installer"
fi

# Make sure we’re working with the latest version of Homebrew and its formulae
echo "🔄 Updating Homebrew..."
brew update

if [ "${1:-}" = "--install" ]; then
  if ! brew list --versions git > /dev/null; then
    echo "📦 Installing Git..."
    brew install git
  fi
  echo "📥 Cloning dotfiles..."
  "$(brew --prefix git)/bin/git" clone https://github.com/martijnhaex/dotfiles.git "$HOME/dotfiles"
  cd "$HOME/dotfiles"
else
  cd "$(dirname "$0")"
fi

# ---------------------------------------------------------
# Chezmoi
# ---------------------------------------------------------
if ! brew list --versions chezmoi > /dev/null; then
  echo "🍺 Installing chezmoi..."
  brew install chezmoi
fi

if ! command -v chezmoi > /dev/null 2>&1; then
  echo "❌ Chezmoi is not available on PATH." >&2
  exit 1
fi
echo "✅ Chezmoi is available."

echo "🔧 Initializing chezmoi..."
chezmoi --source="$PWD" init

if [ -L "$HOME/.ssh" ]; then
  echo "❌ ~/.ssh is a symlink. Replace it with a real directory, preserving its contents, before applying chezmoi." >&2
  exit 1
fi

for path in "$HOME/.config" "$HOME/.config/1Password" "$HOME/.config/1Password/ssh" "$HOME/.config/1Password/ssh/agent.toml" "$HOME/.config/uv" "$HOME/.config/uv/uv.toml" "$HOME/.config/yazi" "$HOME/.config/yazi/yazi.toml" "$HOME/.config/ghostty" "$HOME/.config/ghostty/config" "$HOME/.docker" "$HOME/.docker/config.json"; do
  if [ -L "$path" ]; then
    echo "❌ $path is a symlink. Replace it with a real directory or file, preserving its contents, before applying chezmoi." >&2
    exit 1
  fi
done

echo "🔧 Applying chezmoi configuration..."
chezmoi --source="$PWD" apply --less-interactive
if ! chezmoi --source="$PWD" cat "$HOME/Brewfile" | cmp -s - "$HOME/Brewfile"; then
  echo "❌ The managed Brewfile was not applied." >&2
  exit 1
fi

# ---------------------------------------------------------
# Chezmoi
# ---------------------------------------------------------
echo "🔗 Linking remaining dotfiles with Stow..."
stow .
echo "✅ Dotfiles setup complete."
