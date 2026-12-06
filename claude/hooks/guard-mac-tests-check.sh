#!/bin/sh
# allow/deny cases for guard-mac-tests.sh; exit 1 on any mismatch
H=$HOME/.config/claude/hooks/guard-mac-tests.sh
fail=0
t() {
	want=$1; c=$2
	d=$(jq -n --arg c "$c" '{tool_input:{command:$c},cwd:"/x/emoji-gs"}' | sh "$H" | jq -r '.hookSpecificOutput.permissionDecision // empty')
	[ -n "$d" ] || d=allow
	[ "$d" = "$want" ] || fail=1
	printf '%-5s want %-5s  %s\n' "$d" "$want" "$c"
}
t allow 'cd /x && git add -A && git commit -m "test(x)" -m "make test runs faster" -m "go test ./... too"'
t allow "cd /x && git commit -m 'make unit is fine'"
t allow 'cd /x && git commit -m "first
make test SLOT=3 in a multi-line body"'
t deny  'cd /x && git commit -m "msg" && make test SLOT=3'
t deny  'make unit UNIT=a'
t deny  'cd /x && go test ./...'
t deny  'bash -c "make test"'
t allow 'box-test.sh main --run "make test"'
exit $fail
