#!/usr/bin/env bash
# box-test.sh <emoji-godot ref> [make target and vars...]
# box-test.sh <emoji-godot ref> --run '<shell command>'
# Runs an emoji-godot make target (default: test), or a shell command, on the box
# from detached worktrees of origin/<ref> and of emoji-gs origin/${GS_REF:-main},
# streams the output, exits with its code, and removes both worktrees. A --run
# command starts in the emoji-godot worktree, imported, with $GS_WT the emoji-gs one.
# Box unreachable: exits 75 and runs nothing; tests never fall back to the Mac.
#   box-test.sh fix/my-branch
#   box-test.sh fix/my-branch unit UNIT=rocket
#   GS_REF=feat/gs-branch box-test.sh main test
#   box-test.sh fix/my-branch --run 'HOME=$(mktemp -d) godot --headless --path . res://test/e2e/x/x.tscn'
#   GS_REF=fix/gs-branch box-test.sh main --run 'cd "$GS_WT" && make test SLOT=60'
set -euo pipefail
BOX=${BOX:-car-ms-7885}
[ $# -ge 1 ] || { sed -n 2,14p "$0" >&2; exit 2; }
ref=$1; shift
[ $# -ge 1 ] || set -- test
# two runs starting seconds apart can get one ssh refused: retry before calling the box down
reach() { for i in 1 2 3; do ssh -o ConnectTimeout=10 -o BatchMode=yes "$BOX" true 2>/dev/null && return; sleep $((i * 10)); done; return 1; }
if ! reach; then
	echo "box-test: $BOX unreachable; no tests on the Mac (owner rule, 2026-11-23)" >&2
	exit 75
fi
ssh -o ConnectionAttempts=3 "$BOX" "bash -s -- $(printf '%q ' "$ref" "${GS_REF:-main}" "$@")" <<'REMOTE'
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
ref=$1 gs_ref=$2; shift 2
resolve() { git -C "$1" rev-parse --verify -q "origin/$2^{commit}" || git -C "$1" rev-parse --verify "$2^{commit}"; }
g=~/REPOS/emoji-godot s=~/REPOS/emoji-gs
git -C "$g" fetch -q origin && git -C "$s" fetch -q origin
tag=$(printf '%s' "$ref" | tr '/' '-')-$$
wt=~/REPOS/emoji-godot-wt/box-test-$tag gwt=~/REPOS/emoji-gs-wt/box-test-$tag
cleanup() { git -C "$g" worktree remove --force "$wt" 2>/dev/null; git -C "$s" worktree remove --force "$gwt" 2>/dev/null; true; }
trap cleanup EXIT
git -C "$g" worktree add -q --detach "$wt" "$(resolve "$g" "$ref")"
git -C "$s" worktree add -q --detach "$gwt" "$(resolve "$s" "$gs_ref")"
echo "box-test: emoji-godot $ref @ $(git -C "$wt" rev-parse --short=8 HEAD), emoji-gs $gs_ref @ $(git -C "$gwt" rev-parse --short=7 HEAD): ${1#--run} ${2:-}"
cd "$wt"
# a fresh worktree has no .godot cache; the gates (menu-census) need one
godot --headless --path . --import > .box-test-import.log 2>&1 || { tail -20 .box-test-import.log; exit 1; }
if [ "$1" = --run ]; then
	GS_WT=$gwt bash -c "$2"
else
	make --no-print-directory "$@" GS_REPO="$gwt"
fi
REMOTE
