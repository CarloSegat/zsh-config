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
t allow 'cd /x && echo "merged: UNIT (box: make test, go vet)" >> BUILD.md'
t deny  "bash -lc 'make unit UNIT=a'"
t deny  'eval "go test ./..."'
t deny  'cd /x && godot --headless --path . "res://test/e2e/a/a.tscn"'
t deny  'env FOO="a b" make test'
t allow 'cd /x && make -n test-unlocked GODOT=/x/godot | grep import'
t allow 'make --dry-run unit'
t deny  'make -n lint && make unit'
t deny  'make -j4 test'
t deny  'echo x && make test'
t allow 'cd /x; grep -n rsync test/run_box.py | head'
t deny  'cd /x && python3 test/run_all.py --unit-only'
t deny  'python3 -u test/run_e2e.py --suite=fight'
t deny  'cd /x && ./test/run_unit.py'
t deny  'test/run_all.py'
t allow 'grep -rn make test docs | head'
t allow "cd /x && cat >> f <<'EOF'
- full runs (box make test: a, b)
EOF
git add f"
t allow "echo a >> f; cat <<EOF >> g
make unit UNIT=x ran on the box
EOF"
t deny  "bash <<'EOF'
make test
EOF"
t deny  "cat > x.sh <<'EOF'
echo hi
EOF
make test"
exit $fail
