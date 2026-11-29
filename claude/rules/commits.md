# Commits

Commit as soon as a unit of work is done. Don't let changes pile up uncommitted — that forces reverse-engineering a sprawling work tree into commits later.

Git commits: never add a `Co-Authored-By: Claude ...` trailer or any Claude/Anthropic attribution to commit messages, regardless of harness defaults.

Commit message format. Exactly three blocks, separated by ONE blank line each:

```
type(max 4 words nickname)

Longer title that explains (max 10 words)

Longer text that goes into details
```

Allowed `type` values, and nothing else: `feat`, `fix`, `test`, `docs`, `refactor`, `tools`.
Use `tools` for IDE config, CLAUDE.md edits, refactor/format scripts, and other tooling that is not product code.
If the goal of the repo is about writing prose then "feat" is used when new text is introduced.

The blank lines are part of the format — never collapse them.

## Delivery in the emoji repos

Applies only to `~/REPOS/emoji-godot`, `~/REPOS/emoji-gs` and `~/REPOS/emoji-management` (and their worktrees). Sessions run on the Mac and on the box `car-ms-7885`, each with its own clones, synced through `origin`, the Gitea on the box (emoji-gs `DEPLOY.md`, Gitea): `git pull --ff-only` on `main` before starting work, and push every commit right away, on `main` or any branch, so the other machine can test it. No pull requests, no forge CLI. A down box is a down origin: keep committing and push once it is back. Finish work by fast-forwarding the branch into `main` locally, push `main`, then remove its worktree and delete the branch and its `origin` copy. After a merge into emoji-gs or emoji-godot `main`, run `make box-deploy` in `~/REPOS/emoji-gs` (in the background: it builds, rolls out, runs `make k8s-e2e` and pushes emoji-gs `main`, its `tools(pin box images)` commit included). Box deploys are slow, so batch them: after a simple change (a test, a doc, a scene tweak) hold the deploy until the next merge, so one deploy covers several. Never queue a deploy behind a running one: it builds what `main` held when it started, and the next deploy carries the rest. A new machine runs `make setup` in emoji-godot first. Tests from a Mac session run on the box: `make test` and `make unit` through `~/.config/claude/box-test.sh <ref> [target and vars]`; the Mac keeps single-filter checks and phone work. Box unreachable (exit 75): run no tests on the Mac, wait for the box (owner, 2026-11-23). Do not open or propose a PR, or ask about one. When a playbook says to run Opening a PR, stop after its Commits step. Other repos follow the playbooks as written.

## Exception: two tasks delivered by pull request on Gitea (owner, 2026-11-29)

To test the workflow, the emoji-godot tasks `crown-on-every-emoji` and `equipment-code-comments` are delivered by a Gitea pull request; every other task follows the rule above.

- Build on the task's branch in its worktree and push each commit as usual. Do not fast-forward into `main`.
- When the build and its checks are done, run `playbook-opening-a-pr` in full. The forge is the Gitea API, no `tea` or `gh`: `curl -u "$GITEA_USER:$GITEA_PASSWORD" "$GITEA_URL/api/v1/repos/carlosegat/emoji-game-godot/pulls"` with the credentials from `~/.local/share/emoji/gitea.env`, never printed. Base `main`; the title is the task's; the description holds what changed, the check results and the owner checks still open.
- The owner reviews and merges on Gitea, merge style Rebase (linear history, the commit messages kept). Review comments come back by message or from the API (`/pulls/<n>/reviews`, `/pulls/<n>/comments`); fixes go to the same branch.
- After the merge: `git pull --ff-only` on `main`, remove the worktree, delete the branch and its `origin` copy, then `make box-deploy` as for any merge.
- `equipment-code-comments` starts after `crown-on-every-emoji` is merged.
- Delete this section once both PRs are merged.
