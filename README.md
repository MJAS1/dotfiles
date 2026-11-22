![Test](https://github.com/MJAS1/dotfiles/workflows/Test/badge.svg)
# Dotfiles

Linux application configurations

## Installation

```bash
git clone https://github.com/MJAS1/dotfiles
cd dotfiles
./install.sh
```

Run `./install.sh --dry-run` to preview the links, backups, and other
installation commands. The installer asks before installing system packages
and installs the tmux plugin manager (TPM) separately if it is missing.
Existing fonts with the same filename are kept.
