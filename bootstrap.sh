#!/usr/bin/env bash
# bootstrap.sh — set up zsh + Oh My Zsh + plugins + CLI tools.
# macOS: uses Homebrew.  Linux/HPC: uses pixi (no root needed).
# Safe to re-run: skips anything already installed.
set -uo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname -s)"
ZSH_DIR="$HOME/.oh-my-zsh"
CUSTOM="$ZSH_DIR/custom/plugins"

ok()   { printf '\033[32m✔\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*"; }
step() { printf '\n\033[1m== %s ==\033[0m\n' "$*"; }
has()  { command -v "$1" >/dev/null 2>&1; }

# ---- CLI tools: "brew-name:conda-forge-name:command" ----
# Add/remove lines here as your setup evolves.
TOOLS=(
  "bat:bat:bat"              # cat with syntax highlighting
  "eza:eza:eza"              # better ls
  "fzf:fzf:fzf"              # fuzzy finder
  "zoxide:zoxide:zoxide"     # smart cd (z)
  "carapace:carapace:carapace"  # completions for many CLIs
  "csvlens:csvlens:csvlens"  # CSV viewer
  "ripgrep:ripgrep:rg"       # fast grep
  "fd:fd-find:fd"            # fast find
  "jq:jq:jq"                 # JSON processor
  "tealdeer:tealdeer:tldr"   # short command examples
  "ncdu:ncdu:ncdu"           # disk usage explorer (handy for quotas)
  "tmux:tmux:tmux"           # sessions that survive disconnects
)

# ---- 1. Package manager ----
step "Package manager"
if [[ $OS == Darwin ]]; then
  has brew || { warn "Homebrew not found — install it from https://brew.sh then re-run"; exit 1; }
  ok "Homebrew"
else
  if ! has pixi && [[ ! -x $HOME/.pixi/bin/pixi ]]; then
    curl -fsSL https://pixi.sh/install.sh | PIXI_NO_PATH_UPDATE=1 bash || { warn "pixi install failed"; exit 1; }
  fi
  export PATH="$HOME/.pixi/bin:$PATH"
  ok "pixi ($(pixi --version))"
fi

# ---- 2. CLI tools ----
step "CLI tools"
for entry in "${TOOLS[@]}"; do
  IFS=: read -r brew_name conda_name cmd <<<"$entry"
  if has "$cmd"; then ok "$cmd (already installed)"; continue; fi
  if [[ $OS == Darwin ]]; then
    brew install "$brew_name" >/dev/null 2>&1
  else
    pixi global install "$conda_name" >/dev/null 2>&1
  fi
  if has "$cmd" || [[ -x $HOME/.pixi/bin/$cmd ]]; then ok "$cmd"; else warn "$cmd — couldn't install, skipping"; fi
done

# ---- 3. Oh My Zsh ----
step "Oh My Zsh"
if [[ -d $ZSH_DIR ]]; then
  ok "already installed"
else
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended \
    && ok "installed" || warn "Oh My Zsh install failed"
fi

# ---- 4. Zsh plugins ----
step "Zsh plugins"
PLUGINS=(
  "fzf-tab https://github.com/Aloxaf/fzf-tab"
  "zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions"
  "fast-syntax-highlighting https://github.com/zdharma-continuum/fast-syntax-highlighting"
  "zsh-autopair https://github.com/hlissner/zsh-autopair"
)
mkdir -p "$CUSTOM"
for entry in "${PLUGINS[@]}"; do
  read -r name url <<<"$entry"
  if [[ -d $CUSTOM/$name ]]; then
    git -C "$CUSTOM/$name" pull -q --ff-only && ok "$name (updated)" || warn "$name (couldn't update)"
  else
    git clone -q --depth 1 "$url" "$CUSTOM/$name" && ok "$name" || warn "$name — clone failed"
  fi
done

# ---- 5. Link ~/.zshrc ----
step "~/.zshrc"
if [[ -L $HOME/.zshrc && $(readlink "$HOME/.zshrc") == "$DOTFILES/zshrc" ]]; then
  ok "already linked"
else
  if [[ -e $HOME/.zshrc ]]; then
    backup="$HOME/.zshrc.backup.$(date +%Y%m%d%H%M%S)"
    mv "$HOME/.zshrc" "$backup" && ok "old ~/.zshrc saved to $backup"
  fi
  ln -s "$DOTFILES/zshrc" "$HOME/.zshrc" && ok "~/.zshrc -> $DOTFILES/zshrc"
fi

# ---- 6. Linux: switch interactive logins to zsh (batch jobs stay bash) ----
if [[ $OS != Darwin ]] && [[ -x /usr/bin/zsh || -n $(command -v zsh) ]]; then
  step "Login shell"
  MARK="# >>> dotfiles: switch to zsh >>>"
  if grep -qF "$MARK" "$HOME/.bash_profile" 2>/dev/null; then
    ok "already set"
  else
    # bash skips ~/.profile once ~/.bash_profile exists, so keep loading it
    if [[ ! -e $HOME/.bash_profile && -f $HOME/.profile ]]; then
      echo '[ -f ~/.profile ] && . ~/.profile' >>"$HOME/.bash_profile"
    fi
    cat >>"$HOME/.bash_profile" <<EOF
$MARK
if [[ \$- == *i* ]] && [ -z "\$ZSH_VERSION" ] && command -v zsh >/dev/null; then
    exec zsh -l
fi
# <<< dotfiles <<<
EOF
    ok "interactive logins will start zsh (undo: remove that block from ~/.bash_profile)"
  fi
fi

step "Done"
echo "Start a new shell (or run: exec zsh) to load everything."
