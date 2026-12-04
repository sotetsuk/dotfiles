#!/usr/bin/env zsh

source ~/.zshrc

set -e

# Installed w/ package manager
which git
which vim
which curl
which wget
which tree
which tmux
which python3
which pip3
which bat
which xz
which gh
which xsel
which pygmentize
which jq
which herdr

if [[ $(uname -s) == Darwin ]]; then
  which codex
  codex --version
fi

# Installed w/o package manager
which uv
which fzf
which imgcat
which it2dl
which it2ul

# Original commands
which tmx
which cw
which cx
which screen-sharing
screen-sharing --help >/dev/null

# cw internal helpers (installed into ~/.local/libexec)
test -x ~/.local/libexec/claude-worktree-history.sh
test -x ~/.local/libexec/claude-worktree-include.sh

# Functional test: claude-worktree-include.sh copies .worktreeinclude paths
# (e.g. gitignored skills) into a freshly created worktree.
cw_repo="$(mktemp -d)"
(
  cd "$cw_repo"
  git init -q
  git config user.email test@example.com
  git config user.name test
  mkdir -p .claude/skills/foo
  echo marker > .claude/skills/foo/SKILL.md
  printf '.claude/skills/\n' > .gitignore
  printf '.claude/skills/\n' > .worktreeinclude
  git add .gitignore .worktreeinclude
  git commit -qm init
  git worktree add -q wt -b wt-include-test
  ~/.local/libexec/claude-worktree-include.sh "$cw_repo" "$cw_repo/wt"
  test -f "$cw_repo/wt/.claude/skills/foo/SKILL.md"
  git worktree remove --force wt
)
rm -rf "$cw_repo"
echo "ok [cw worktreeinclude]"

# Functional test: cw runs claude with Remote Control enabled inside a temporary
# worktree and removes the worktree afterwards. A stub stands in for claude, and
# a missing history file keeps the history helper away from ~/.claude.
cw_tmp="$(mktemp -d)"
(
  mkdir "$cw_tmp/bin" "$cw_tmp/repo"
  printf '#!/bin/sh\necho "$PWD $*" >> "%s/claude.log"\n' "$cw_tmp" > "$cw_tmp/bin/claude"
  chmod +x "$cw_tmp/bin/claude"
  cd "$cw_tmp/repo"
  git init -q
  git config user.email test@example.com
  git config user.name test
  git commit -q --allow-empty -m init
  export CLAUDE_HISTORY_FILE="$cw_tmp/no-history.jsonl"
  PATH="$cw_tmp/bin:$PATH" cw cw-test
  grep -q '/repo/.claude/worktrees/cw-test --remote-control cw-test$' "$cw_tmp/claude.log"
  PATH="$cw_tmp/bin:$PATH" cw
  grep -q '/repo/.claude/worktrees/wt-[0-9]* --remote-control$' "$cw_tmp/claude.log"
  test -z "$(ls .claude/worktrees)"
  test -z "$(git branch --list 'worktree-*')"
)
rm -rf "$cw_tmp"
echo "ok [cw worktree]"

# Functional test: cx runs codex in yolo mode inside a temporary worktree and
# removes the worktree afterwards. A stub stands in for codex (absent on Ubuntu).
cx_tmp="$(mktemp -d)"
(
  mkdir "$cx_tmp/bin" "$cx_tmp/repo"
  printf '#!/bin/sh\necho "$PWD $*" > "%s/codex.log"\n' "$cx_tmp" > "$cx_tmp/bin/codex"
  chmod +x "$cx_tmp/bin/codex"
  cd "$cx_tmp/repo"
  git init -q
  git config user.email test@example.com
  git config user.name test
  git commit -q --allow-empty -m init
  PATH="$cx_tmp/bin:$PATH" cx cx-test
  grep -q '/repo/.codex/worktrees/cx-test --no-daemon --dangerously-bypass-approvals-and-sandbox$' "$cx_tmp/codex.log"
  test ! -e .codex
  test -z "$(git branch --list worktree-cx-test)"
)
rm -rf "$cx_tmp"
echo "ok [cx worktree]"

# Leak-check pre-commit hook is enabled for this repo
test "$(git config core.hooksPath)" = .githooks
echo "ok [pre-commit hook]"

echo "-------------------------------"
echo "All tests passed!"
echo "-------------------------------"
