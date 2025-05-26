#!/bin/sh

###################################
##          macos setup          ##
###################################

# Check for Homebrew and install it when not found
if ! command -v brew &> /dev/null; then
  echo "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make sure we’re working with the latest version of Homebrew and its formulae
brew update

# Upgrade outdated already-installed formulae
brew upgrade

# Install dependencies from Brewfile
brew bundle install

# Remove outdated versions of formulae and casks from the cellar
# Besides, this will run `brew autoremove` to remove all the hanging, no longer needed packages
brew cleanup --prune=all

# Use GNU Stow to symlink dotfiles from package directories into the home directory
stow .
