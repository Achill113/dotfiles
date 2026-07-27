#!/bin/bash
# Run from any directory to snapshot current system state into this repo.
set -eEo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Exporting package lists..."
pacman -Qqe > "$DOTFILES/packages/pacman.txt"
pacman -Qqm > "$DOTFILES/packages/aur.txt"

echo "==> Backing up Omarchy config..."
cp ~/.config/omarchy/current/theme.name "$DOTFILES/config/omarchy/current/theme.name" 2>/dev/null || true
rsync -a --delete ~/.config/omarchy/branding/ "$DOTFILES/config/omarchy/branding/"
rsync -a --delete ~/.config/omarchy/extensions/ "$DOTFILES/config/omarchy/extensions/"
rsync -a --delete ~/.config/omarchy/hooks/ "$DOTFILES/config/omarchy/hooks/"

echo "==> Backing up fish config..."
rsync -a --delete ~/.config/fish/conf.d/ "$DOTFILES/config/fish/conf.d/"
[[ -f ~/.config/fish/config.fish ]] && cp ~/.config/fish/config.fish "$DOTFILES/config/fish/config.fish" || true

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

echo "==> Checking nvim/tmux submodule state..."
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
