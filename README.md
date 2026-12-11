# Dotfiles

Personal macOS dotfiles currently managed with [GNU Stow](https://www.gnu.org/software/stow/) and a [Homebrew](https://brew.sh/) Brewfile. A migration to [chezmoi](https://www.chezmoi.io/) is being prepared.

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

> **Warning:** The bootstrap runs `brew bundle cleanup --force`, which uninstalls Homebrew packages, casks, and taps not listed in the Brewfile. It also runs `brew upgrade` and `brew cleanup --prune=all`, which can change or remove installed package versions. Review [install.sh](install.sh), [bootstrap.sh](bootstrap.sh), and [Brewfile](Brewfile) before running it.

## Chezmoi migration

The `.chezmoiroot` file points chezmoi at the `chezmoi/` directory, separate from the existing Stow files. This directory currently contains no managed configuration, so Stow remains the active manager. The Brewfile is unchanged in structure and applies to all machines; device-specific application choices can be added later.

Once chezmoi is installed, inspect its current state without changing the home directory:

```sh
chezmoi --source="$HOME/dotfiles" managed
chezmoi --source="$HOME/dotfiles" diff
```

Migrate configurations individually after reviewing them. On existing installations, Stow may have symlinked whole directories such as `~/.config` or `~/.ssh` into this repository. Before applying chezmoi changes, back up and carefully replace those directory links with real directories, preserving their untracked contents. Do not have both tools manage the same target. Review machine-specific state and sensitive files separately rather than importing entire directories.

After each migration, inspect `chezmoi --source="$HOME/dotfiles" diff` before applying. Do not switch the bootstrap away from Stow until the required configurations have been migrated and verified.
