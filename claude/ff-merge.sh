#!/bin/bash
# ff-merge.sh <branch>: rebase a worktree branch onto origin/main, test on the box, fast-forward main, push, clean up.
set -euo pipefail
branch=$1
main_checkout=/Users/carlosegat/REPOS/emoji-godot
lock=/tmp/ff-merge.lock
until mkdir "$lock" 2>/dev/null; do sleep 5; done
trap 'rmdir "$lock"' EXIT

wt=$(git -C "$main_checkout" worktree list --porcelain | awk -v b="refs/heads/$branch" '/^worktree /{p=substr($0,10)} $0=="branch " b{print p}')
[ -n "$wt" ] || { echo "no worktree for $branch"; exit 2; }
[ -z "$(git -C "$wt" status --short)" ] || { echo "$wt dirty"; exit 2; }

git -C "$wt" fetch origin
git -C "$wt" merge --ff-only "origin/$branch" || { echo "LOCAL $branch BEHIND OR DIVERGED FROM origin/$branch: reconcile first"; exit 6; }
if ! git -C "$wt" rebase origin/main; then
  git -C "$wt" rebase --abort
  echo "REBASE CONFLICT $branch"; exit 3
fi
git -C "$wt" push --force-with-lease origin "$branch"
~/.config/claude/box-test.sh "$branch" unit || { echo "TESTS FAILED $branch (exit $?)"; exit 4; }

git -C "$main_checkout" fetch origin
git -C "$main_checkout" merge --ff-only origin/main
git -C "$main_checkout" merge --ff-only "$branch" || { echo "main moved, not ff: rerun"; exit 5; }
git -C "$main_checkout" push origin main
git -C "$main_checkout" worktree remove "$wt"
git -C "$main_checkout" branch -d "$branch"
git -C "$main_checkout" push origin --delete "$branch"
echo "MERGED $branch into main at $(git -C "$main_checkout" rev-parse --short HEAD)"
