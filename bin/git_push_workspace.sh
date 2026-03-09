#!/bin/zsh
set -euo pipefail

ROOT="/Users/suojianbin/.openclaw/workspace"

cd "$ROOT"

if [[ $# -gt 0 ]]; then
  message="$*"
else
  message="Update workspace $(date '+%Y-%m-%d %H:%M:%S')"
fi

git add -A

if [[ -z "$(git status --short)" ]]; then
  echo "No changes to commit."
  exit 0
fi

git commit -m "$message"
git push

echo "Pushed: $message"
