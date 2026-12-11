# Dotfiles

Personal macOS dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) and a [Homebrew](https://brew.sh/) Brewfile.

## Setup

### Prerequisites

- macOS with internet access. Homebrew may prompt you to install the Xcode Command Line Tools.
- Administrator access for Homebrew and applications that require it.
- Sign in to the Mac App Store to install the apps listed in the Brewfile.
- `~/dotfiles` must not already exist. Back up or move any existing dotfiles that conflict with the files in this repository; Stow will not overwrite them.

### Fresh install

Run this single command in Terminal:

```sh
script="$(curl -fsSL https://raw.githubusercontent.com/martijnhaex/dotfiles/main/install.sh)" && bash -c "$script"
```

The installer downloads the bootstrap script, which installs Homebrew and Git if needed and clones the repository into `~/dotfiles`. It then updates and upgrades packages, installs the Brewfile, cleans up Homebrew, and uses Stow to link the dotfiles into your home directory. You may be prompted for passwords or installation confirmations.

> **Warning:** The bootstrap runs `brew bundle cleanup --force`, which uninstalls Homebrew packages, casks, and taps not listed in the Brewfile. It also runs `brew cleanup --prune=all`. Review [install.sh](install.sh), [bootstrap.sh](bootstrap.sh), and [Brewfile](Brewfile) before running it.
