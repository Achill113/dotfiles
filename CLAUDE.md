# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A snapshot-based dotfiles repo for a personal Arch Linux + Omarchy machine. It is not a symlink farm (stow, chezmoi, etc.) except for two paths — see Architecture below. There is no build, lint, or test tooling; the only "commands" are the two top-level scripts.

## Commands

- `bash backup.sh` — snapshot current live system config *into* this repo (pacman/AUR package lists, Omarchy/fish/ghostty/git config), then commits locally with a timestamped message (`backup: YYYY-MM-DD HH:MM`). Does not push.
- `bash restore.sh` — apply this repo's config back *onto* a machine (install packages, copy configs into `~/.config`, symlink `nvim`/`tmux`, restore `.zshrc` and `tmux-sessionizer`, set the saved Omarchy theme). Requires Omarchy already installed; exits with an error otherwise.

Both scripts are idempotent and safe to rerun. `DOTFILES` in each script resolves to the script's own directory, so they work regardless of cwd.

## Architecture

Two distinct sync mechanisms are used for two different kinds of tracked config, and it matters which one applies when editing a given path:

1. **Copy-based** (`config/omarchy`, `config/fish`, `config/git`, `config/ghostty`, `home/.zshrc`, `home/.local/bin/tmux-sessionizer`): plain files in this repo. `backup.sh` copies/rsyncs *from* the live location *into* the repo; `restore.sh` copies the other direction. Editing the live file (e.g. `~/.zshrc`) does nothing to this repo until `backup.sh` runs.

2. **Submodule + symlink** (`config/nvim`, `config/tmux`): each is a git submodule pointing at its own independently-versioned repo (`Achill113/nvim`, `Achill113/tmux`). `~/.config/nvim` and `~/.config/tmux` on a live machine are **symlinks** into these submodule paths, not copies. Editing files under `~/.config/nvim` or `~/.config/tmux` edits the submodule's working tree directly — commit/push happens from *inside* that path against its own remote, independent of this repo's history. `backup.sh` only checks whether a submodule has uncommitted changes (and warns) — it does not commit within submodules. The pointer this repo records (which commit each submodule is pinned to) only advances when `git add`/`git commit` runs in the top-level dotfiles repo after the submodule itself is already pushed.

When asked to change nvim or tmux config, edit under `~/.config/nvim` / `~/.config/tmux` (or equivalently `config/nvim` / `config/tmux` here — same inode via symlink) and commit within that submodule's own repo, not as a change to the dotfiles repo itself.

`packages/pacman.txt` and `packages/aur.txt` are full package lists (`pacman -Qqe` / `pacman -Qqm` output), regenerated wholesale by `backup.sh` — don't hand-edit individual lines expecting them to persist.
