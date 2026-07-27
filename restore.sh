#!/bin/bash
# Run after a fresh Omarchy install to restore your personal state.
#
# Prerequisites:
#   1. Install Arch Linux (base system)
#   2. Run Omarchy installer: curl -sL omarchy.app | bash
#   3. Clone this repo: git clone --recurse-submodules git@github.com:Achill113/dotfiles.git ~/dotfiles
#   4. Run: bash ~/dotfiles/restore.sh
set -eEo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Initializing submodules..."
git -C "$DOTFILES" submodule update --init --recursive

if ! command -v omarchy-theme-set &>/dev/null; then
  echo "ERROR: Omarchy is not installed. Run the Omarchy installer first:"
  echo "  curl -sL omarchy.app | bash"
  exit 1
fi

echo "==> Installing pacman packages..."
sudo pacman -S --needed --noconfirm - < "$DOTFILES/packages/pacman.txt"

if [[ -s "$DOTFILES/packages/aur.txt" ]]; then
  if command -v yay &>/dev/null; then
    echo "==> Installing AUR packages..."
    yay -S --needed --noconfirm - < "$DOTFILES/packages/aur.txt"
  else
    echo "WARNING: yay not found, skipping AUR packages. Install yay then run:"
    echo "  yay -S --needed --noconfirm - < $DOTFILES/packages/aur.txt"
  fi
fi

echo "==> Restoring Omarchy config..."
cp -a "$DOTFILES/config/omarchy/branding/." ~/.config/omarchy/branding/
cp -a "$DOTFILES/config/omarchy/extensions/." ~/.config/omarchy/extensions/
cp -a "$DOTFILES/config/omarchy/hooks/." ~/.config/omarchy/hooks/

THEME=$(cat "$DOTFILES/config/omarchy/current/theme.name" 2>/dev/null || true)
if [[ -n "$THEME" ]]; then
  echo "==> Setting theme: $THEME"
  omarchy-theme-set "$THEME"
fi

echo "==> Restoring fish config..."
mkdir -p ~/.config/fish/conf.d
cp -a "$DOTFILES/config/fish/conf.d/." ~/.config/fish/conf.d/
[[ -f "$DOTFILES/config/fish/config.fish" ]] && cp "$DOTFILES/config/fish/config.fish" ~/.config/fish/config.fish || true

echo "==> Restoring Ghostty config..."
cp "$DOTFILES/config/ghostty/config" ~/.config/ghostty/config

echo "==> Restoring git config..."
mkdir -p ~/.config/git
cp "$DOTFILES/config/git/config" ~/.config/git/config

echo "==> Linking neovim config..."
[[ -e ~/.config/nvim && ! -L ~/.config/nvim ]] && rm -rf ~/.config/nvim
ln -sfn "$DOTFILES/config/nvim" ~/.config/nvim

echo "==> Linking tmux config..."
[[ -e ~/.config/tmux && ! -L ~/.config/tmux ]] && rm -rf ~/.config/tmux
ln -sfn "$DOTFILES/config/tmux" ~/.config/tmux

echo "==> Restoring zsh config..."
cp "$DOTFILES/home/.zshrc" ~/.zshrc

echo "==> Restoring tmux-sessionizer..."
mkdir -p ~/.local/bin
cp "$DOTFILES/home/.local/bin/tmux-sessionizer" ~/.local/bin/tmux-sessionizer
chmod +x ~/.local/bin/tmux-sessionizer

echo ""
echo "Restore complete. Log out and back in for all changes to take effect."
