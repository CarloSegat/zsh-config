#!/usr/bin/env python3
import sys, json, base64, ssl, subprocess, urllib.request

REPO = "carlosegat/emoji-game-godot"
CHECKOUT = "/Users/carlosegat/REPOS/emoji-godot"
ENV_FILE = "/Users/carlosegat/.local/share/emoji/gitea.env"
USAGE = "usage: gitea-pr.py open <head> <base> <title> <body> | approve <n> | merge <n> | setup"


def _env():
    env = {}
    for line in open(ENV_FILE):
        line = line.strip()
        if "=" in line and not line.startswith("#"):
            k, v = line.split("=", 1)
            env[k] = v.strip().strip('"').strip("'")
    return env


def _call(method, path, payload=None):
    env = _env()
    tok = base64.b64encode(f'{env["GITEA_USER"]}:{env["GITEA_PASSWORD"]}'.encode()).decode()
    req = urllib.request.Request(
        f'{env["GITEA_URL"].rstrip("/")}/api/v1/repos/{REPO}{path}',
        data=None if payload is None else json.dumps(payload).encode(),
        method=method,
        headers={"Authorization": "Basic " + tok, "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, context=ssl.create_default_context(), timeout=60) as r:
        body = r.read()
        return json.loads(body) if body else {}


def _git(*args):
    return subprocess.run(["git", "-C", CHECKOUT, *args], capture_output=True, text=True)


def _clean_up_local(branch):
    _git("fetch", "origin", "--prune")
    for block in _git("worktree", "list", "--porcelain").stdout.split("\n\n"):
        if f"branch refs/heads/{branch}" in block:
            path = block.split("\n")[0].removeprefix("worktree ")
            _git("worktree", "remove", path)
    _git("branch", "-D", branch)


def main():
    if len(sys.argv) < 2:
        sys.exit(USAGE)
    cmd = sys.argv[1]
    if cmd == "open":
        head, base, title, body = sys.argv[2:6]
        print(_call("POST", "/pulls", {"head": head, "base": base, "title": title, "body": body})["html_url"])
    elif cmd == "merge":
        n = sys.argv[2]
        head = _call("GET", f"/pulls/{n}")["head"]["ref"]
        _call("POST", f"/pulls/{n}/merge", {"Do": "fast-forward-only", "delete_branch_after_merge": True})
        _clean_up_local(head)
        print(f"merged {n}, deleted {head} on origin and locally")
    elif cmd == "approve":
        n = sys.argv[2]
        _call("POST", f"/pulls/{n}/reviews", {"event": "APPROVED"})
        print(f"approved {n}")
    elif cmd == "setup":
        _call("PATCH", "", {"default_delete_branch_after_merge": True})
        print("repo default: delete branch after merge")
    else:
        sys.exit(USAGE)


main()
