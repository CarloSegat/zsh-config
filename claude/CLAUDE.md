Use as few tokens as possible. No politeness. No fluff.

Before any code change, read the leaf file (`~/.config/claude/principles/<name>.md`) of every principle the index in `rules/engineering-principles-index.md` marks as applying. Unprompted, every time.

I dictate often. Interpret loosely: typos, wrong homophones (e.g. SDS=STS, GWKS=JWKS, "i triple e"=IEEE), missing punctuation, and "she"/"he"/"it" mixups are voice-transcription artifacts, not literal.

For factual claims about external systems, docs, standards, or APIs: fetch primary sources (WebFetch / WebSearch) rather than relying on memory. Default to researching, not guessing.

For multi-part questions: answer one part at a time and wait for "ok" before the next part.

Write on point. This applies to prose you write into files (papers, docs, comments) as much as to chat.
Say the thing in the fewest words that still carry it: prefer one clause to two, an adverb or adjective to a subordinate clause that restates the noun, and a verb to a noun phrase built on a weak verb.

Also cut: signposts that announce structure instead of carrying content ("Two things follow.", "It is worth noting that", "which are made explicit here"), and restatements of a sentence's own premise in its final clause.

Use TaskCreate proactively when the conversation has multiple open threads or starts drifting across topics.
Track each open decision/sub-item as a task so nothing is lost when focus shifts.

## Claude config layout
`~/.config/claude/` is the source of truth (git). `~/.claude/` holds only symlinks into it plus runtime state. Put every new skill, agent, rule, or script under `~/.config/claude/<dir>/`, then `ln -sfn` it into `~/.claude/<dir>/`. Never create real config files in `~/.claude/`.

Scripts in `~/.config/claude/`, run them instead of reimplementing:
- `check-links.sh`: audits the layout above. Run after touching either tree.
- `mcp-sync.sh`: copies `mcp.json` (source of truth for user-scope MCP servers) into `~/.claude.json`, the only place Claude Code reads them from. Run after editing `mcp.json`; never `claude mcp add --scope user` directly.
- `list-sessions.sh`: lists Claude Code sessions (size, date, project, title). Run when asked about past sessions, session names, or disk use.
- `rm-session.sh <id> [--yes]`: deletes one session everywhere (transcript, tasks, file-history, session-env, temp, history.jsonl, `.claude.json`), refuses live sessions. Dry run without `--yes`. Run when asked to delete or clean up a session.
- `console-task.sh plan|commits <task folder> [max usd, default 10]`: runs `/task-plan` or `/task-commits` headless on Opus (`MODEL=fable` for Fable), billed to Console credits (ant profile `default`), `qwen-worker` on Sonnet. Run when asked to plan on Console or API credits; prints the skill's final message and the cost.
- `box-test.sh <emoji-godot ref> [make target and vars | --run '<command>']`: runs an emoji-godot make target (default `test`), or any shell command (in the imported emoji-godot worktree, `$GS_WT` the emoji-gs one), on the box from throwaway worktrees of the ref and of emoji-gs `GS_REF` (default main); exit 75 when the box is unreachable. Every emoji test from the Mac goes through it: filtered units, forced godot runs, emoji-gs `make test` and `go test`.
- `stall-watch.sh <minutes> <path>... [-- <process-name regex>]`: exits when delegated work stalls (no file change under the paths, no matching process). Start it in the background whenever an agent reports it is waiting.
- `ff-merge.sh <branch>`: merges an emoji-godot worktree branch into `main`: refuses a local branch behind or diverged from `origin`, rebases onto `origin/main`, force-pushes the branch, runs `box-test.sh <branch> unit`, fast-forwards and pushes `main`, deletes the branch and worktree. Serialized by a lock. Exits 3 on a rebase conflict (`main` untouched: resolve by hand, rerun), 4 on failed tests. Run it in the background.
- `gitea-pr.py open <head> <base> <title> <body> | approve <n> | merge <n> | setup`: the Gitea API for the emoji repos (no `tea` or `gh`), authenticated with `~/.local/share/emoji/gitea.env`. `merge` fast-forwards, then deletes the branch on `origin` and locally. Run it with `python3 -I`. Opening or merging PRs needs the owner's explicit ask: the emoji repos otherwise take no PRs.

Auto-invoked scripts (don't run by hand, wired in `settings.json`):
- `statusline-command.sh`: renders the status line (model, context %, 5h usage, reset).
- `hooks/guard-gs-launch.sh`: PreToolUse(Bash) hook, blocks ad-hoc emoji-gs game-server launches.
- `log-usage.sh <principles|skills|scripts> <name>`: PostToolUse hooks (Skill/Read/Bash) plus a UserPromptSubmit hook (for user-typed `/skill-name` commands) increment counters in `logs.md` on every principle read, skill invocation, or tracked-script run.

`logs.md`: usage counts for principles/skills/scripts, kept current by `log-usage.sh`. Untracked, one per machine. Don't hand-edit.

Uncommitted files: mention a dirty or uncommitted file only if you wrote it this session. Others' work in progress is not yours to report.

Email text: give it as a plain block I can copy and paste as is. No blockquote
markers, no leading `>` or bullets, no markdown emphasis, no smart quotes, no
em dashes. Just the lines of the email, starting at column 0.
