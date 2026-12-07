#!/bin/sh
# PreToolUse(Bash): on the Mac, deny every emoji test run (owner, 2026-12-06:
# "NOTHING should run on the mac ... Dont ever consider running tests on mac").
# Tests run on the box: box-test.sh (game), ssh car-ms-7885 (anything else).
[ "$(uname)" = Darwin ] || exit 0
input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
# a heredoc that only cat or tee reads is data
cmd=$(printf '%s' "$cmd" | perl -0777 -pe 's/(^|[;&|(]\s*)((?:cat|tee)\b[^\n]*?<<-?\s*(['\''"]?)(\w+)\3[^\n]*\n).*?\n\4(?=\n|$)/$1$2$4/gs')
# quoted text with spaces is data (commit messages, echo into docs), unless a shell or eval runs it
cmd=$(printf '%s' "$cmd" | perl -0777 -pe 's/((?:-l?c |eval )?)("[^"]*"|'\''[^'\'']*'\'')/($1 ne "" || $2 !~ m{\s}) ? "$1$2" : ""/ge')
# a make dry run prints recipes; the Makefiles have no `+` lines, and $(MAKE) lines pass -n down
cmd=$(printf '%s' "$cmd" | perl -pe 's/\bmake\b[^;&|\n]*?\s(?:-[a-zA-Z]*n[a-zA-Z]*|--dry-run|--just-print|--recon)(?=\s|$)[^;&|\n]*//g')
case "$cmd$cwd" in *emoji*) ;; *) exit 0 ;; esac
case "$cmd" in ssh\ *|*box-test.sh*|*ff-merge.sh*) exit 0 ;; esac
nl='
'
# a read-only command alone (pipes allowed) is data; chained, the rest still counts
case "$cmd" in *[\;\&]*|*"$nl"*) ;; grep\ *|rg\ *|git\ *|sed\ *|awk\ *|cat\ *|echo\ *|printf\ *|jq\ *) exit 0 ;; esac
if printf '%s' "$cmd" | grep -Eq '(^|[^[:alnum:]_-])make([[:space:]]+[^;&|[:space:]]+)*[[:space:]]+(test|unit|e2e|test-unlocked|k8s-e2e|record)([[:space:]]|$|[;&|"'\'')])|(python3?([[:space:]]+-[^[:space:]]+)*[[:space:]]+|(^|[;&|(][[:space:]]*)(\./)?)[^[:space:];&|]*run_(all|unit|e2e|box)\.py|(^|[^[:alnum:]_])go[[:space:]]+test([[:space:]]|$)|godot[^;&|]*res://test/|record_e2e\.sh'; then
	reason='No tests on the Mac (owner, 2026-12-06). Game tests: box-test.sh <pushed ref> <make target and vars>, e.g. box-test.sh <branch> unit UNIT=<filter>. Anything else (go test, a forced godot run): push, then box-test.sh <ref> --run '\''<command>'\''; emoji-gs: GS_REF=<branch> box-test.sh main --run '\''cd "$GS_WT" && <command>'\''.'
	jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
fi
