# Dotfiles

Personal macOS dotfiles currently managed with [GNU Stow](https://www.gnu.org/software/stow/) and a [Homebrew](https://brew.sh/) Brewfile. A migration to [chezmoi](https://www.chezmoi.io/) is being prepared.

## Setup

### Prerequisites

- macOS with internet access. Homebrew may prompt you to install the Xcode Command Line Tools.
- Administrator access for Homebrew and applications that require it.
- Sign in to the Mac App Store to install the apps listed in the Brewfile.
- `~/dotfiles` must not already exist. Back up or move any existing dotfiles that conflict with the files in this repository; Stow will not overwrite them.
1- Review any existing `~/Brewfile`, `~/.gitconfig`, `~/Work/ABB/Projects/.gitconfig`, `~/Work/WildGoose/Projects/.gitconfig`, `~/.ssh`, `~/.config/1Password/ssh/agent.toml`, `~/.config/uv/uv.toml`, `~/.config/yazi/yazi.toml`, `~/.config/ghostty/config`, and `~/.docker/config.json` configuration before installing; chezmoi may change them.

### Fresh install

Run this single command in Terminal:

```sh
script="$(curl -fsSL https://raw.githubusercontent.com/martijnhaex/dotfiles/main/install.sh)" && bash -c "$script"
```

The installer downloads the bootstrap script, which installs Homebrew, Git, and chezmoi if needed and clones the repository into `~/dotfiles`. Bootstrap initializes chezmoi, applies all chezmoi-managed files and scripts, and uses Stow to link the remaining dotfiles into your home directory. Chezmoi upgrades Homebrew packages and installs the Brewfile when needed. You may be prompted for passwords or installation confirmations.

> **Warning:** Every full chezmoi apply runs `brew upgrade`, including when invoked by bootstrap. The on-change script runs `brew bundle cleanup --force`, which uninstalls Homebrew packages, casks, and taps not listed in the Brewfile, and `brew cleanup --prune=all`, which removes outdated versions. Review [install.sh](install.sh), [bootstrap.sh](bootstrap.sh), the [Brewfile template](chezmoi/Brewfile.tmpl), and the [chezmoi scripts](chezmoi/.chezmoiscripts/) before running them.

## Chezmoi migration

The `.chezmoiroot` file points chezmoi at the `chezmoi/` directory, separate from the existing Stow files. Chezmoi manages the Brewfile, `.gitconfig`, `.zprofile`, SSH configuration, 1Password SSH agent configuration, the customer-only UV configuration, Docker configuration, Yazi configuration, and Ghostty configuration; Stow manages the remaining dotfiles. The Brewfile template has shared sections and separate personal, work, and customer sections; all existing packages remain shared until moved.

Once chezmoi is installed, initialize its local configuration:

```sh
chezmoi --source="$HOME/dotfiles" init
```

Chezmoi detects the device from the Mac model and chip and stores it locally as `.device` for future templates:

| Value | Device |
| --- | --- |
| `personal` | MacBook Pro M2 |
| `work` | MacBook Pro M4 |
| `customer` | MacBook Air M2 |

An unrecognized device prompts for a selection, which is remembered on later runs. Run `chezmoi --source="$HOME/dotfiles" init --prompt` to select again on an unrecognized device. Known model-and-chip combinations are always detected automatically; this assumes no two devices with the same combination need different profiles.

SSH files are selected by the existing device profile: personal includes no organization-specific files, work includes the WildGoose public key, and customer includes the ABB configuration and public key. To change the selection, update the conditions in `chezmoi/private_dot_ssh/private_config.tmpl` and the matching file exclusions in `chezmoi/.chezmoiignore`. Disabling an organization removes its include from the managed SSH config but does not delete previously installed files: remove unwanted files manually after reviewing them. WildGoose currently has no host configuration.

Chezmoi manages the existing general, ABB, and WildGoose public keys, but not private keys, known hosts, or SSH agent sockets. Restore any private keys separately. The SSH configuration uses the 1Password agent and retains the Colima include.

The Git configuration includes the chezmoi-managed ABB project config on customer devices and the WildGoose project config on work devices. Personal devices include neither. Changing devices does not delete previously installed project configs; remove unwanted files manually after reviewing them. Azure DevOps HTTPS authentication relies on an existing Git credential helper; credentials are not stored in this repository. Configure a helper separately if needed.

The 1Password SSH agent configuration enables the Private vault on every device, the ABB vault on customer devices, and the Wild Goose vault on work devices. Edit `chezmoi/dot_config/1Password/ssh/agent.toml.tmpl` to change this. Stow ignores the 1Password directory, including any old or untracked files.

On macOS 27, if `op vault list` reports that no accounts are configured despite the desktop app's CLI integration being enabled, open **System Settings > Privacy & Security > Files & Folders** and enable **Data shared by 1Password** for the terminal app (or the IDE when using its terminal). Quit and reopen that app, then retry. If the permission is not listed, run the command and allow access when macOS prompts. Authenticate with Touch ID or system authentication when prompted; manually adding the account is not necessary. See the [1Password troubleshooting guide](https://www.1password.dev/cli/app-integration/) for details.

The Ghostty configuration is managed from `chezmoi/dot_config/ghostty/config`. Stow ignores the Ghostty directory, including any old or untracked files.

The UV configuration is managed from `chezmoi/dot_config/uv/uv.toml.tmpl` on customer devices only. It reads the Azure DevOps feed token from the `op://ABB/dev.azure.com API Token/credential` 1Password reference; Stow ignores the UV directory, including any old or untracked files.

The Docker configuration is managed from `chezmoi/dot_docker/config.json.tmpl`; it includes the three Azure registry auth entries on customer devices only. Stow ignores `.docker/config.json`.

The Yazi configuration is managed from `chezmoi/dot_config/yazi/yazi.toml` on all devices. Stow ignores the Yazi directory, including any old or untracked files.

The `.zprofile` template adds JetBrains Toolbox scripts to `PATH` on personal and work devices only.

The default configuration is stored in `~/.config/chezmoi/chezmoi.toml`; if `~/.config` is a Stow link into this repository, that file will physically reside in the repository and should remain untracked.

Inspect the current managed state without changing the home directory:

```sh
chezmoi --source="$HOME/dotfiles" managed
chezmoi --source="$HOME/dotfiles" diff
```

To update packages after changing `chezmoi/Brewfile.tmpl`, review the diff and apply the source state:

```sh
chezmoi --source="$HOME/dotfiles" diff
chezmoi --source="$HOME/dotfiles" apply
```

A separate script runs `brew upgrade` before each full chezmoi apply, even when the Brewfile has not changed. An on-change script runs `brew bundle install`, `brew cleanup --prune=all`, and `brew bundle cleanup --force` after the Brewfile is applied, the first time and whenever its rendered contents change. **This removes packages not listed in the device's rendered Brewfile**, including manually installed packages and entries moved to another device's section. Bootstrap invokes both scripts; applying only `~/Brewfile` does not run them.

Bundle installation uses normal output by default. Set `BREW_BUNDLE_VERBOSE=1` when running chezmoi or bootstrap to enable verbose output for the on-change script. Changing it alone does not trigger the script.

Migrate configurations individually after reviewing them. Bootstrap applies all chezmoi-managed files, including those added later. On existing installations, Stow may have symlinked whole directories such as `~/.config`, `~/.docker`, or `~/.ssh` into this repository. Before applying chezmoi changes, back up and carefully replace those directory links with real directories, preserving their untracked contents and any active agent sockets. Also replace any Stow symlinks at `~/.config/uv`, `~/.config/yazi`, `~/.config/ghostty`, or `~/.docker/config.json`, or their managed files, before applying; back up any local changes first. Bootstrap refuses to apply while `~/.ssh`, `~/.docker`, `~/.docker/config.json`, or any component of the 1Password agent, UV, Yazi, or Ghostty configuration paths is a symlink; direct chezmoi applies require the same precaution. Do not have both tools manage the same target. Review machine-specific state and sensitive files separately rather than importing entire directories.

After each migration, inspect `chezmoi --source="$HOME/dotfiles" diff` before applying. Do not switch the bootstrap away from Stow until the required configurations have been migrated and verified.
