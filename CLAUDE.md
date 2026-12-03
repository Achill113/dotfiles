# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A snapshot-based dotfiles repo used on both a personal Arch Linux + Omarchy machine and macOS. It is not a symlink farm (stow, chezmoi, etc.) except for two paths — see Architecture below. There is no build, lint, or test tooling; the only "commands" are the two top-level scripts.

## Commands

- `bash backup.sh` — snapshot current live system config *into* this repo (Homebrew package list on both platforms; pacman/AUR lists and Omarchy config on Linux only; ghostty/git config on both; AeroSpace and borders config on macOS only), then commits locally with a timestamped message (`backup: YYYY-MM-DD HH:MM`). Does not push.
- `bash restore.sh` — apply this repo's config back *onto* a machine (install Homebrew + `packages/Brewfile` on both platforms; pacman/AUR packages and Omarchy theme on Linux only; AeroSpace and borders config on macOS only; copy configs into `~/.config`, symlink `nvim`/`tmux`/`herdr` and the herdr helper scripts, restore `.zshrc`, `tmux-sessionizer` and its config on both).

Both scripts branch on `uname` (`Linux` vs anything else, i.e. macOS/`Darwin`) rather than checking for a specific tool — grep for `OS == "Linux"` in each to see exactly what's gated. Both scripts are idempotent and safe to rerun. `DOTFILES` in each script resolves to the script's own directory, so they work regardless of cwd.

`.zshrc` uses the same OS-branching philosophy inline rather than at the script level: Omarchy setup is skipped when `~/.local/share/omarchy` doesn't exist, and Homebrew is located by probing `/opt/homebrew` (Apple Silicon), `/usr/local` (Intel Mac), and `/home/linuxbrew/.linuxbrew` (Linux) in order rather than hardcoding one path. zsh-autosuggestions and zsh-syntax-highlighting are installed via Homebrew (not pacman) specifically so the same `.zshrc` sourcing logic (`$(brew --prefix)/share/...`) works unmodified on both platforms — if you're tempted to add a Linux-specific package manager path for a zsh plugin, prefer a Homebrew formula instead to keep this property.

## Architecture

Two distinct sync mechanisms are used for two different kinds of tracked config, and it matters which one applies when editing a given path:

1. **Copy-based** (`config/omarchy` [Linux only], `config/git`, `config/ghostty`, `config/borders` [macOS only], `home/.zshrc`, `home/.aerospace.toml` [macOS only], `home/.local/bin/tmux-sessionizer`, `config/tmux-sessionizer` [read by both tmux-sessionizer and herdr-sessionizer; it sources an untracked `tmux-sessionizer.local.conf` for machine-specific/work search paths, which must never be copied into this public repo]): plain files in this repo. `backup.sh` copies/rsyncs *from* the live location *into* the repo; `restore.sh` copies the other direction. Editing the live file (e.g. `~/.zshrc`) does nothing to this repo until `backup.sh` runs.

2. **Submodule + symlink** (`config/nvim`, `config/tmux`, `config/herdr`): each is a git submodule pointing at its own independently-versioned repo (`Achill113/nvim`, `Achill113/tmux`, `Achill113/herdr-config` — private, SSH URL). `~/.config/nvim`, `~/.config/tmux` and `~/.config/herdr` on a live machine are **symlinks**, as are `~/.local/bin/herdr-navigate` and `~/.local/bin/herdr-sessionizer` (into `config/herdr/bin/`) into these submodule paths, not copies. Editing files under `~/.config/nvim` or `~/.config/tmux` edits the submodule's working tree directly — commit/push happens from *inside* that path against its own remote, independent of this repo's history. `backup.sh` only checks whether a submodule has uncommitted changes (and warns) — it does not commit within submodules. The pointer this repo records (which commit each submodule is pinned to) only advances when `git add`/`git commit` runs in the top-level dotfiles repo after the submodule itself is already pushed.

When asked to change nvim, tmux or herdr config, edit under `~/.config/nvim` / `~/.config/tmux` / `~/.config/herdr` (or equivalently `config/nvim` / `config/tmux` / `config/herdr` here — same inode via symlink) and commit within that submodule's own repo, not as a change to the dotfiles repo itself.

`packages/Brewfile`, `packages/pacman.txt`, and `packages/aur.txt` are all regenerated wholesale by `backup.sh` (`brew bundle dump`, `pacman -Qqe`, `pacman -Qqm`) — don't hand-edit individual lines expecting them to persist. The exception is `packages/Brewfile.macos`, which is hand-maintained: add macOS-only packages there, not to `Brewfile`. `backup.sh` filters every `tap`/`brew`/`cask` listed in it (plus the description comment above each) out of the dumped `Brewfile`, and `restore.sh` runs `brew trust --tap` on its taps before installing it on macOS — current Homebrew refuses to load third-party taps until they are trusted.
