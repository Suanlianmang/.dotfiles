#!/bin/sh
# install.sh - bootstrap dotfiles on a new machine
set -e

DOTFILES="$HOME/.dotfiles"

# ── Homebrew ──────────────────────────────────────────────────────────────────
echo "==> Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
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
for f in .p10k.zsh .gitconfig-waltr; do
  if [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
    echo "  backing up ~/$f -> ~/$f.bak"
    mv "$HOME/$f" "$HOME/$f.bak"
  fi
done

stow . --target="$HOME" --restow

# ── tmux plugins ──────────────────────────────────────────────────────────────
echo "==> tmux plugins"
"$HOME/.tmux/plugins/tpm/bin/install_plugins"

# ── claude code ───────────────────────────────────────────────────────────────
echo "==> claude"
if ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash
fi

# ── claude plugins ────────────────────────────────────────────────────────────
echo "==> claude plugins"
if ! claude plugin list 2>/dev/null | grep -q caveman; then
  claude plugin marketplace add JuliusBrussee/caveman
  claude plugin install caveman@caveman
fi

echo ""
echo "Done. Open a new shell or run: source ~/.zshrc"
