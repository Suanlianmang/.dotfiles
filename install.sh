#!/bin/sh
# install.sh - bootstrap dotfiles on a new machine
set -e

DOTFILES="$HOME/.dotfiles"

# ── Homebrew ──────────────────────────────────────────────────────────────────
echo "==> Homebrew"
# brew can be installed yet missing from PATH, as it is right after its installer.
brew_shellenv() {
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$b" ]; then eval "$("$b" shellenv)"; return; fi
  done
}
command -v brew >/dev/null 2>&1 || brew_shellenv
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  brew_shellenv
fi
brew bundle --file="$DOTFILES/Brewfile"

# ── oh-my-zsh ─────────────────────────────────────────────────────────────────
echo "==> oh-my-zsh"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# ── powerlevel10k ─────────────────────────────────────────────────────────────
echo "==> powerlevel10k"
P10K_DIR="$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

# ── tpm ───────────────────────────────────────────────────────────────────────
echo "==> tpm"
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

# ── fzf shell integration ─────────────────────────────────────────────────────
echo "==> fzf"
"$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish

# ── stow ──────────────────────────────────────────────────────────────────────
echo "==> stow"
cd "$DOTFILES"

# Back up any real files that stow would conflict with
for f in .p10k.zsh .gitconfig-waltr .zshrc; do
  if [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
    bak="$f.bak.$(date +%Y%m%d-%H%M%S)" # timestamped, so an older backup is never overwritten
    echo "  backing up ~/$f -> ~/$bak"
    mv "$HOME/$f" "$HOME/$bak"
  fi
done

stow . --target="$HOME" --restow

# ── tmux plugins ──────────────────────────────────────────────────────────────
echo "==> tmux plugins"
"$HOME/.tmux/plugins/tpm/bin/install_plugins"

# ── claude code ───────────────────────────────────────────────────────────────
echo "==> claude"
# The claude installer puts the binary here, which a fresh shell lacks on PATH.
PATH="$PATH:$HOME/.local/bin"
if ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash
fi

# ── claude plugins ────────────────────────────────────────────────────────────
echo "==> claude plugins"
if ! claude plugin list 2>/dev/null | grep -q caveman; then
  claude plugin marketplace add JuliusBrussee/caveman
  claude plugin install caveman@caveman
fi

# Adding a marketplace that already exists succeeds, so no guard is needed.
claude plugin marketplace add anthropics/claude-plugins-official
for p in lua-lsp gopls-lsp pyright-lsp clangd-lsp mattpocock-skills; do
  if ! claude plugin list 2>/dev/null | grep -qF "$p@claude-plugins-official"; then
    claude plugin install "$p@claude-plugins-official"
  fi
done

echo ""
echo "Done. Open a new shell or run: source ~/.zshrc"
if [ ! -f "$HOME/.zsh_private" ]; then
  echo "Missing ~/.zsh_private (not in the repo): copy it over by hand."
fi
