---
name: grill-me
description: Interview the user about a plan or design until the decisions that change what gets built are settled, then stop with a spec. Use when user wants to stress-test a plan, get grilled on their design, or mentions "grill me".
---

If the plan already carries a line `grilled: N questions` with N of 3 or more, reply "Nothing to grill." and stop.

Interview me about this plan until the decisions that change what gets built are settled, then stop.
Walk the design tree from the biggest decision down. For each question, give your recommended answer.
Ask one question at a time.

Ask only when the answer would change the code, the files touched, or how the result is checked. If every answer leads to the same work, decide it yourself.
Do not ask what the codebase, CLAUDE.md or my earlier answers already say: explore the codebase, or take my answer as given. Never reopen a decision I made.
If you would pick a default with near certainty, do not ask: record it as an assumption.

Stop when every remaining unknown is an assumption with an obvious default or too small to change the work. Seven questions is the ceiling: at seven, stop and list what is still open.
Finish with the spec: goal, decisions, assumptions I can veto, out of scope.
End the spec with the stamp, on its own line: `grilled: <number of questions you asked> questions`. Count real questions only, not assumptions.
