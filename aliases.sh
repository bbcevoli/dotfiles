# -------------------------------------------------------------------
# helpers
# -------------------------------------------------------------------

# True only in a terminal a human is typing into — not in scripts, pipes or
# coding agents (Claude Code sets CLAUDECODE). Aliases that change how core
# commands behave (prompts, cd jumps, output format) are only set when this holds.
_dot_human() { [[ $- == *i* ]] && [ -t 1 ] && [ -z "${CLAUDECODE:-}" ] && [ "${TERM:-}" != dumb ]; }

# shared shell options: history, fzf defaults, env vars
[ -f ~/.dotfiles_options.sh ] && source ~/.dotfiles_options.sh

# -------------------------------------------------------------------
# personal
# -------------------------------------------------------------------

# path
alias path='echo $PATH | tr ":" "\n"'

alias cdg="cd ~/git"
# repo location; override with DOTFILES=... in ~/.dotfiles_options.local
export DOTFILES="${DOTFILES:-$HOME/git/dotfiles}"
alias dot='cd "$DOTFILES"'
alias zrce='$EDITOR "$DOTFILES/zshrc"'
alias ale='$EDITOR "$DOTFILES/aliases.sh"'
alias dotup='cd "$DOTFILES" && git pull && bash install.sh && source ~/.zshrc'
alias jp="jupyter lab"
alias hn="hostname"
alias mosh='mosh --predict=adaptive'    # smoother typing on laggy connections

# -------------------------------------------------------------------
# general
# -------------------------------------------------------------------

alias cl="clear"
[ -n "$ZSH_VERSION" ] && alias reload='source ~/.zshrc' || alias reload='source ~/.bashrc'
alias serve='python3 -m http.server'
alias myip='curl -s ifconfig.me'
alias localip='ipconfig getifaddr en0 2>/dev/null || hostname -I | awk "{print \$1}"'
alias watch='watch -n1'
alias json='python3 -m json.tool'

# make a directory and move into it
mkcd() { mkdir -p "$1" && cd "$1"; }

# file and directories
alias rmd='rm -rf'
alias mkdir='mkdir -p'
if _dot_human; then
  alias rm='rm -i'
  alias cp='cp -i'
  alias mv='mv -i'
fi

# find/read files
alias h='head'
alias t='tail'
alias tf='tail -f'
# alias rl="readlink -f"
alias fdir='find . -type d -name'
alias ff='find . -type f -name'
_dot_human && alias which='type -a'
alias grep='grep --color=auto'
alias psg='ps aux | grep'

# modern replacements (only for humans: agents expect plain cat output)
_dot_human && command -v bat &>/dev/null && alias cat='bat --paging=never'

# storage
alias du='du -kh'
alias usage='du -sh * 2>/dev/null | sort -rh'
alias dus='du -sckx * | sort -nr'
alias sz='du -sh'
alias diskw='watch -n5 df -h'

# macOS (BSD tools) vs Linux (GNU tools)
if [[ "$OSTYPE" == darwin* ]]; then
  alias df='df -h'
  alias largest='find . -type f -exec stat -f "%z %N" {} + 2>/dev/null | sort -rn | head -20'
  alias ports='lsof -iTCP -sTCP:LISTEN -n -P'
  alias topcpu='ps aux -r | head'
  alias topmem='ps aux -m | head'
else
  alias df='df -kTh'
  alias largest='find . -type f -printf "%s %p\n" | sort -rn | head -20'
  alias ports='ss -tulnp'
  alias topcpu='ps aux --sort=-%cpu | head'
  alias topmem='ps aux --sort=-%mem | head'
fi

# archives
alias untar='tar -xvf'
alias targz='tar -czf'
alias untargz='tar -xzf'

# add to path
function add_to_path() {
    p=$1
    if [[ "$PATH" != *"$p"* ]]; then
      export PATH="$p:$PATH"
    fi
}

# pick a process with fzf and kill it (fkill 9 for SIGKILL)
fkill() {
  local pids
  pids=$(ps -ef | sed 1d | fzf -m --height 40% --reverse | awk '{print $2}')
  [ -n "$pids" ] && echo "$pids" | xargs kill -"${1:-15}"
}

#-------------------------------------------------------------
# cd
#-------------------------------------------------------------

if _dot_human && command -v zoxide &>/dev/null; then
  alias c='z'
  alias cd='z'
fi
alias ..='cd ..'
alias ...='cd ../../'
alias ....='cd ../../../'
alias .2='cd ../../'
alias .3='cd ../../../'
alias .4='cd ../../../../'
alias .5='cd ../../../../..'
if [ -n "$ZSH_VERSION" ]; then
  alias /='cd /'
  alias d='dirs -v'
  alias 1='cd -1'
  alias 2='cd -2'
  alias 3='cd -3'
  alias 4='cd -4'
  alias 5='cd -5'
  alias 6='cd -6'
  alias 7='cd -7'
  alias 8='cd -8'
  alias 9='cd -9'
fi


#-------------------------------------------------------------
# git
#-------------------------------------------------------------

# oh-my-zsh provides this; define a fallback for bash
type git_current_branch &>/dev/null 2>&1 || git_current_branch() { git symbolic-ref --short HEAD 2>/dev/null; }

alias g="git"
alias gcl="git clone"
alias gcls='git clone --depth=1'   # shallow clone
alias ga="git add"
alias gaa="git add ."
alias gau="git add -u"
alias gc="git commit -m"
alias gac="git add . && git commit -m"
alias gca="git commit -am"
alias gcam='git commit -am'
alias gcane='git commit --amend --no-edit'
alias gp="git push"
alias gpf="git push -f"
alias gpo='git push origin $(git_current_branch)'
alias gpp='git push --set-upstream origin $(git_current_branch)'

alias gg='git gui'
alias glog='git log --oneline --all --graph --decorate'

alias gf="git fetch"
alias gl="git pull"

alias grb="git rebase"
alias grbm="git rebase master"
alias grbmain="git rebase main"
alias grbd='git fetch origin && git rebase origin/development'
alias grbc="git rebase --continue"
alias grbs="git rebase --skip"
alias grba="git rebase --abort"

alias gd="git diff"
alias gdt="git difftool"
alias gdw='git diff --word-diff'
alias gs="git status"

alias gco="git checkout"
alias gcb="git checkout -b"
alias gcm="git checkout master"
alias gcmain="git checkout main"
alias gcd="git checkout development"

# start a feature branch from the latest development (team branching guidelines)
gnew() {
  [ -z "$1" ] && { echo "Usage: gnew <feat/branch-name>" >&2; return 1; }
  git checkout development && git fetch origin &&
    git reset --hard origin/development && git checkout -b "$1"
}

# pick a branch (local or remote, most recent first) with fzf and check it out
fbr() {
  local branch
  branch=$(git for-each-ref --sort=-committerdate refs/heads refs/remotes \
             --format='%(refname:short)' | sed 's#^origin/##' | grep -vx 'origin' |
           awk '!seen[$0]++' | fzf --height 40% --reverse) &&
    git checkout "$branch"
}

alias grhead="git reset HEAD^"
alias grhard='git fetch origin && git reset --hard origin/$(git_current_branch)'

alias gst="git stash"
alias gstp="git stash pop"
alias gsta="git stash apply"
alias gstd="git stash drop"
alias gstc="git stash clear"

alias ggsup='git branch --set-upstream-to=origin/$(git_current_branch)'
alias gpsup='git push --set-upstream origin $(git_current_branch)'
alias gundo='git reset --soft HEAD~1'
alias gwip='git add -A && git commit -m "WIP"'
alias gunwip='git reset HEAD~1'
alias gclean='git clean -fd'

#-------------------------------------------------------------
# tmux
#-------------------------------------------------------------

alias tmux='tmux -u'
alias tks='tmux kill-server'
alias ta="tmux attach"
alias taa="tmux attach -t"
alias tad="tmux attach -d -t"
alias td="tmux detach"
alias ts="tmux new-session -s"
alias tl="tmux list-sessions"
alias tdel="tmux kill-session -t"

#-------------------------------------------------------------
# ls (eza when available, GNU/BSD ls otherwise)
#-------------------------------------------------------------

if command -v eza &>/dev/null; then
  alias ls='eza --group-directories-first'
  alias l='eza --group-directories-first --classify'
  alias ll='eza -l --group-directories-first --git'
  alias la='eza -la --group-directories-first --git'
  alias lx='eza -l --sort=extension'     # sort by extension
  alias lk='eza -l --sort=size'          # sort by size, biggest last
  alias lc='eza -l --sort=changed'       # sort by change time, most recent last
  alias lu='eza -l --sort=accessed'      # sort by access time, most recent last
  alias lt='eza --tree --level=2'        # tree, two levels deep
  alias lm='eza -la | less'
  alias lr='eza -lR'
else
  alias l="ls -CF --color=auto"
  alias ll="ls -l --group-directories-first"
  alias la='ls -Al'         # show hidden files
  alias lx='ls -lXB'        # sort by extension
  alias lk='ls -lSr'        # sort by size, biggest last
  alias lc='ls -ltcr'       # sort by and show change time, most recent last
  alias lu='ls -ltur'       # sort by and show access time, most recent last
  alias lt='ls -ltr'        # sort by date, most recent last
  alias lm='ls -al |more'   # pipe through 'more'
  alias lr='ls -lR'         # recursive ls
fi
alias tree='tree -Csu'    # nice alternative to 'recursive ls'

#-------------------------------------------------------------
# chmod
#-------------------------------------------------------------

chw () {
  if [ "$#" -eq 1 ]; then
    chmod a+w $1
  else
    echo "Usage: chw <dir>" >&2
  fi
}
chx () {
  if [ "$#" -eq 1 ]; then
    chmod a+x $1
  else
    echo "Usage: chx <dir>" >&2
  fi
}

#-------------------------------------------------------------
# env
#-------------------------------------------------------------

# activate the project's .venv, creating it with uv first if it's missing
sv() {
  if [ ! -d .venv ]; then
    command -v uv &>/dev/null || { echo "no .venv here and uv not found" >&2; return 1; }
    uv sync || return 1
  fi
  source .venv/bin/activate
}
alias de="deactivate"
alias ma="micromamba activate"
alias md="micromamba deactivate"
alias py="python3"
alias tb='tensorboard --logdir'
alias nb='jupyter nbconvert --to script'

# uv
alias uvs="uv sync"
alias uvr="uv run"
alias uva="uv add"
alias uvad="uv add --dev"
alias uvrm="uv remove"

# make: pick a target from the Makefile (targets documented with "# comment",
# as in the Python template) with fzf and run it
mkf() {
  [ -f Makefile ] || { echo "no Makefile here" >&2; return 1; }
  local target
  target=$(grep -E '^[a-zA-Z_-]+:.*# ' Makefile | sed -E 's/^([a-zA-Z_-]+):[^#]*# */\1\t/' |
           fzf --height 40% --reverse --delimiter '\t' --with-nth 1,2 | cut -f1)
  [ -n "$target" ] && make "$target"
}

#-------------------------------------------------------------
# docker
#-------------------------------------------------------------
alias dk='docker'
alias dkps='docker ps'
alias dkpsa='docker ps -a'
alias dklog='docker logs -f'
alias dksh='docker exec -it'

# remove ALL containers / images — asks first
_dot_confirm() { printf '%s [y/N] ' "$1"; read -r _ans; [[ "$_ans" == [yY] ]]; }
dkrmall()  { _dot_confirm "Remove ALL containers?" && docker rm $(docker ps -aq); }
dkrmiall() { _dot_confirm "Remove ALL images?" && docker rmi $(docker images -q); }

#-------------------------------------------------------------
# GPU
#-------------------------------------------------------------
alias gpu="nvidia-smi"
alias gpuw="watch -n1 nvidia-smi"
alias gpumem="nvidia-smi --query-gpu=index,memory.used,memory.free --format=csv"
command -v nvtop &>/dev/null && alias gputop='nvtop'

# -------------------------------------------------------------------
# Slurm
# -------------------------------------------------------------------
alias q='squeue -o "%.18i %.9P %.8j %.8u %.2t %.10M %.6D %N %.10b"'
alias qw='watch squeue -o "%.18i %.9P %.8j %.8u %.2t %.10M %.6D %N %.10b"'
alias qq='squeue -u $(whoami) -o "%.18i %.9P %.8j %.8u %.2t %.10M %.6D %N %.10b"'
alias qtop='scontrol top'
alias qdel='scancel'
alias qnode='sinfo -Ne --Format=NodeHost,CPUsState,Gres,GresUsed'
alias qinfo='sinfo'
alias qhost='scontrol show nodes'
# Submit a quick GPU test job
alias qtest='sbatch --gres=gpu:1 --wrap="hostname; nvidia-smi"'
alias qlogin='srun --gres=gpu:1 --pty $SHELL'
# Cancel all your queued jobs
alias qclear='scancel -u $(whoami)'
# Functions to submit quick jobs with varying GPUs
# Usage: qrun 4 script.sh → submits 'script.sh' with 4 GPUs
qrun() {
  sbatch --gres=gpu:"$1" "$2"
}
