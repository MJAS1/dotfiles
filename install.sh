#!/bin/bash
# Setup dotfiles by creating symlinks to home folder

set -e
set -o pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
readonly DIR

readonly DOTFILES=(
    shell/bashrc
    shell/zshrc
    shell/aliases
    shell/env
    shell/functions
    shell/screenrc
    git/gitconfig
    git/gitignore_global
    tmux/tmux.conf
    task/taskrc
    zsh
    vim
    task
)

readonly CONFIG_DIRS=(
    kitty
    i3
    polybar
    picom
    rofi
    nvim
)

install_symlink()
{
    local source=$1 destination=$2
    local backup suffix=0

    if [[ -L "$destination" && "$destination" -ef "$source" ]]; then
        echo "Already linked: $destination -> $source"
        return
    fi

    if [[ -e "$destination" || -L "$destination" ]]; then
        backup=$destination.bk
        while [[ -e "$backup" || -L "$backup" ]]; do
            suffix=$((suffix + 1))
            backup=$destination.bk.$suffix
        done

        echo "Backing up $destination to $backup"
        mv --no-clobber --no-target-directory "$destination" "$backup"
    fi

    ln --symbolic --no-target-directory "$source" "$destination"
}

install_dotfile()
{
    local dotfile
    dotfile=.$(basename "$1")
    install_symlink "$DIR/$1" ~/"$dotfile"
}

install_configuration()
{
    local config
    config=$(basename "$1")
    install_symlink "$DIR/config/$1" ~/.config/"$config"
}

install_bin_files()
{
    mkdir -p ~/bin
    for file in bin/*; do
        ln --symbolic --force "$DIR/$file" ~/bin/
    done
}

install_default_packages()
{
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt update
        sudo apt install zsh powerline tmux fzf vim kitty picom rofi ruby neovim ripgrep
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install zsh tmux-powerline tmux fzf vim kitty picom rofi ruby neovim ripgrep
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S zsh powerline tmux fzf vim kitty picom rofi ruby neovim ripgrep
    else
        echo "Could not determine package manager. Packages not installed" >&2
    fi

    # Install tmux plugin manager
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
}

install_fonts()
{
    mkdir -p ~/.fonts
    cp fonts/* ~/.fonts
    fc-cache -fv
}

main()
{
    while true; do
        read -p "Install default packages (y/n)? " -r
        case $REPLY in
            y|Y ) install_default_packages; break;;
            n|N ) break;;
        esac
    done

    for dotfile in "${DOTFILES[@]}"; do
        install_dotfile "$dotfile"
    done

    for configuration in "${CONFIG_DIRS[@]}"; do
        install_configuration "$configuration"
    done

    install_bin_files
    install_fonts
}

main
