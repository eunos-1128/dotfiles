# Dotfiles

A personal collection of portable configuration files for shells and development tools. The installer uses explicit destination mappings instead of guessing based on directory names.

## What's Included

This repository contains configuration files for:

- PyMOL configuration
- Shell configuration (bash, zsh)
- Text editor settings (vim, etc.)
- Git configuration
- And more...

## Installation

```shell
git clone https://github.com/eunos-1128/dotfiles.git
cd dotfiles
./install.sh
```

The installer creates the expected symlinks in `$HOME` and backs up existing regular files or directories as `*.backup-YYYYMMDD-HHMMSS`. Re-running the installer leaves correct symlinks unchanged.

Use `./install.sh --check` to show missing or outdated links without changing anything.

Run `python3 -m unittest discover -s tests` to test the installer's check mode and Fish configuration in temporary home directories. Fish tests require Fish to be installed.

Machine-specific tools are loaded only when they are installed. Examples include Conda, Mamba, Juliaup, Cargo, Pixi, and fastfetch.

The installer uses `$XDG_CONFIG_HOME` for XDG configuration links, defaulting to `~/.config`.

Machine-specific shell settings can be kept outside this repository:

- Bash: `~/.bashrc.local`
- Zsh: `~/.zshrc.local`
- Fish: `$XDG_CONFIG_HOME/fish/config.local.fish` (defaults to `~/.config/fish/config.local.fish`)

## Usage in GitHub Codespaces

GitHub Codespaces can run `install.sh` automatically as a dotfiles installer. The script does not depend on the repository being stored at a fixed path.

## Customization

Modify configuration files in this repository, then run `./install.sh` again to refresh the symlinks.

