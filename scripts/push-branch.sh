#!/usr/bin/env bash
# Usage: push-branch.sh <checkout> <branch> <commit message> <path to stage>
# Commits only when the staged path changed, then pushes to <branch>. Each branch has one writer
# (the probe writes status-data, the site workflow writes gh-pages), and each workflow runs one at
# a time, so the rebase on a rejected push replays onto an unrelated commit and cannot conflict.
set -euo pipefail
cd "$1"
git add -A -- "$4"
if git diff --cached --quiet; then
  echo "No change"
  exit 0
fi
git -c user.name="github-actions[bot]" \
  -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit --quiet -m "$3"
for attempt in 1 2 3; do
  if git push --quiet origin "HEAD:$2"; then exit 0; fi
  git pull --quiet --rebase origin "$2"
done
echo "Could not push to $2 after 3 attempts" >&2
exit 1
