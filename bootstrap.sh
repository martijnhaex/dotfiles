#!/bin/sh

###################################
##          macos setup          ##
###################################

# Check for Homebrew and install it when not found
if ! command -v brew &> /dev/null; then
  echo "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install dependencies from Brewfile
brew bundle install
