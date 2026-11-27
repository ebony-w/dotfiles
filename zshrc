# ~/.zshrc — portable: works on macOS and Linux/HPC.
# Anything that isn't installed is skipped instead of erroring.
# Machine-specific settings go in ~/.zshrc.local (not tracked).

has() { command -v "$1" >/dev/null 2>&1; }

# ---- PATH (deduplicated) ----
typeset -U path
path=($HOME/bin $HOME/.local/bin $HOME/.pixi/bin $path)
[[ -d /opt/homebrew/bin ]] && path=(/opt/homebrew/bin $path)
export PATH

# ---- HPC: make sure `module` works in zsh ----
if ! has module; then
  for f in /etc/profile.d/lmod.sh /usr/share/lmod/lmod/init/zsh /etc/profile.d/modules.sh; do
    [[ -f $f ]] && { source "$f"; break; }
  done
fi

# ---- Oh My Zsh ----
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git aliases)
# Custom plugins: only enabled if installed (order matters: fzf-tab first)
has fzf && [[ -d $ZSH/custom/plugins/fzf-tab ]] && plugins+=(fzf-tab)
for p in zsh-autosuggestions fast-syntax-highlighting zsh-autopair; do
  [[ -d $ZSH/custom/plugins/$p ]] && plugins+=($p)
done
[[ -f $ZSH/oh-my-zsh.sh ]] && source $ZSH/oh-my-zsh.sh

# ---- Completion ----
_comp_options+=(globdots)   # include hidden files in Tab completion (~/ssh<Tab> -> ~/.ssh)
zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:*' fzf-flags --color=fg:1,fg+:2 --bind=tab:accept
if has carapace; then
  export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense'
  source <(carapace _carapace)
fi

# ---- Tools ----
has fzf    && source <(fzf --zsh 2>/dev/null)   # Ctrl-R history, Ctrl-T files, Alt-C dirs
has fd     && export FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git'
has zoxide && eval "$(zoxide init zsh)"         # `z <partial-dir-name>` to jump

# ---- cd shortcuts: `cd binf` works from anywhere (missing folders are ignored) ----
cdpath=(. ~ ~/Documents ~/Documents/projects)

# ---- Aliases (only if the tool exists) ----
has bat     && alias cat='bat'
has eza     && alias ls='eza'
has csvlens && alias csv='csvlens'

# ---- Per-machine overrides ----
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
