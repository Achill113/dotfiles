#!/bin/bash
# Run after a fresh install (Arch+Omarchy or macOS) to restore your personal state.
#
# Linux prerequisites:
#   1. Install Arch Linux (base system)
#   2. Run Omarchy installer: curl -sL omarchy.app | bash
# macOS prerequisites:
#   1. Install Xcode Command Line Tools: xcode-select --install
#
# Then, on either platform:
#   1. Clone this repo: git clone --recurse-submodules git@github.com:Achill113/dotfiles.git ~/dotfiles
#   2. Run: bash ~/dotfiles/restore.sh
set -eEo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname)"

echo "==> Initializing submodules..."
git -C "$DOTFILES" submodule update --init --recursive

if ! command -v brew &>/dev/null; then
  echo "==> Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv 2>/dev/null || /home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

if [[ "$OS" == "Linux" ]]; then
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
fi

echo "==> Installing Homebrew packages..."
brew bundle --file="$DOTFILES/packages/Brewfile"

if [[ "$OS" != "Linux" ]]; then
  echo "==> Installing macOS-only Homebrew packages..."
  grep -oE '^tap "[^"]+"' "$DOTFILES/packages/Brewfile.macos" | cut -d'"' -f2 | xargs brew trust --tap
  brew bundle --file="$DOTFILES/packages/Brewfile.macos"
fi

if [[ "$OS" == "Linux" ]]; then
  echo "==> Restoring Omarchy config..."
  cp -a "$DOTFILES/config/omarchy/branding/." ~/.config/omarchy/branding/
  cp -a "$DOTFILES/config/omarchy/extensions/." ~/.config/omarchy/extensions/
  cp -a "$DOTFILES/config/omarchy/hooks/." ~/.config/omarchy/hooks/

  THEME=$(cat "$DOTFILES/config/omarchy/current/theme.name" 2>/dev/null || true)
  if [[ -n "$THEME" ]]; then
    echo "==> Setting theme: $THEME"
    omarchy-theme-set "$THEME"
  fi
fi

if [[ "$OS" != "Linux" ]]; then
  echo "==> Restoring AeroSpace + borders config..."
  cp "$DOTFILES/home/.aerospace.toml" ~/.aerospace.toml
  mkdir -p ~/.config/borders
  cp "$DOTFILES/config/borders/bordersrc" ~/.config/borders/bordersrc
  chmod +x ~/.config/borders/bordersrc
fi

echo "==> Restoring Ghostty config..."
mkdir -p ~/.config/ghostty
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
mkdir -p ~/.config/tmux-sessionizer
cp "$DOTFILES/config/tmux-sessionizer/tmux-sessionizer.conf" ~/.config/tmux-sessionizer/tmux-sessionizer.conf

echo "==> Linking herdr config..."
[[ -e ~/.config/herdr && ! -L ~/.config/herdr ]] && rm -rf ~/.config/herdr
ln -sfn "$DOTFILES/config/herdr" ~/.config/herdr
for script in herdr-navigate herdr-sessionizer; do
  ln -sfn "$DOTFILES/config/herdr/bin/$script" ~/.local/bin/$script
done

echo ""
echo "Restore complete. Log out and back in for all changes to take effect."
