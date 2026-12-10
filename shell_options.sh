# Shell options shared by zsh and bash. Linked to ~/.dotfiles_options.sh by
# install.sh and sourced from aliases.sh.

# ── History: big, deduplicated, shared between open terminals ─────────────────
export HISTSIZE=100000
export SAVEHIST=100000
if [ -n "$ZSH_VERSION" ]; then
  setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE \
         HIST_REDUCE_BLANKS HIST_VERIFY
  # autosuggestions: fall back to completion when history has no match
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
else
  export HISTFILESIZE=100000
  export HISTCONTROL=ignoreboth:erasedups
  shopt -s histappend
  PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi

# Throwaway workspaces lose ~/.zsh_history when they're rebuilt. If the
# workspace has a folder that survives, point DOTFILES_HISTDIR at it
# (e.g. in ~/.zshrc.local) and history is kept there instead.
if [ -n "${DOTFILES_HISTDIR:-}" ] && [ -d "$DOTFILES_HISTDIR" ]; then
  if [ -n "$ZSH_VERSION" ]; then
    HISTFILE="$DOTFILES_HISTDIR/zsh_history"; fc -R "$HISTFILE" 2>/dev/null
  else
    HISTFILE="$DOTFILES_HISTDIR/bash_history"; history -r "$HISTFILE" 2>/dev/null
  fi
fi

# ── fzf: faster file listing with fd/rg when present, bat previews ───────────
if command -v fd &>/dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
  export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
elif command -v rg &>/dev/null; then
  export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
fi
[ -n "${FZF_DEFAULT_COMMAND:-}" ] && export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
command -v bat &>/dev/null &&
  export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"

# ── Environment ───────────────────────────────────────────────────────────────
# skills CLI telemetry off (see Confluence: AI Agent Skills)
export DISABLE_TELEMETRY=1

# machine-specific settings that shouldn't be committed (*.local is gitignored)
[ -f ~/.dotfiles_options.local ] && source ~/.dotfiles_options.local
