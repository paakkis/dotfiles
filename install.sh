#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

mode=${1:-install}
case "$mode" in
  install|--config-only|--dry-run) ;;
  *) echo "Usage: ./install.sh [--config-only | --dry-run]" >&2; exit 2 ;;
esac

packages=(zsh tmux nvim git opencode)
case "$(uname -s)" in
  Darwin) packages+=(iterm2 ghostty sketchybar skhd yabai borders) ;;
  Linux) ;; # WSL
  *) echo "Run inside macOS or WSL." >&2; exit 1 ;;
esac

if [[ $mode == install ]]; then
  if [[ $(uname -s) == Darwin ]]; then
    command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
    brew bundle --file=Brewfile
  else
    sudo apt-get update
    sudo apt-get install -y stow zsh tmux git curl unzip ripgrep fd-find fzf build-essential python3-venv
    # Older Ubuntu releases ship Neovim versions incompatible with the plugin lockfile.
    export PATH="$HOME/.local/bin:$PATH"
    if ! nvim --clean --headless -c 'if !has("nvim-0.11") | cquit | endif' -c qa 2>/dev/null; then
      if [[ -e $HOME/.local/bin/nvim || -L $HOME/.local/bin/nvim ]]; then
        echo "Upgrade your existing ~/.local/bin/nvim to 0.11+ first." >&2
        exit 1
      fi
      case "$(uname -m)" in
        x86_64) arch=x86_64 ;;
        aarch64) arch=arm64 ;;
        *) echo "Install Neovim 0.11+ for $(uname -m) first." >&2; exit 1 ;;
      esac
      archive="nvim-linux-$arch"
      mkdir -p "$HOME/.local/"{bin,opt}
      curl -fsSL "https://github.com/neovim/neovim/releases/download/v0.11.5/$archive.tar.gz" |
        tar -xz -C "$HOME/.local/opt"
      ln -s "../opt/$archive/bin/nvim" "$HOME/.local/bin/nvim"
    fi
  fi
fi

echo "Stow: ${packages[*]}"
if [[ $mode == --dry-run ]]; then
  exec stow -nv -d packages -t "$HOME" "${packages[@]}"
fi

# These are shared directories, not packages. Keep runtime files outside Git.
mkdir -p "$HOME/.config/"{opencode,git}
# Without ~/.gitconfig, `git config --global` can write identity into the Stow link.
if [[ ! -e $HOME/.gitconfig && ! -L $HOME/.gitconfig ]]; then
  touch "$HOME/.gitconfig"
fi
if [[ $(uname -s) == Darwin ]]; then
  mkdir -p "$HOME/Library/Application Support/iTerm2/DynamicProfiles"
fi
if [[ -d $HOME/.config/nvim/.git && ! -L $HOME/.config/nvim ]]; then
  echo "Move your existing Neovim checkout to a backup before linking." >&2
  exit 1
fi
stow -v -d packages -t "$HOME" "${packages[@]}"
[[ $mode == install ]] || exit 0

clone_once() {
  if [[ ! -d $2 ]]; then
    git clone --depth 1 "https://github.com/$1.git" "$2"
  fi
}
clone_once ohmyzsh/ohmyzsh "$HOME/.oh-my-zsh"
for plugin in tpm tmux-sensible tmux-resurrect tmux-continuum; do
  clone_once "tmux-plugins/$plugin" "$HOME/.tmux/plugins/$plugin"
done
echo 'Ready. Start zsh and open nvim to install plugins.'
if [[ ${SHELL:-} != */zsh ]]; then
  echo 'To make Zsh your login shell, run: chsh -s /bin/zsh'
fi
