#!/bin/bash
# Run after a fresh Omarchy install to restore your personal state.
#
# Prerequisites:
#   1. Install Arch Linux (base system)
#   2. Run Omarchy installer: curl -sL omarchy.app | bash
#   3. Clone this repo: git clone <your-github-url> ~/dotfiles
#   4. Run: bash ~/dotfiles/restore.sh
set -eEo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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

if [[ ! -d ~/.config/nvim/.git ]]; then
  echo "==> Cloning neovim config..."
  rm -rf ~/.config/nvim
  git clone https://github.com/Achill113/nvim.git ~/.config/nvim
else
  echo "==> Neovim config already present, skipping clone."
fi

echo ""
echo "Restore complete. Log out and back in for all changes to take effect."
