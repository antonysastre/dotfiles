# Dotfiles

## Installation

```
git clone git@github.com:antonysastre/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./setup
```

This will:
1. Install Homebrew and the `Brewfile` packages on macOS, or packages for Debian/Ubuntu and Arch Linux
2. Check the Git editor, pager, LFS, JSON parser, and 1Password signing prerequisites
3. Check for conflicts, then symlink `home/` into `~` via GNU Stow (excluding `Library/` on Linux)
4. Configure platform-specific desktop preferences

Re-running `./setup` updates packages and refreshes symlinks. If a real file already exists where stow wants to place a symlink, setup aborts and lists the conflicts — resolve by removing or backing up the conflicting file, then re-run.

## What's included

- **`.zshrc`** — brew, mise, starship prompt, completions, keybindings, alias/localrc loading
- **`.aliases`** — shortcuts for git, Rails, project navigation (`p project-name`)
- **`.gitconfig`** — SSH commit signing via 1Password, nvim editor, git-lfs, global gitignore
- **`.irbrc` / `.rails-console.rb`** — IRB history, completion, Rails console helpers
- **`.railsrc`** — optional default arguments for `rails new`
- **`.rspec`** — color output
- **`.inputrc`** — readline key bindings
- **`starship.toml`** — Nerd Font icons for the Starship prompt
- **`.claude/settings.json`** — Claude Code preferences (editor mode, plugins, permission allowlist)
- **`.claude/hooks/`** — tracked hooks used by the Claude settings
- **`.claude/keybindings.json`** — Claude Code keybindings
- **`.claude/skills/`** — custom Claude Code skills; the whole dir is symlinked so new skills land in the repo automatically
- **`.sheets/`** — cheat sheets managed by [`she`](https://github.com/antonysastre/sheets); the whole dir is symlinked so new sheets land in the repo automatically
- **`com.local.capslock-to-ctrl.plist`** — Caps Lock remap on login

## Adding a new dotfile

Drop it into `home/` with a dot prefix and re-run:

```
stow -t ~ home
```

Stow folds a directory into a single symlink when no real directory exists at the target — handy for `~/.sheets/` so `she new` writes into the repo. To keep stow from folding (e.g. `~/.claude/`, where settings and skills are tracked but sessions and credentials are local state), make sure the target dir exists first (`mkdir -p ~/.claude`); stow will then descend and symlink files individually.

## Machine-specific config

Put anything private or machine-specific in `~/.localrc` — it's sourced automatically and not tracked in this repo.

## Prerequisites and signing

macOS setup installs Neovim, delta, Git LFS, jq, and 1Password. Linux setup installs Neovim, Git LFS, and jq; Arch also installs delta. On Debian/Ubuntu, install delta (`git-delta`) separately if your distribution does not provide it. Install the 1Password desktop application on Linux before running setup. Setup stops before linking files if a required executable is missing.

Unlock 1Password and make the SSH key matching `user.signingkey` in `.gitconfig` available before committing. The signer is expected at `/Applications/1Password.app/Contents/MacOS/op-ssh-sign` on macOS or `/opt/1Password/op-ssh-sign` on Linux. For a different key or signer, add a Git include/override appropriate to that machine. `~/.ssh/allowed_signers` is also needed if you want to verify signed commits locally.

When adopting these dotfiles on an existing machine, back up conflicting files yourself and reconcile their contents before rerunning setup. This includes an existing `~/.claude/hooks/no-code-comments.sh`. Setup never overwrites files or previous backups.

## Project-specific settings

Keep project environment variables in each project's environment configuration. For example, run Grossistgruppen's dev server from any of its checkouts or worktrees with:

```sh
STORAGE_PATH="$HOME/Projects/grossistgruppen/storage" ./bin/dev
```

Use the same prefix for Rails console or other commands that need the shared store. This scopes the shared storage directory to that process and its children. Remove any inherited global `STORAGE_PATH` from an existing shell with `unset STORAGE_PATH`, or start a fresh terminal.

Claude's global settings contain only shared preferences. Put workspace-specific permission context in the relevant project's `.claude/settings.local.json`; do not copy assumptions about one workspace into global settings.

## Checks

Run `python3 -B -m unittest discover -s tests`. The behavioral checks require bash, zsh, and GNU Stow and use temporary directories; they do not run the installer.
