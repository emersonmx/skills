---
name: git-worktrees
description: Steps for creating, configuring, finishing and cleaning up git worktrees. Use before spawning a subagent that changes files, squash-merging a branch, removing a worktree, or listing unmerged branches.
---

# Git worktrees

## Create

- Location: `<repo>/.claude/worktrees/<name>`, chosen by the harness. If
  `git check-ignore -q .claude/worktrees/x` fails, add `.claude/worktrees/` to
  the repo's own `.gitignore` (never the global one) and commit that on the
  worktree's branch.
- Spawn the subagent with `isolation: "worktree"` and give it the branch name,
  its base and the direnv steps below. Its first steps:
  1. `git branch -m <branch>`
  2. Only when the base isn't `origin/main` (unpushed local `main`, stacked
     work): `git reset --hard <base>`, safe right after creation.
- Its final answer reports the worktree path and branch.

## Local config

- Untracked files a worktree needs (e.g. `local.properties`) are listed in the
  repo's `.worktreeinclude` (`.gitignore` syntax, repo root); the harness copies
  the gitignored files it matches. List exact names, since broad patterns catch
  files that must never be copied:
  - `.envrc`: direnv blocks the copy; the main checkout's one is used instead.
  - `.claude/settings.local.json`: personal settings, matched by `*.local.*`.
- List `.env` only when a tool reads the file directly.
- A repo without a `.worktreeinclude` is normal: it means no file needs copying.
  Create or extend it only when a command fails in the worktree because a
  specific ignored file is missing: add that file's exact name and commit it on
  the worktree's branch.

## direnv

Only for repos with an `.envrc`:

- Run every command from inside the worktree, through
  `direnv exec <main checkout> <command>`, where `<main checkout>` is the
  absolute path on the first line of `git worktree list`. It loads the
  environment the user already approved there and keeps the current directory,
  so calling it from the main checkout would run the command there instead.
- If direnv reports the `.envrc` as blocked, stop and tell the user. Approving
  it is the user's decision.

## Finish (squash merge)

From the main checkout, only when the user asks:

1. `git status -sb`
2. `git merge --squash <branch>` and one Conventional Commit, with `Closes #N`
   when it resolves an issue. Never a merge commit or a fast-forward.
3. Clean up as below, plus `git push origin --delete <branch>`.
4. Push `main`; `Closes #N` closes the issue (don't `gh issue close`).

## Clean up

- `git worktree remove <path>` and `git branch -D <branch>` together (`-D`
  because squash merges aren't seen as merged).
- Leave remote branches alone unless asked or squash-merging.

## Unmerged branches

A branch is already in `main` when `git merge-tree --write-tree main <branch>`
prints the tree of `main` (`git rev-parse 'main^{tree}'`).
