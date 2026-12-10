# dotfiles

Personal shell configuration for macOS and Linux servers.

## Install

```bash
git clone https://github.com/bbcevoli/dotfiles ~/git/dotfiles
cd ~/git/dotfiles
bash install.sh
```

Re-running `install.sh` is safe — it skips anything already installed.

## Contents

| File | Description |
|------|-------------|
| `zshrc` | Zsh config — Oh My Zsh, Powerlevel10k, all plugins |
| `aliases.sh` | All aliases and shell functions |
| `p10k.zsh` | Powerlevel10k prompt config |
| `tmux.conf` | Mouse, vim keys, Catppuccin status bar, `Ctrl+A` prefix |
| `gitconfig` | Git user config |
| `inputrc` | Aggressive tab completion, no "display all X?" prompts |
| `shell_options.sh` | History, fzf defaults and env vars for zsh and bash |
| `ssh_config_template` | SSH template with port forwards for Jupyter/MLflow/TensorBoard |
| `install.sh` | Installs everything and symlinks configs |

## What gets installed

**Shell:**
- [Oh My Zsh](https://ohmyz.sh/)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
- [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
- [fzf-tab](https://github.com/Aloxaf/fzf-tab) — fuzzy tab completion for everything
- [you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use)
- [fzf](https://github.com/junegunn/fzf) — fuzzy Ctrl+R history, Ctrl+T file search
- [zoxide](https://github.com/ajeetdsouza/zoxide) — smarter `cd`

**CLI tools** (install separately via brew / apt):
- [`bat`](https://github.com/sharkdp/bat) — better `cat` with syntax highlighting
- [`eza`](https://github.com/eza-community/eza) — better `ls` with colors and git status
- [`ripgrep`](https://github.com/BurntSushi/ripgrep) — faster `grep`
- [`mosh`](https://mosh.org/) — persistent SSH that survives network changes

## Server setup

1. Copy `ssh_config_template` to `~/.ssh/config` and fill in your server details
2. Connect with `mosh <user>@<server>` instead of `ssh` for persistent sessions
3. Port forwards for TensorBoard (6006), MLflow (5000), Jupyter (8888) are pre-configured

## Highlights

- `Ctrl+R` / `Ctrl+T` / `Alt+C` — fuzzy history, file and folder search (fzf)
- `z <part-of-path>` — jump to a frequent folder (zoxide)
- `mkf` — pick and run a Makefile target (Python template targets) with fzf
- `fbr` — pick a git branch with fzf; `gnew feat/x` — new branch from latest `development`
- `fkill` — pick a process with fzf and kill it
- `sv` — activate `.venv`, creating it with `uv sync` if missing; `mkcd` — make a folder and enter it

## Coding agents

Aliases that change how core commands behave (`rm -i`, `cp -i`, `mv -i`,
`cd` → zoxide, `cat` → bat, `which`) are only set in interactive terminals, so
coding agents (Claude Code, Copilot CLI, ...) get plain commands.

## Throwaway workspaces

- If `chsh` isn't allowed, `install.sh` makes interactive bash hand over to zsh (`NO_ZSH=1 bash` to opt out).
- To keep history across rebuilt workspaces, set `DOTFILES_HISTDIR` to a folder that survives, in `~/.dotfiles_options.local`.
