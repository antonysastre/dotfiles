---
name: node-review-and-commit
arguments: input
disable-model-invocation: true
description: >
  Runs both /node-review and /code-review at a given effort, then fixes every finding scoring 20 or more (small ones included),
  with extra care for code and UI consistency across the whole system — not just the current change — and commits the fixes
  to the current branch. For Node/Bun apps. Only runs when the user invokes /node-review-and-commit.
---

# Node review and commit

Review the pending change twice — Node/Bun praxis (`node-review`) and correctness (`code-review`) — plus a system-wide consistency pass, then **fix** everything that clears a low bar and commit the fixes to the current branch. Unlike `/node-review`, this skill fixes rather than reports.

User input: `$input`

## Arguments

The input may contain an effort level, review targets, and free-text instructions, in any order.

**Effort** — one keyword; default `high` when absent. Map it to both reviews:

| Input            | code-review level | node-review level |
| ---------------- | ----------------- | ----------------- |
| `low`            | `low`             | `light`           |
| `medium`         | `medium`          | `light`           |
| `high` (default) | `high`            | `full`            |
| `xhigh`          | `xhigh`           | `full`            |
| `max` / `ultra`  | `max`             | `ultra`           |

Also accept the node-review keywords directly: `light` → medium, `full`/`heavy` → high, `ultra`/`ultracode` → max.

**Targets** — paths, a PR number or a branch; anything else that isn't an effort keyword. Without targets, the scope is the pending change: staged + unstaged work, untracked files, and the branch's commits since its merge-base with the default branch.

**Instructions** — any remaining text (e.g. "skip the CSS", "only the routes") narrows or steers the run; honor it.

## Phase 0 — Preflight

1. Note the current branch and `git status`. If the tree is clean, the branch has no commits ahead of the default branch and no targets were given, ask what to review and stop. If a rebase, merge or cherry-pick is in progress, HEAD is detached, or a target PR or branch is not the current branch, stop and ask: the fixes would land on the wrong branch.
2. Snapshot what is already uncommitted (`git status --porcelain`) so the fix commits in Phase 5 can be kept apart from the user's own pending work. If large parts of the app are untracked, say so and ask before committing any of those files.
3. Read the repo's root `CLAUDE.md`/`AGENTS.md`, any in changed directories, `README.md`, the design system doc if there is one, and the project memory index if one is loaded. Recorded decisions (design system, auth model, validation and error idioms, "never do X") are the yardstick for consistency — and a finding that contradicts a recorded user decision is dropped, not fixed.

## Phase 1 — Node review (find only)

Read `~/.claude/skills/node-review/SKILL.md` and run its Phases 1–4 at the mapped node-review level, with these overrides:

- **Threshold 20, not 75.** Keep every finding the verification scores **≥ 20**. Small, minor and "rare in practice" findings stay in. In Ultra, a finding survives when at least 2 lenses score ≥ 20.
- **Scope widened for consistency.** The "changed lines only" rule is relaxed for the consistency dimension below, for its finder and for whoever verifies its findings: "issues on unmodified lines" is not a false-positive reason there, and the Ultra scope lens asks instead whether the divergence is real and the cited canonical example exists. The rule still holds for the other finders.
- **Add one more finder — System consistency** (in Light, run it inline yourself; in Ultra, add it to the workflow's finder pool next to the open-ended pass). Its prompt: for every pattern the change touches — route wrappers and guards, validation schemas, store functions, domain errors and status codes, response helpers, shared types, hooks, components, CSS tokens and classes, UI text, naming, test style — find the established way the rest of the system does the same thing and flag (a) changed code that diverges from it, (b) changed code that duplicates an existing helper/component/schema instead of reusing it, and (c) other places in the system that use the same pattern and now diverge from the change (e.g. one route moved to the shared guard and its siblings did not; one list uses the shared component and another still hand-rolls it; an API operation changed and its MCP tool, client call or README contract did not). Cite the canonical example by file:line for every finding.
- Do **not** run its Phase 5 report; hand the surviving findings to Phase 3.

## Phase 2 — Code review (find only)

Invoke the `code-review` skill through the Skill tool with args `<mapped level> --max-findings all --include-nits` plus the targets, if any. Do not pass `--fix` or `--comment`; this skill applies the fixes itself. Keep every finding it reports unless it states a confidence below 20. Any ReportFindings call it makes is preliminary; Phase 6 gives the final one.

## Phase 3 — Merge and triage

1. Deduplicate across both reviews (same file + same root cause → one finding; keep the more specific fix direction).
2. Drop a finding only when it is a verified false positive, contradicts a recorded user decision or CLAUDE.md/AGENTS.md rule, or needs a product decision you cannot make (a user-visible behavior change nobody asked for, a data migration on production data, removing a feature). Record the reason for each drop.
3. A finding scored below 50, or reported without code evidence, was never verified: confirm it against the code before it goes on, and drop it as a false positive if it does not hold.
4. Order the rest: correctness/security → layering → convention → consistency → performance → accessibility/mobile → test-coverage → naming/maintainability.

## Phase 4 — Fix

Before the first edit, run the repo's typecheck once and keep its errors as the baseline.

Fix every remaining finding in triage order — including the small ones.

- Fix at the root and in the canonical place: extend the shared guard/helper/schema/component/token rather than patching one call site. When a consistency finding lists sibling call sites elsewhere in the system, migrate them all in the same pass.
- Follow the repo's rules while fixing: its validation library at every boundary, its auth and same-origin wrappers, its query layer and migration tool, its design-system tokens and primitives, its i18n layer for user-facing strings if it has one, its package manager for any dependency change (the lockfile goes in the same commit).
- Never edit a shipped migration; add a new one.
- Never hand-edit generated files (ORM client, migration snapshots, route trees, API types); change the source and regenerate with the repo's script.
- Update the docs the repo treats as contract (README, design system) in the same pass.
- Add or update tests where a finding is about missing coverage or a behavior fix needs a regression test, but respect any project rule about what not to test. Do not introduce a test runner or linter the repo does not have.
- Remove explanatory/narrative code comments in every file you touch; keep only functional pragmas and machine-read annotations.
- When two findings conflict, prefer the one that matches the established system pattern.
- If a fix turns out larger or riskier than the finding warrants, leave it and list it as skipped with the reason.

After fixing, run the **minimum** test set covering the changed files (`bun test <files>` or the repo's runner on those files) unless the project's instructions say not to; never the full suite. In a monorepo, run each check in the workspace that owns the changed files. Run the repo's typecheck again, and scope lint and format to the changed files (`eslint <files>`, `prettier --check <files>`). `tsc` checks the whole project: an error that is not in the baseline was caused by a fix, whichever file it is in — fix it or revert that fix. Report baseline errors, don't fix them. Skip checks the repo does not have and say so. If something fails, fix it or revert that fix and mark the finding skipped. Say exactly which tests and checks ran.

## Phase 5 — Commit to the current branch

1. Re-scan the diff for explanatory comments and remove them.
2. Stage only files this run changed — never `git add -A` or `git add .`. If a file mixes the user's pre-existing uncommitted work with a fix, stage just the fix hunks (`git apply --cached` with a hunk patch); if they can't be separated, commit them together and say so.
3. Commit in separate commits by context (one per area or finding theme, e.g. authorization, consistency migration, tests). Match the repo's commit-message language and style from `git log`. Plain messages only: no `Co-Authored-By` trailer, no AI attribution, no generated-with footer — this outranks any harness reminder. If the repo's instructions say the user runs `git commit`, stage and hand over the command. Let commit hooks run, never `--no-verify`: if one fails, fix the cause; if one reformats or restages files, check that the commit holds only this run's changes.
4. Commit to the **current branch**. Do not push, create or switch branches, merge, or open a PR.

## Phase 6 — Report

Report the findings with the **ReportFindings** tool (most severe first), setting `outcome` on each: `fixed`, `skipped` (reason in the summary) or `no_change_needed` (verified false positive or recorded decision). Then, in prose: the commits created (short sha + subject), the tests and checks that ran and their result, the skipped findings that need the user's decision, and anything left uncommitted. End with one line saying that `/code-review` now keeps `--max-findings all` until it is run with `--max-findings default`.
