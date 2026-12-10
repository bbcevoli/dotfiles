# dotfiles

Personal shell configuration for macOS and Linux servers, including restricted
workspaces with no internet access.

## Install

```bash
git clone https://github.com/bbcevoli/dotfiles ~/git/dotfiles
cd ~/git/dotfiles
git checkout offline   # only for restricted environments, see below
bash install.sh
```

Re-running `install.sh` is safe: it skips anything already installed. To update
later, run `dotup` (pull + reinstall + reload).

The repo is expected at `~/git/dotfiles`. If it lives elsewhere, set
`export DOTFILES=<path>` in `~/.dotfiles_options.local`.

### Branches

| Branch | Use it for | How plugins are installed |
|--------|-----------|---------------------------|
| `main` | Your own machines, internet access | Cloned from GitHub at install time |
| `offline` | Restricted environments (e.g. client workspaces with no GitHub access) | Copied from `vendor/` (see `vendor/MANIFEST.md`) |

Apart from `install.sh` and `vendor/`, both branches carry the same files: commit
changes to both.

## Highlights

- `Ctrl+R` / `Ctrl+T` / `Alt+C`: fuzzy history, file and folder search (fzf), with file previews when `bat` is installed
- `z <part-of-path>`: jump to a frequent folder (zoxide)
- `mkf`: pick and run a Makefile target with fzf (reads the Python template's `# comment` targets)
- `fbr`: pick a git branch with fzf; `gnew feat/x`: new branch from the latest `development`
- `gcd` / `grbd`: check out / rebase onto `development`
- `fkill`: pick a process with fzf and kill it
- `sv`: activate `.venv`, creating it with `uv sync` if missing; `mkcd`: make a folder and enter it
- `qq`, `qlogin`, `qrun 4 job.sh`: Slurm; `gpu`, `gpuw`, `gputop`: GPUs

All aliases and functions live in `aliases.sh` (`ale` to edit it).

## Contents

| File | Description |
|------|-------------|
| `zshrc` | Zsh config: Oh My Zsh, Powerlevel10k, plugins |
| `aliases.sh` | Aliases and shell functions (zsh and bash) |
| `shell_options.sh` | History (100k, shared, deduplicated), fzf defaults, env vars |
| `p10k.zsh` | Powerlevel10k prompt config |
| `tmux.conf` | `Ctrl+A` prefix, mouse, vim-style panes, `Prefix+H/J/K/L` resize, clipboard via OSC 52, Catppuccin status bar |
| `gitconfig` | Git identity plus workflow defaults: `pull.rebase`, `rebase.autoStash`, `push.autoSetupRemote`, `fetch.prune`, `rerere` |
| `inputrc` | Bash: aggressive tab completion, no "display all X?" prompts |
| `ssh_config_template` | SSH config following the company SSH guide: Bitwarden agent, one file per customer, ML port forwards |
| `install.sh` | Installs plugins and links the configs into `~` |

Machine-specific settings go in `~/.dotfiles_options.local` (not committed).

## What gets installed

**Shell (by `install.sh`):**
- [Oh My Zsh](https://ohmyz.sh/)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
- [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
- [fzf-tab](https://github.com/Aloxaf/fzf-tab): fuzzy tab completion for everything
- [you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use): reminds you when an alias exists
- [fzf](https://github.com/junegunn/fzf): fuzzy `Ctrl+R` history, `Ctrl+T` file search
- [zoxide](https://github.com/ajeetdsouza/zoxide): smarter `cd` (`main` only; on `offline` install it via your package manager if allowed)

**Optional CLI tools** (install via brew / apt; aliases only switch on when they're present):
- [`bat`](https://github.com/sharkdp/bat): `cat` with syntax highlighting, fzf previews
- [`eza`](https://github.com/eza-community/eza): `ls` with git status and trees (`ll`, `lt`)
- [`ripgrep`](https://github.com/BurntSushi/ripgrep) and [`fd`](https://github.com/sharkdp/fd): fast search; fzf uses them when available
- [`nvtop`](https://github.com/Syllo/nvtop): GPU monitor (`gputop`)
- [`mosh`](https://mosh.org/): SSH that survives network changes

## Server setup

1. Copy `ssh_config_template` to `~/.ssh/config` and put each customer's hosts in `~/.ssh/config.d/<customer>.conf`
2. Port forwards for TensorBoard (6006), MLflow (5000) and Jupyter (8888) are in the template example
3. Run long jobs inside tmux (`ts <name>`, reattach with `ta`); use `mosh` instead of `ssh` on unstable connections

## Coding agents

Aliases that change how core commands behave (`rm -i`, `cp -i`, `mv -i`,
`cd` → zoxide, `cat` → bat, `which`) are only set in interactive terminals, so
coding agents (Claude Code, Copilot CLI, ...) get plain commands.

## Restricted and throwaway workspaces

- Use the `offline` branch: nothing is downloaded during install.
- If `chsh` isn't allowed, `install.sh` makes interactive bash hand over to zsh (`NO_ZSH=1 bash` to opt out).
- To keep history across rebuilt workspaces, set `DOTFILES_HISTDIR` to a folder that survives, in `~/.dotfiles_options.local`.
- If the prompt shows boxes instead of icons (no Nerd Font, e.g. browser terminals), run `p10k configure` and pick the no-icons style.
