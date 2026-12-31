#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_SUFFIX="$(date '+%Y%m%d-%H%M%S')"
CHECK_ONLY=false
CHECK_FAILED=false

if [[ "${1:-}" == "--check" ]]; then
    CHECK_ONLY=true
elif [[ $# -gt 0 ]]; then
    echo "Usage: $0 [--check]" >&2
    exit 2
fi

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

backup_and_remove() {
    local destination="$1"

    if [[ -L "$destination" || -f "$destination" || -d "$destination" ]]; then
        local backup="${destination}.backup-${BACKUP_SUFFIX}"
        if [[ -e "$backup" || -L "$backup" ]]; then
            backup="${backup}-$$"
        fi
        printf "${YELLOW}Backing up %s to %s${NC}\n" "$destination" "$backup"
        mv "$destination" "$backup"
    fi
}

link_file() {
    local source="$1"
    local destination="$2"

    if [[ ! -e "$source" && ! -L "$source" ]]; then
        return
    fi

    if [[ "$CHECK_ONLY" == true ]] && [[ ! -e "$destination" && ! -L "$destination" ]]; then
        printf "${YELLOW}Not linked:${NC} %s -> %s\n" "$destination" "$source"
        CHECK_FAILED=true
        return
    fi

    if [[ -e "$destination" || -L "$destination" ]]; then
        if [[ -L "$destination" ]] && [[ "$(readlink "$destination")" == "$source" ]]; then
            printf "${GREEN}Already linked:${NC} %s\n" "$destination"
            return
        fi
        if [[ "$CHECK_ONLY" == true ]]; then
            printf "${YELLOW}Needs update:${NC} %s\n" "$destination"
            CHECK_FAILED=true
            return
        fi
        backup_and_remove "$destination"
    fi

    mkdir -p "$(dirname "$destination")"
    ln -s "$source" "$destination"
    printf "${GREEN}Linked:${NC} %s -> %s\n" "$destination" "$source"
}

link_directory() {
    local source="$1"
    local destination="$2"

    if [[ -d "$source" ]]; then
        link_file "$source" "$destination"
    fi
}

if [[ "$CHECK_ONLY" == true ]]; then
    echo -e "${YELLOW}Checking dotfiles links...${NC}"
else
    echo -e "${GREEN}Installing dotfiles...${NC}"
fi

# Shells
link_file "$DOTFILES_DIR/bash/bashrc" "$HOME/.bashrc"
link_file "$DOTFILES_DIR/bash/bash_profile" "$HOME/.bash_profile"
link_file "$DOTFILES_DIR/bash/funcrc" "$HOME/.bash_functions"
link_file "$DOTFILES_DIR/zsh/zshrc" "$HOME/.zshrc"
link_file "$DOTFILES_DIR/fish/config.fish" "$XDG_CONFIG_HOME/fish/config.fish"
link_directory "$DOTFILES_DIR/elvish" "$XDG_CONFIG_HOME/elvish"
link_file "$DOTFILES_DIR/xonsh/xonshrc" "$XDG_CONFIG_HOME/xonsh/xonshrc"

# Editors
link_file "$DOTFILES_DIR/vim/vimrc" "$HOME/.vimrc"
link_file "$DOTFILES_DIR/vim/gvimrc" "$HOME/.gvimrc"
link_directory "$DOTFILES_DIR/vim" "$HOME/.vim"
link_file "$DOTFILES_DIR/emacs/init.el" "$HOME/.emacs.d/init.el"
link_file "$DOTFILES_DIR/nano/nanorc" "$HOME/.nanorc"
link_file "$DOTFILES_DIR/editorconfig/editorconfig" "$HOME/.editorconfig"

# Version control and package tools
link_file "$DOTFILES_DIR/git/gitconfig" "$HOME/.gitconfig"
link_file "$DOTFILES_DIR/git/gitignore" "$HOME/.gitignore"
link_file "$DOTFILES_DIR/mercurial/hgignore" "$HOME/.hgignore"
link_file "$DOTFILES_DIR/conda/condarc" "$HOME/.condarc"
link_directory "$DOTFILES_DIR/pixi" "$XDG_CONFIG_HOME/pixi"

# Terminal and network tools
link_file "$DOTFILES_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
link_file "$DOTFILES_DIR/screen/screenrc" "$HOME/.screenrc"
link_file "$DOTFILES_DIR/curl/curlrc" "$HOME/.curlrc"
link_file "$DOTFILES_DIR/wget/wgetrc" "$HOME/.wgetrc"

# Application-specific tools
link_file "$DOTFILES_DIR/pymol/pymolrc" "$HOME/.pymol/pymolrc"
if [[ "$(uname -s)" == "Darwin" ]]; then
    vscode_config_dirs=(
        "$HOME/Library/Application Support/Code/User"
        "$HOME/Library/Application Support/Code - Insiders/User"
    )
else
    vscode_config_dirs=(
        "$XDG_CONFIG_HOME/Code/User"
        "$XDG_CONFIG_HOME/Code - Insiders/User"
    )
fi
for vscode_config_dir in "${vscode_config_dirs[@]}"; do
    if [[ -d "$vscode_config_dir" ]]; then
        link_file "$DOTFILES_DIR/vscode/markdown-pdf.css" "$vscode_config_dir/markdown-pdf.css"
    fi
done

if [[ "$CHECK_ONLY" != true ]]; then
    mkdir -p "$HOME/.local/bin" "$HOME/.ssh" "$HOME/.julia" "$HOME/.jupyter"
    echo -e "${GREEN}Dotfiles installation complete!${NC}"
else
    if [[ "$CHECK_FAILED" == true ]]; then
        exit 1
    fi
    echo -e "${GREEN}Dotfiles links are up to date.${NC}"
fi
