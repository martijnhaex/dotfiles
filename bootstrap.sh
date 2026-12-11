#!/bin/bash

set -e

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

if [ "$#" -gt 1 ] || { [ "$#" -eq 1 ] && [ "$1" != "--install" ]; }; then
  echo "Usage: bash bootstrap.sh [--install]" >&2
  exit 1
fi

if [ "${1:-}" = "--install" ] && { [ -e "$HOME/dotfiles" ] || [ -L "$HOME/dotfiles" ]; }; then
  echo "$HOME/dotfiles already exists. Move it before installing." >&2
  exit 1
fi

###################################
##          macos setup          ##
###################################

# Check for Homebrew and install it when not found
if ! command -v brew > /dev/null 2>&1; then
  echo "Installing Homebrew"
  installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  /bin/bash -c "$installer"
fi

# Make sure we’re working with the latest version of Homebrew and its formulae
brew update

if [ "${1:-}" = "--install" ]; then
  if ! brew list --versions git > /dev/null; then
    brew install git
  fi
  "$(brew --prefix git)/bin/git" clone https://github.com/martijnhaex/dotfiles.git "$HOME/dotfiles"
  cd "$HOME/dotfiles"
else
  cd "$(dirname "$0")"
fi

# Upgrade outdated already-installed formulae
brew upgrade

# Install dependencies from Brewfile
brew bundle install

# Remove outdated versions of formulae and casks from the cellar
# Besides, this will run `brew autoremove` to remove all the hanging, no longer needed packages
brew cleanup --prune=all

# Remove all Homebrew packages, casks, and taps not listed in the Brewfile
# WARNING: This is a destructive action — it will uninstall anything not declared in the Brewfile
brew bundle cleanup --force

# Use GNU Stow to symlink dotfiles from package directories into the home directory
stow .
