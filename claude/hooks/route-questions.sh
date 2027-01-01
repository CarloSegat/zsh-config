#!/bin/sh
# PreToolUse(AskUserQuestion): sessions listed in ROUTED ask the owner through
# the coordinator session instead of their own window (owner, 2026-12-28).
# Off (owner, 2027-01-01): SLAVE asks the owner directly. To relay again: ROUTED="a3913145-d3a4-4592-8286-9917cfd1c39b"
ROUTED=""
COORDINATOR="Other Claude instance detection"
sid=$(jq -r '.session_id // empty')
for s in $ROUTED; do
  [ "$sid" = "$s" ] || continue
  jq -n --arg c "$COORDINATOR" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny",
    permissionDecisionReason: ("Owner rule: do not ask in this window. Send this question, with its options, descriptions and recommended option, via SendMessage to \"" + $c + "\", then wait for its reply and treat it as the owner'"'"'s answer.")}}'
  exit 0
done
exit 0
