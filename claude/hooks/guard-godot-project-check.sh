#!/bin/sh
# allow/deny cases for guard-godot-project.sh; exit 1 on any mismatch
H=$HOME/.config/claude/hooks/guard-godot-project.sh
G=$HOME/REPOS/emoji-godot S=$HOME/REPOS/emoji-gs
fail=0
t() {
	want=$1; cwd=$2; c=$3
	d=$(jq -n --arg c "$c" --arg w "$cwd" '{tool_input:{command:$c},cwd:$w}' | sh "$H" | jq -r '.hookSpecificOutput.permissionDecision // empty')
	[ -n "$d" ] || d=allow
	[ "$d" = "$want" ] || fail=1
	printf '%-5s want %-5s  [%s] %s\n' "$d" "$want" "${cwd##*/}" "$c"
}
t allow "$G" 'godot --headless --import --path .'
t deny  "$S" 'godot --headless --import --path .'
t deny  "$S" 'cd /tmp && godot --headless --import --path .'
t allow "$S" "cd $G && godot --headless --import --path ."
t allow "$S" "godot --headless --import --path $G"
t deny  "$G" "godot --headless --path $S"
t deny  "$S" 'HOME=/tmp timeout 60 godot --headless --import'
t deny  "$S" "$HOME/.local/bin/godot --headless --import --path ."
t allow "$S" 'git commit -m "fix(x)" -m "godot --import in a body"'
t allow "$S" 'grep -rn godot docs'
t allow "$S" "box-test.sh main --run 'godot --headless --path .'"
t allow "$S" 'which godot'
t allow "$S" 'echo ok && ls'
exit $fail
