---
name: wtf
description: "Rebuild the user's context on the current task from scratch, in plain words, so they can make the pending decision. Use for /wtf when the user forgot what is going on or is too tired to piece it together."
argument-hint: "[task, when several are open]"
disable-model-invocation: true
---

# WTF

The user lost the thread: they were away, or they are tired. Rebuild it so they can decide without scrolling back. Brief the task $ARGUMENTS names, else the current one.

1. **Gather.** Read the conversation from the user's original request on. Check the live state it refers to instead of trusting old messages: git status and log of the repos and worktrees it touched, running agents and background jobs, plan files.
2. **Answer** in four parts, a few short sentences each:
   - **Goal**: what the user asked for, and why.
   - **Done**: what is finished, and whether it was verified.
   - **Now**: what is running, or where work stopped and why.
   - **Decision**: what waits on the user, what each option means in practice, and which one Claude recommends, with the reason. Nothing waits on the user: say so and name the next step.
3. **Ask** the decision with `AskUserQuestion`, the recommendation first. Several open decisions: brief the one blocking the work, list the others in one line each, and point to `/loose-ends`.

Rules:
- Assume the user remembers nothing. Explain every name, file, term and acronym in a few words the first time it appears.
- Plain language, like one human talking to another. No jargon, no `path:line`, no code unless the decision is about that code.
- State only what the conversation or the live state shows; name anything unknown as unknown.
- At most 250 words before the question.
