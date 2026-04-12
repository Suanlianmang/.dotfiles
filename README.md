# dotfiles

Personal macOS dev environment managed with GNU Stow. Running `install.sh` on a
fresh machine bootstraps everything: Homebrew packages, shell setup, symlinks,
and Claude Code.

---

## What is in here

| Path | What it does |
|---|---|
| `.zshrc` / `.zsh_profile` | Zsh config — oh-my-zsh, Powerlevel10k, fzf, autosuggestions, syntax highlighting |
| `.p10k.zsh` | Powerlevel10k prompt config |
| `.tmux.conf` | Tmux config with TPM plugin manager, prefix set to `C-Space` |
| `.gitconfig` | Git aliases, delta pager, per-directory identity switching (personal / Waltr) |
| `.gitconfig-personal` / `.gitconfig-waltr` | Identity files included conditionally by `.gitconfig` |
| `.gitignore_global` | Global gitignore (`.DS_Store`, etc.) |
| `.config/nvim/` | Neovim config (Lua, lazy.nvim) |
| `.config/ghostty/` | Ghostty terminal config and background image |
| `.config/ncspot/` | ncspot (terminal Spotify client) config |
| `.claude/` | Claude Code global agent definitions, coding principles, and `CLAUDE.md` routing rules |
| `refs/` | Language reference docs (debugging, tools) — not symlinked, read directly |
| `bin/` | Personal scripts on `$PATH` (see below) |
| `Brewfile` | All Homebrew formulae and casks |
| `install.sh` | Bootstrap script for a new machine |

### bin scripts

| Script | What it does |
|---|---|
| `aws_mfa <token>` | Gets temporary AWS session token via MFA, exports credentials |
| `deck` | Attaches to (or creates) persistent tmux monitoring session |
| `focus` | Lightweight TUI task manager backed by SQLite |
| `tmux-open [dir]` | Opens tmux session for project dir, fuzzy-picked with fzf |
| `tmux-list` | Lists tmux sessions, fuzzy-pick to attach |
| `tmux-help` | Prints tmux key-binding reference card |
| `vim-open [file]` | Opens file in Neovim, fuzzy-picked with fzf |
| `bin-help` | Prints all bin script reference |
| `term-help` | Prints terminal command reference (fzf, rg, fd, gh, jq...) |
| `wt-clone <url> [dir]` | Clone bare repo + create main worktree |
| `wt-new <branch>` | Create new worktree + open tmux session |
| `wt-open` | fzf pick worktree → open/attach tmux session |
| `wt-list` | List all worktrees with branch + SHA |
| `wt-rm` | fzf pick worktree → remove + prune |

---

## Prerequisites

- macOS (Apple Silicon assumed — Homebrew prefix `/opt/homebrew`)
- Xcode Command Line Tools: `xcode-select --install`
- Git (ships with CLT)
- Internet access for Homebrew, oh-my-zsh, and Claude installer

---

## Install

Clone the repo and run the install script:

```sh
git clone git@github.com:Suanlianmang/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

The script does, in order:

1. Installs Homebrew if missing, then runs `brew bundle`
2. Installs oh-my-zsh (unattended, no shell switch)
3. Clones Powerlevel10k into the oh-my-zsh custom themes directory
4. Clones TPM (tmux plugin manager)
5. Runs fzf shell integration
6. Backs up any real files that would conflict with Stow (`.p10k.zsh`, `.gitconfig-waltr`), then runs `stow . --target=$HOME --restow`
7. Installs tmux plugins via TPM
8. Installs Claude Code if missing
9. Installs the `caveman` Claude Code plugin if missing

After it finishes, open a new shell or run `source ~/.zshrc`.

---

## What gets symlinked

Stow symlinks everything in the repo root into `$HOME`, mirroring the directory
structure. The following files are excluded from symlinking via `.stow-local-ignore`:

- `README.md`
- `Brewfile`
- `install.sh`
- `.gitignore`
- `.git`

So `~/.zshrc` points to `~/.dotfiles/.zshrc`, `~/.config/nvim/` points to
`~/.dotfiles/.config/nvim/`, and so on.

`bin/` symlinks to `~/bin/`, which is on `$PATH` via `.zshrc`.

---

## Adding new dotfiles

1. Move the real config file into the repo, preserving its path relative to `$HOME`.
   Example: `mv ~/.config/foo/config ~/.dotfiles/.config/foo/config`
2. Re-run stow from the repo root:
   ```sh
   cd ~/.dotfiles && stow . --target=$HOME --restow
   ```
3. Commit.

To exclude a file from symlinking, add its name to `.stow-local-ignore` using
the same regex syntax already there.
