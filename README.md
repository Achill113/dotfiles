# dotfiles

Personal system configuration for an Arch Linux + [Omarchy](https://omarchy.app) machine. Snapshot-based (not symlink-managed, except where noted) — `backup.sh` pulls live config into this repo, `restore.sh` pushes it back out on a fresh install.

## Setup on a new machine

```
git clone --recurse-submodules git@github.com:Achill113/dotfiles.git ~/dotfiles
bash ~/dotfiles/restore.sh
```

Prerequisites: Arch Linux installed, then Omarchy (`curl -sL omarchy.app | bash`).

`restore.sh` installs pacman/AUR packages from `packages/`, copies configs into place, links `nvim`/`tmux`, and sets the saved Omarchy theme.

## Updating the backup

After making config changes on a machine, snapshot them back into the repo:

```
bash ~/dotfiles/backup.sh
git push
```

This exports installed package lists, rsyncs/copies the tracked configs, and warns if the `nvim`/`tmux` submodules have uncommitted changes (commit/push those in their own repos first).

## Layout

- `config/` — mirrors `~/.config/`: `omarchy` (branding/extensions/hooks/theme), `fish`, `ghostty`, `git`.
- `config/nvim`, `config/tmux` — **git submodules** pointing at [`Achill113/nvim`](https://github.com/Achill113/nvim) and [`Achill113/tmux`](https://github.com/Achill113/tmux), each an independently versioned repo. `~/.config/nvim` and `~/.config/tmux` are symlinks into these paths, so editing files there commits/pushes directly to the submodule's own repo — no extra copy step.
- `home/` — mirrors `$HOME` directly: `.zshrc`, `.local/bin/tmux-sessionizer`.
- `packages/pacman.txt`, `packages/aur.txt` — full package lists (`pacman -Qqe` / `pacman -Qqm`), reinstalled verbatim by `restore.sh`.

## Notes

- `tmux/plugins/` (installed via TPM) lives inside the `config/tmux` submodule but is gitignored there — regenerated on demand, not backed up.
- Bumping the pinned `nvim`/`tmux` submodule commit happens automatically the next time `backup.sh` runs after you've pushed changes in those repos.
