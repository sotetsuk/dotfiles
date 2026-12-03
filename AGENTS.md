# AGENTS.md

Guidance for coding agents (Claude Code, Codex, etc.) working in this repository.

## Repository Overview

Personal dotfiles for macOS and Ubuntu, with idempotent installation scripts.
**This repository is public.** Everything committed here is visible to anyone.

## Never Commit Internal Information

Do not commit anything specific to a machine, network, or organization:

- Host names, computer names, internal domains, private IPs, SSH hosts
- Tokens, API keys, passwords, private keys, credential helpers
- Work/organization-specific paths, repositories, or settings

Put such settings in untracked local files instead, e.g. `~/.gitconfig.local`
(included by `.gitconfig`) or `~/.zshrc` (which sources `.zshrc.common`).
When writing examples, use placeholders such as `example.com` or `my-host`.

`.githooks/pre-commit` enforces this (enabled by `./install.sh` and run in CI).
It rejects this machine's host name, private IPv4 addresses, private keys, and
common token formats, plus any regex listed in
`~/.config/dotfiles/forbidden-patterns` (one per line; kept outside the repo).
If it blocks a commit, remove the information; do not bypass it with
`--no-verify` unless the user confirms it is a false positive.

## Key Commands

```bash
./pre-install.sh  # Ubuntu only: installs system packages (requires sudo)
./install.sh      # Main installer: idempotent, no root required
./tests.sh        # Verify that all tools are installed correctly
```

## Architecture

- `pre-install.sh`: Ubuntu system packages (git, curl, zsh, build-essential)
- `install.sh`: installs oh-my-zsh, Homebrew and brew packages, symlinks
  dotfiles into `$HOME`, and sets up iTerm2 utilities, uv, and vim plugins
- Dotfiles live in the repository root (`.vimrc`, `.gitconfig`, `.tmux.conf`, ...)
- Custom scripts live in `.local/bin/` (helpers in `.local/libexec/`); new ones
  must be added to the `dotfiles` list in `install.sh` and checked in `tests.sh`
- Neovim configuration is a git submodule in `nvim/`

## Principles

- **Idempotent**: running `install.sh` repeatedly gives the same result
- **No root required**: only `pre-install.sh` uses sudo
- **Cross-platform**: everything must work on both macOS and Ubuntu
- **Small**: keep the repository minimal and maintained

## Development Workflow

1. Edit the source files in this repository
2. Run `./install.sh` to update symlinks
3. Run `./tests.sh` to verify installation
4. Test changes in a new shell session
