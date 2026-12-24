#!/bin/sh
# PreToolUse(Bash): on the Mac, deny a godot run whose project folder (--path,
# else the cd'd or current dir) has no project.godot. Godot then shows a modal
# "no main scene defined" alert on the owner's screen, even with --headless.
[ "$(uname)" = Darwin ] || exit 0
input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
# quoted text with spaces is data (commit messages, box-test.sh --run '...', ssh '...')
cmd=$(printf '%s' "$cmd" | perl -0777 -pe 's/("[^"]*"|'\''[^'\'']*'\'')/$1 =~ m{\s} ? "" : $1/ge')
printf '%s' "$cmd" | grep -Eq '(^|[;&|(]|&&)[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*(env[[:space:]]+|timeout[[:space:]]+[^[:space:]]+[[:space:]]+|exec[[:space:]]+)*([^[:space:];&|]*/)?godot([[:space:]]|$)' || exit 0
base=$cwd
d=$(printf '%s' "$cmd" | grep -Eo '(^|[;&|(]|&&)[[:space:]]*cd[[:space:]]+[^[:space:];&|]+' | tail -1 | sed -E 's/.*cd[[:space:]]+//')
[ -n "$d" ] && case "$d" in /*) base=$d ;; "~"*) base=$HOME${d#\~} ;; *) base=$cwd/$d ;; esac
p=$(printf '%s' "$cmd" | grep -Eo -- '--path[[:space:]=]+[^[:space:];&|]+' | tail -1 | sed -E 's/--path[[:space:]=]+//')
case "$p" in "") dir=$base ;; /*) dir=$p ;; "~"*) dir=$HOME${p#\~} ;; *) dir=$base/$p ;; esac
[ -f "$dir/project.godot" ] && exit 0
reason="No project.godot in $dir: godot would pop a modal alert on the owner's Mac. Run godot only inside an emoji-godot checkout or worktree (cd <it> && godot --headless --import --path .); emoji-gs and emoji-management need no godot."
jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
