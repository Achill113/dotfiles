# dotfiles

Personal system configuration, used on both Arch Linux + [Omarchy](https://omarchy.app) and macOS. Snapshot-based (not symlink-managed, except where noted) — `backup.sh` pulls live config into this repo, `restore.sh` pushes it back out on a fresh install.

## Setup on a new machine

```
git clone --recurse-submodules git@github.com:Achill113/dotfiles.git ~/dotfiles
bash ~/dotfiles/restore.sh
```

Prerequisites:
- **Linux**: Arch Linux installed, then Omarchy (`curl -sL omarchy.app | bash`).
- **macOS**: Xcode Command Line Tools (`xcode-select --install`).

`restore.sh` detects the OS via `uname`. It installs Homebrew if missing, then Homebrew packages from `packages/Brewfile` on both platforms; on Linux it additionally installs pacman/AUR packages from `packages/`, restores Omarchy config, and sets the saved theme. On macOS it restores AeroSpace and borders config. On both platforms it copies Ghostty/git config into place, links `nvim`/`tmux`/`herdr` (plus the herdr helper scripts in `~/.local/bin`), and restores `.zshrc`/`tmux-sessionizer` and the sessionizer config.

## Updating the backup

After making config changes on a machine, snapshot them back into the repo:

```
bash ~/dotfiles/backup.sh
git push
```

This exports the Homebrew package list (both platforms) and, on Linux, the pacman/AUR lists and Omarchy config; copies the tracked configs; and warns if the `nvim`/`tmux`/`herdr` submodules have uncommitted changes (commit/push those in their own repos first).

## Layout

- `config/` — mirrors `~/.config/`: `ghostty`, `git` (both platforms), `omarchy` (Linux only — branding/extensions/hooks/theme), `borders` (macOS only — JankyBorders, launched by AeroSpace), `tmux-sessionizer` (shared by `tmux-sessionizer` and `herdr-sessionizer`; machine-specific search paths go in an untracked `~/.config/tmux-sessionizer/tmux-sessionizer.local.conf` as `TS_EXTRA_SEARCH_PATHS=(...)`).
- `config/nvim`, `config/tmux`, `config/herdr` — **git submodules** pointing at [`Achill113/nvim`](https://github.com/Achill113/nvim), [`Achill113/tmux`](https://github.com/Achill113/tmux) and `Achill113/herdr-config` (private, cloned over SSH), each an independently versioned repo. `~/.config/nvim`, `~/.config/tmux` and `~/.config/herdr` are symlinks into these paths, so editing files there commits/pushes directly to the submodule's own repo — no extra copy step.
- `home/` — mirrors `$HOME` directly: `.zshrc`, `.local/bin/tmux-sessionizer`, `.aerospace.toml` (macOS only).
- `packages/Brewfile` — Homebrew packages, cross-platform (`brew bundle dump`/`brew bundle`).
- `packages/Brewfile.macos` — hand-maintained macOS-only packages (AeroSpace, borders). `restore.sh` trusts their taps and installs them on macOS only; `backup.sh` strips them from `packages/Brewfile` after dumping so Linux never tries to install them.
- `packages/pacman.txt`, `packages/aur.txt` — Linux-only, full package lists (`pacman -Qqe` / `pacman -Qqm`), reinstalled verbatim by `restore.sh`.

`.zshrc` itself is OS-agnostic: it locates Homebrew by checking `/opt/homebrew` (Apple Silicon), `/usr/local` (Intel Mac), and `/home/linuxbrew/.linuxbrew` (Linux) in order, sources zsh-autosuggestions/zsh-syntax-highlighting from `$(brew --prefix)`, and skips Omarchy-specific setup entirely when `~/.local/share/omarchy` doesn't exist.

## Notes

- `tmux/plugins/` (installed via TPM) lives inside the `config/tmux` submodule but is gitignored there — regenerated on demand, not backed up.
- `~/.local/bin/herdr-navigate` and `~/.local/bin/herdr-sessionizer` are symlinks into `config/herdr/bin/`. The `herdr` binary itself is not tracked.
- Bumping the pinned `nvim`/`tmux`/`herdr` submodule commit happens automatically the next time `backup.sh` runs after you've pushed changes in those repos.
