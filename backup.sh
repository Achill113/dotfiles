#!/bin/bash
# Run from any directory to snapshot current system state into this repo.
set -eEo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname)"

echo "==> Exporting Homebrew package list..."
brew bundle dump --force --file="$DOTFILES/packages/Brewfile"
# Keep macOS-only entries (and their description comments) out of the cross-platform Brewfile.
awk 'NR == FNR { if (match($0, /^(tap|brew|cask) "[^"]+"/)) macos[substr($0, RSTART, RLENGTH)] = 1; next }
     /^#/ { pending = pending $0 "\n"; next }
     match($0, /^(tap|brew|cask) "[^"]+"/) && (substr($0, RSTART, RLENGTH) in macos) { pending = ""; next }
     { printf "%s", pending; pending = ""; print }
     END { printf "%s", pending }' \
  "$DOTFILES/packages/Brewfile.macos" "$DOTFILES/packages/Brewfile" > "$DOTFILES/packages/Brewfile.tmp"
mv "$DOTFILES/packages/Brewfile.tmp" "$DOTFILES/packages/Brewfile"

if [[ "$OS" == "Linux" ]]; then
  echo "==> Exporting pacman package lists..."
  pacman -Qqe > "$DOTFILES/packages/pacman.txt"
  pacman -Qqm > "$DOTFILES/packages/aur.txt"

  echo "==> Backing up Omarchy config..."
  cp ~/.config/omarchy/current/theme.name "$DOTFILES/config/omarchy/current/theme.name" 2>/dev/null || true
  rsync -a --delete ~/.config/omarchy/branding/ "$DOTFILES/config/omarchy/branding/"
  rsync -a --delete ~/.config/omarchy/extensions/ "$DOTFILES/config/omarchy/extensions/"
  rsync -a --delete ~/.config/omarchy/hooks/ "$DOTFILES/config/omarchy/hooks/"
fi

if [[ "$OS" != "Linux" ]]; then
  echo "==> Backing up AeroSpace + borders config..."
  cp ~/.aerospace.toml "$DOTFILES/home/.aerospace.toml"
  mkdir -p "$DOTFILES/config/borders"
  cp ~/.config/borders/bordersrc "$DOTFILES/config/borders/bordersrc"
fi

echo "==> Backing up Ghostty config..."
cp ~/.config/ghostty/config "$DOTFILES/config/ghostty/config"

echo "==> Backing up git config..."
cp ~/.config/git/config "$DOTFILES/config/git/config"

echo "==> Backing up zsh config..."
mkdir -p "$DOTFILES/home"
cp ~/.zshrc "$DOTFILES/home/.zshrc"

echo "==> Backing up tmux-sessionizer..."
mkdir -p "$DOTFILES/home/.local/bin"
cp ~/.local/bin/tmux-sessionizer "$DOTFILES/home/.local/bin/tmux-sessionizer"
mkdir -p "$DOTFILES/config/tmux-sessionizer"
cp ~/.config/tmux-sessionizer/tmux-sessionizer.conf "$DOTFILES/config/tmux-sessionizer/tmux-sessionizer.conf"

echo "==> Checking submodule state..."
git -C "$DOTFILES" submodule foreach 'git diff --quiet && git diff --cached --quiet || echo "  WARNING: uncommitted changes in $name -- commit/push those separately, then rerun backup.sh"'

echo "==> Committing..."
cd "$DOTFILES"
git add -A
if ! git diff --cached --quiet; then
  git commit -m "backup: $(date '+%Y-%m-%d %H:%M')"
  echo ""
  echo "Done. Push to remote with: git push"
else
  echo "Nothing changed since last backup."
fi
