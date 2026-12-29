#!/bin/bash
# Setup dotfiles by creating symlinks to home folder

set -e
set -o pipefail
shopt -s nullglob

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

readonly BIN_FILES=("$DIR"/bin/*)
readonly FONT_FILES=("$DIR"/fonts/*)
readonly HERDR_CONFIG="$DIR/config/herdr/config.toml"
dry_run=false

run()
{
    if "$dry_run"; then
        printf 'Would run:'
        printf ' %q' "$@"
        printf '\n'
    else
        "$@"
    fi
}

validate_sources()
{
    local path

    for path in "${DOTFILES[@]}"; do
        if [[ ! -e "$DIR/$path" ]]; then
            printf 'Missing dotfile source: %s\n' "$DIR/$path" >&2
            return 1
        fi
    done

    for path in "${CONFIG_DIRS[@]}"; do
        if [[ ! -d "$DIR/config/$path" ]]; then
            printf 'Missing configuration directory: %s\n' "$DIR/config/$path" >&2
            return 1
        fi
    done

    for path in "${BIN_FILES[@]}" "${FONT_FILES[@]}" "$HERDR_CONFIG" "$DIR/config/herdr/herdr-plugin.toml"; do
        if [[ ! -f "$path" ]]; then
            printf 'Expected a regular file: %s\n' "$path" >&2
            return 1
        fi
    done
}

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

        if ! "$dry_run"; then
            echo "Backing up $destination to $backup"
        fi
        run mv --no-clobber --no-target-directory "$destination" "$backup"
    fi

    run ln --symbolic --no-target-directory "$source" "$destination"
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
    local file name
    run mkdir -p ~/bin
    for file in "${BIN_FILES[@]}"; do
        name=$(basename "$file")
        install_symlink "$file" ~/bin/"$name"
    done
}

install_default_packages()
{
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt update
        sudo apt install zsh powerline tmux fzf kitty picom rofi ruby neovim ripgrep jq
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install zsh tmux-powerline tmux fzf kitty picom rofi ruby neovim ripgrep jq
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S zsh powerline tmux fzf kitty picom rofi ruby neovim ripgrep jq
    else
        echo "Could not determine package manager. Packages not installed" >&2
    fi
}

install_tpm()
{
    local destination=~/.tmux/plugins/tpm
    if [[ -f "$destination/tpm" ]]; then
        echo "TPM already installed: $destination"
        return
    fi

    run git clone https://github.com/tmux-plugins/tpm "$destination"
}

install_fonts()
{
    local font name destination
    if ((${#FONT_FILES[@]} == 0)); then
        return
    fi

    run mkdir -p ~/.fonts
    for font in "${FONT_FILES[@]}"; do
        name=$(basename "$font")
        destination=~/.fonts/"$name"
        if [[ -e "$destination" || -L "$destination" ]]; then
            echo "Keeping existing font: $destination"
        else
            run cp --no-clobber --no-target-directory "$font" "$destination"
        fi
    done
    run fc-cache -fv
}

main()
{
    local dotfile configuration reply
    local usage="Usage: $0 [--dry-run]"
    if (($# == 1)); then
        case "$1" in
            --dry-run) dry_run=true ;;
            --help|-h) echo "$usage"; return ;;
            *) echo "$usage" >&2; return 2 ;;
        esac
    elif (($# != 0)); then
        echo "$usage" >&2
        return 2
    fi

    validate_sources

    if "$dry_run"; then
        echo "Dry run. Package installation is optional and is not shown here."
    else
        while true; do
            if ! read -r -p "Install default packages (y/n)? " reply; then
                echo "No answer received. Installation canceled." >&2
                return 1
            fi
            case $reply in
                y|Y ) install_default_packages; break;;
                n|N ) break;;
            esac
        done
    fi

    for dotfile in "${DOTFILES[@]}"; do
        install_dotfile "$dotfile"
    done

    run mkdir -p ~/.config
    for configuration in "${CONFIG_DIRS[@]}"; do
        install_configuration "$configuration"
    done

    run mkdir -p ~/.config/herdr
    install_symlink "$HERDR_CONFIG" ~/.config/herdr/config.toml
    if command -v herdr >/dev/null 2>&1; then
        run herdr plugin link "$DIR/config/herdr" --enabled
    else
        echo "After installing Herdr, rerun ./install.sh to enable pane navigation."
    fi

    install_bin_files
    install_fonts
    install_tpm
}

main "$@"
