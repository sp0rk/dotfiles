# Dotfiles

Managed with [chezmoi](https://chezmoi.io).

## Setup

```sh
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- init --apply --ssh sp0rk
```

The setup script installs shell and desktop tools and links the repository's Git hooks. Chezmoi also provisions Fresh and configures it for Git, Zsh, Kitty, and `chezmoi edit`.

Linux uses Fresh's official user-local installer. On macOS, the setup uses the Homebrew formula. Kitty F2 opens Fresh in the current directory and F9 opens a separate Kitty window.

On macOS, Finder opens the managed text and config formats in Fresh in a new Kitty
window. Edit the `extensions` list in `run_onchange_after_configure_fresh_finder.sh`
to share additional defaults across Macs. To add a type on one Mac, select a file
in Finder and use **Get Info → Open with → kitty → Change All**. The script only
reapplies defaults for types on its list when the script changes. Removing a type
from the list leaves its existing Finder default in place.

## cdx container

Run `cdx dotfiles` on the host to apply the CLI profile from this checkout to the
container's home. The profile uses the shared Zsh and terminal tool configs, with
tools and plugins supplied by the cdx image. Desktop setup, device helpers, and
local secrets stay on the host.

## Codex preferences

Edit `.chezmoitemplates/codex/settings.toml` to change the shared Codex model,
reasoning effort, service tier, or terminal UI preferences. On the host, chezmoi
merges these keys into `~/.codex/config.toml`. On Linux Mint, it also manages the
global `~/.codex/AGENTS.md`. Host-only config such as project trust, MCP servers,
plugin paths, and approval settings stays in the existing local config.

In cdx, chezmoi merges the same keys into the container's own
`~/.codex/config.toml`. Codex sign-in, sessions, and rules remain local to
each environment.

## Managed tools

- Shell
  - **zsh** — Default shell, set automatically on first run.
  - **oh-my-zsh** — Zsh plugin/theme framework.
  - **p10k** — Powerlevel10k prompt theme for zsh.
- CLI
  - **bat** — Better `cat` (replaces `cat`).
  - **bottom** — Better `top`.
  - **yazi** — Terminal file manager.
  - **zoxide** — Better `cd` (replaces `cd`).
  - **eza** — Better `ls` (replaces `ls`).
  - **thefuck** — Corrects previous console commands.
  - **tree** — Directory listing in tree format.
  - **tldr** — Better `man`.
- Apps
  - **kitty** — Terminal emulator.
  - **Fresh** — Terminal text editor.

## Zsh Plugins

- `git`
- `macos`
- `sublime`
- `fzf-tab`
- `zsh-autosuggestions`
- `web-search`
- `copyfile`
- `copybuffer`
- `dirhistory`
- `1password`
- `aliases`
- `colored-man-pages`
- `command-not-found`
- `common-aliases`
- `colorize`
- `thefuck`
- `command-time`
- `zsh-syntax-highlighting`

## Dependencies

Also installed by the setup script when missing:

- `ffmpeg`
- `jq`
- `7zip` / `sevenzip`
- `poppler-utils` / `poppler`
- `fd-find` / `fd`
- `ripgrep`
- `fzf`
- `zoxide`
- `imagemagick`
- `resvg`

## Device-specific configuration

Following files are created empty by chezmoi and never overwritten. Edit them directly on each device:

| File | Purpose |
|------|---------|
| `~/.config/zsh/pre.local.zsh` | Sourced at the start of `.zshrc` |
| `~/.config/zsh/secrets.local` | Sourced near the start of `.zshrc` with auto-export enabled for local secrets |
| `~/.config/zsh/post.local.zsh` | Sourced at the end of `.zshrc` |
| `~/.config/zsh/aliases.local.zsh` | Sourced at the end of `.zsh_aliases` |
| `~/.config/kitty/local.conf` | Included at the end of `kitty.conf` |

Put shell-style assignments in `~/.config/zsh/secrets.local`, for example `FOO_API_KEY=bar`.
They are exported automatically so commands launched from zsh can read them from the environment.

## Optional Linux desktop state

On Linux, `chezmoi init` asks whether to sync Linux Mint desktop configuration. The
default is **No**. The prompt is skipped on macOS, and the restore script renders
to an empty no-op there.

When enabled, `chezmoi apply` restores captured Cinnamon and Plank dconf settings,
Ulauncher configuration and themes, Plank launchers, Cinnamon spice settings, and
missing Cinnamon desklets. A Linux-only pre-commit hook captures and stages the
current desktop state automatically. To capture without committing, run:

```sh
bash "$(chezmoi source-path)/.chezmoitemplates/desktop-state/capture.sh"
chezmoi diff
```

Review captured files for private data before committing. The capture excludes
Ulauncher extension databases, caches, monitor layouts, and application runtime
state. Cinnamon, Plank, or Ulauncher may need restarting after restoration.

## Git hooks

A Linux-only `pre-commit` hook captures and stages opted-in desktop state. A
`pre-push` hook checks for unapplied files before pushing and skips script
entries in the diff. It prompts to apply, skip the check, or abort. Both hooks are symlinked from
`hooks/` by `run_onchange_setup.sh`.

## Preview

| ![](assets/screenshots/1.png) | ![](assets/screenshots/2.png) |
| --- | --- |
