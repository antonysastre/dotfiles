---
name: merge-sync-cleanup
arguments: input
description: >
  Finish the current session's PR end-to-end: merge it to main, sync the machine's
  main checkout, then delete the feature branch (local + remote) and remove the git worktree.
  Trigger when the user says "merge-sync-cleanup", or asks to merge the current/this PR and
  clean up — wrap up the branch, ship it and tidy up, merge and remove the worktree, or finish
  and delete branches after merging. Optional $input may name the merge method (squash/merge/rebase).
---

You are finishing and tearing down the current feature branch. This is **destructive and outward-facing** (it writes to main, deletes branches on the remote, and removes a worktree). The user invoking this skill is the authorization to proceed — including the merge itself, opening a PR if none exists, and deleting the branch/worktree — so do not ask for blanket permission. You MUST still hard-stop on the guardrail failures below and report instead of forcing through.

## Key rules (read first — these are the failures that keep recurring)

1. **Never pass `--delete-branch` to `gh pr merge`.** After merging, gh tries to `git checkout main` in the current directory. From a worktree that fails with `fatal: 'main' is already used by worktree at '<MAIN>'`, and gh aborts _after_ the merge but _before_ deleting the remote branch, leaving things half done. Merge plain, then delete the remote and local branches explicitly (steps 4 and 6).
2. **Leave the worktree before touching MAIN — and never assume you landed in MAIN.** Worktree-isolated sessions refuse `git -C <MAIN> …` and `cd <MAIN> && git …`. Use the `ExitWorktree` tool (`action: "remove"`), then check `pwd`. `ExitWorktree` returns to the directory the session was *launched* in, which is MAIN only if the session started there. Background jobs are often launched in a placeholder directory under `.claude/worktrees/` and their shell cwd is reset to it after every Bash call, so a standalone `cd <MAIN>` does not stick. When `pwd` ≠ MAIN, run every MAIN command as `cd <MAIN> && <one git command>` (step 5).
3. **Keep every git/gh command simple.** One command per Bash call, no subshells, heredocs or `$(…)` beyond `gh pr edit --body "$(cat <<'EOF' … EOF)"` and the `cd <MAIN> && <one git command>` prefix from rule 2. Compound commands get refused by the worktree sandbox.
4. **Never `git stash`, reset, or checkout over uncommitted work in MAIN.** If MAIN is dirty, stop and ask (step 5).

## 1. Gather context (read-only)

- `git branch --show-current` → the feature branch. If it is `main`/`master`, STOP — nothing to finish.
- `git rev-parse --show-toplevel` → the worktree path (WT).
- `git worktree list` → the **first** entry is the primary/main checkout. Capture that path (MAIN).
- `gh pr view --json number,url,state,headRefName,mergeStateStatus,title,baseRefName` → the PR for this branch.
  - **No PR yet:** create one — the user is asking to ship this branch. Push if needed (`git push -u origin <branch>`), then `gh pr create --base main --head <branch> --title "<title>" --body "<body>"` written per step 3. Continue with the new number.
  - PR exists but `state` is not `OPEN`: STOP and tell the user.

## 2. Guardrails — hard-stop and report if any fail

- **Working tree must be clean.** `git status --porcelain` in WT. If dirty, STOP, show the changes, and ask for an explicit go-ahead — removing the worktree discards anything not committed.
- **PR must be mergeable.** `gh pr checks <number>` first; only if something is pending, `gh pr checks <number> --watch --interval 30` (each poll prints a line, so never shorten the interval), then `mergeStateStatus`.
  - If a check fails, look at _why_ (`gh run view <run-id> --log-failed`) and whether `main` fails the same way (`gh run list --branch main --limit 3`). A pre-existing, trivial, mechanical failure (lint whitespace, formatting) may be fixed on the branch, committed, pushed and re-checked. Anything substantive: STOP, surface the failing checks, and let the user decide.
  - `BLOCKED`/`DIRTY` (conflicts, required reviews): STOP and report.
- **Base is main.** `baseRefName` must be `main` (or the repo default). Otherwise STOP and confirm.

Print a one-line plan (merge PR #N into main via <method>, sync MAIN, delete <branch> local+remote, remove worktree WT) and proceed.

## 3. Refresh the PR title and description

With `--squash`, the PR title/body become the commit message on main, so make them short and current. **Do not read the full diff** — on a large PR `gh pr diff` alone costs tens of thousands of tokens, and the PR body usually already says what the diff says.

- Read cheaply first: `gh pr view <number> --json title,body`, `git log main..HEAD --oneline`, `gh pr diff <number> --stat` (one line per file).
- **If the existing body covers every commit's theme and the file list holds no surprise (a file the body never mentions), keep it: say so and move on.** This is the normal case when the PR was written or updated in the same session.
- Only when the body is missing, stale (describes commits that are gone, or misses whole commits) or contradicts the stat, read further — and then per file (`gh pr diff <number> -- <path>`), never the whole diff.
- **Title:** one concise, imperative line naming the change. No trailing period, no ticket noise, no AI attribution.
- **Body:** one short sentence plus a handful of bullets — what changed, anything a future reader needs (migrations, config, follow-ups). Drop stale history and resolved TODOs. No "Generated with" / "Co-Authored-By" footers.
- Apply with `gh pr edit <number> --title "<title>" --body "<body>"`.

## 4. Merge the PR

- Method: `--squash` by default; `merge` or `rebase` if `$input` names one.
- `gh pr merge <number> --<method>` — **no `--delete-branch`** (see key rule 1).
- Confirm: `gh pr view <number> --json state,mergeCommit` shows `MERGED` and the squash sha.
- Delete the remote branch now, while still in WT: `git push origin --delete <branch>`. "remote ref does not exist" counts as success.

## 5. Leave the worktree and sync MAIN

- Call `ExitWorktree` with `action: "remove"`. It will report the branch's commits as "unmerged" because MAIN's local `main` hasn't been pulled yet — that is expected; the commits are already on `origin/main` via the merge, so re-invoke with `discard_changes: true`. This also deletes the local branch. If the tool refuses for _uncommitted files_, that is a real problem — go back to step 2.
- Run `pwd` and compare it with MAIN.
  - **`pwd` = MAIN:** run the commands below as plain git.
  - **`pwd` ≠ MAIN** (the session was launched elsewhere, typically a placeholder directory under `.claude/worktrees/`): the session cannot be moved into MAIN. Run every command in steps 5–6 as `cd <MAIN> && <command>` in a single Bash call, so it provably runs in MAIN. Never rely on git resolving the parent repo from the launch directory, even when it would. Remember this for the report (step 7).
- Before pulling: `git status --porcelain` in MAIN. If MAIN has uncommitted changes that overlap files touched by the PR, `git pull --ff-only` will refuse. **Do not stash, reset or discard them** — they are the user's in-progress work in their own checkout. Report which files collide, and offer: (a) commit the WIP to a new branch and rebase it on the updated main, (b) leave MAIN un-synced for the user to handle. Wait for the answer.
- If clean (or the user chose (a) and it's done): `git fetch origin --prune`, `git checkout main`, `git pull --ff-only origin main`, then `git log --oneline -1` to confirm the merge sha is at HEAD.

## 6. Final branch and worktree cleanup (from MAIN)

Same rule as step 5: if `pwd` ≠ MAIN, prefix each command with `cd <MAIN> && `.

- `git worktree prune`
- `git branch -D <branch>` — "branch not found" is fine (ExitWorktree already removed it).
- `git ls-remote --heads origin <branch>` should print nothing; if it does, `git push origin --delete <branch>`.
- `git worktree list` should show only MAIN.

## 7. Report

State plainly: PR #N merged to main (URL, squash sha), MAIN synced to <sha> on `main` (or NOT synced and why), feature branch deleted local + remote, worktree removed. Then state where the session actually is, from a final `pwd`:
- **`pwd` = MAIN:** say the session's working directory is now MAIN.
- **`pwd` ≠ MAIN:** say plainly that the session is still in `<pwd>`, not MAIN, because that is where it was launched and its cwd is pinned there. Say that MAIN itself is synced and clean, and that the next session should be started from MAIN. If `<pwd>` is a placeholder under `.claude/worktrees/` that is not in `git worktree list` and holds only cache, tell the user it can be deleted once this session has ended. Never claim the session is in MAIN when `pwd` says otherwise.

If any uncommitted files were discarded with the worktree, remind the user they lived only there.

## Notes

- **Token budget.** This skill is ~20 small git/gh calls and each one re-sends the session context, so run it in a fresh session when the current one is long — and never read the full PR diff (step 3).
- Never force-push, and never delete `main`/`master`.
- If `gh` isn't authenticated or the repo has no remote, STOP and say so rather than half-completing.
- If the user has already run `gh pr merge … --delete-branch` by hand and hit the `'main' is already used by worktree` error: the merge usually _did_ succeed. Verify with `gh pr view <n> --json state`, then resume from the remote-branch deletion in step 4.
- Take the user's request into account: $input.
