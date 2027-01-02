---
name: node-review
description: >
  Heavyweight multi-agent review of Node/Bun application changes (TypeScript or JavaScript servers, their React or server-rendered UI, database and migrations) for praxis and conventions: boundary validation, authorization, layering, type safety, async and transaction correctness, performance, accessibility and test coverage.
  Use when the user wants Node, Bun or TypeScript app code reviewed, audited or checked against conventions, including pasted code, a pull request, or a quality pass before merging. For Astro marketing websites use website-review.
---

# Node Review

A structured, multi-pass review of Node/Bun application code: profile the repo, scope the change, fan out independent finder agents, adversarially verify every finding, report only what survives. This is a review — flag, don't fix. Never modify code unless the user explicitly asks you to apply fixes afterwards.

## Arguments

The skill input may contain an effort level, review targets, or both, in any order (e.g. `/node-review ultra`, `/node-review light src/routes.ts`, `/node-review 189`):

- **Effort level** — one of `light`, `full` (alias `heavy`), `ultra` (alias `ultracode`). When given, it overrides the size heuristic in Phase 2. When absent, pick the level from the heuristic.
- **Targets** — file paths, directories, a PR number, or pasted code. Anything that isn't an effort keyword is a target for Phase 1.

## Phase 1 — Scope and profile

Determine what to review, in this order of precedence:

1. Explicit input: files, directories, a PR number, or pasted code named by the user.
2. Otherwise the pending change: staged + unstaged work, untracked files (`git ls-files --others --exclude-standard`; a diff does not show them) and commits on the branch, diffed against the merge-base with the default branch (`git diff $(git merge-base HEAD origin/main)`).
3. If the working tree and branch are clean and nothing was named, ask what to review.

Collect context once, here, so finders don't repeat it:

- The changed-file list, split into **server files** (routes, handlers, domain modules, database, migrations, scripts, deploy config) and **client files** (`.tsx`, `.jsx`, browser `.ts`/`.js`, CSS, HTML, server-rendered templates).
- Repo conventions: root `CLAUDE.md`/`AGENTS.md`, any in changed directories, `README.md`, and design docs such as `docs/DESIGN_SYSTEM.md` (paths only; finders read them).
- **Stack profile**, read from `package.json`, the lockfile, `tsconfig.json` and the entry point: runtime (Bun or Node), server framework, UI, database and query layer, validation library, auth, test runner, and the typecheck/lint/format scripts.
- A 3–5 sentence summary of what the change does, from the diff and commit messages.

The profile is the yardstick. The established choice in this repo wins over any preference of yours or habit from another app: never propose swapping the framework, query layer, validation library or test runner. If `AGENTS.md` says to read framework docs in `node_modules` before writing code, finders read them before judging framework usage.

## Phase 2 — Choose depth

Use the effort level from the arguments if one was given; otherwise pick by size:

- **Light** (default for ≤ 2 files or ≤ ~80 changed lines): skip subagents. Review inline yourself against the applicable checklists in `checklists/`, then go straight to Phase 4 verification (self-verify each finding against the false-positive list) and Phase 5.
- **Full** (default for anything larger, or when the user says thorough/audit/heavy): run Phase 3 with parallel finder agents and Phase 4 with skeptic agents.
- **Ultra** (only when explicitly requested via `ultra`/`ultracode`): replace Phases 3–4 with the Workflow orchestration below — this skill instructing the call is the required opt-in. Warn briefly that it spawns many agents before launching.

### Ultra mode

Author a Workflow script (inline via `script`) that implements find → verify with these properties, passing the scope context and stack profile from Phase 1 in the finder prompts:

- **Finders**: the same six dimensions as Phase 3, each as an `agent()` call with a findings `schema`, told to read its checklist file and given the shared rules verbatim. Add a seventh finder with no checklist: an open-ended senior TypeScript reviewer pass over the whole diff.
- **Loop-until-dry**: after the first round, re-run the finder pool with the list of already-found issues excluded, until a round yields nothing new (2 dry rounds max, keyed on a `seen` set of file+line+claim — dedup against `seen`, not against confirmed).
- **Verification**: for each fresh finding, 3 parallel skeptic agents with distinct lenses — correctness (is the claim technically true in this code?), materiality (would a senior TypeScript engineer raise it?), and scope (is it on changed lines and not intentional?). Each returns the 0–100 score from Phase 4; a finding survives if ≥ 2 lenses score ≥ 75.
- **Return** the surviving findings with their verdicts (all-three-agree with code evidence → CONFIRMED, otherwise PLAUSIBLE), then continue to Phase 5 as normal.

## Phase 3 — Parallel finders

Launch the applicable finders concurrently (one Agent call per dimension, all in one message). Skip client finders when no client files changed; skip server finders when only client files changed. Every finder prompt must include: the file list, the convention doc paths, the stack profile, the change summary, an instruction to read its checklist file from this skill's directory, and the shared rules below.

| #   | Dimension                                                                                                               | Checklist                                             | Scope           |
| --- | ----------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------- | --------------- |
| 1   | Layering & types — responsibility, DRY, coupling, naming, type safety, dead code                                        | `checklists/server.md` §1–3                           | server + client |
| 2   | Boundaries & security — input validation, auth, same-origin, secrets, headers, uploads, injection                       | `checklists/server.md` §4                             | server          |
| 3   | Runtime & data — async, errors, transactions, migrations, resource cleanup, deploy config                               | `checklists/server.md` §5–6                           | server          |
| 4   | Performance — N+1 and unbounded queries, blocking I/O, waterfalls, unnecessary renders, bundle weight                   | `checklists/server.md` §7 + `checklists/client.md` §2 | server + client |
| 5   | UI — component contracts, state and data fetching, semantics, accessibility, mobile/PWA, design system                  | `checklists/client.md` §1, 3–5                        | client          |
| 6   | Tests — changed behavior without new/updated tests, missing regression test for bug fixes, untested auth or error paths | `checklists/server.md` §8                             | server + client |

Shared rules for every finder (include verbatim in each prompt):

- Report only issues on or directly caused by changed lines. Pre-existing problems in untouched code are out of scope unless the change makes them worse.
- Return raw findings as a list, each with: file:line, one-sentence problem statement, the concrete failure or cost, and the suggested fix direction (where the code should live, what the domain-named function would be).
- Follow the stack profile. Do not propose a different framework, library or architecture.
- No nitpicks a senior TypeScript engineer wouldn't raise. Nothing `tsc`, ESLint, Prettier or CI would catch — unless the repo has no such check for it.
- Flag explanatory/narrative comments for removal; only functional pragmas (`// @ts-expect-error`, `// eslint-disable...`, triple-slash directives, shebangs, license headers) stay.

## Phase 4 — Adversarial verification

Deduplicate findings across finders (same file+line+claim → one finding). Then verify each one — in Full mode with one skeptic agent per finder, given all of that finder's findings; in Light mode by re-examining the code yourself. The skeptic's job is to REFUTE: read the actual code and surrounding context, then score confidence 0–100:

- **0** — false positive; doesn't survive light scrutiny, or is pre-existing.
- **25** — might be real, could not be verified against the code.
- **50** — verified real, but minor or rare in practice.
- **75** — double-checked, very likely hit in practice; the current approach is insufficient, or a convention doc explicitly calls it out.
- **100** — certain, confirmed against the code, will happen frequently.

Drop everything below **75**. Known false-positive patterns to reject: intentional behavior related to the broader change; issues on unmodified lines; style opinions not backed by a checklist item or convention doc; linter/typechecker territory; "add tests/docs" boilerplate without a concrete missed scenario; multi-user authorization in an app that has one operator.

Score ≥ 75 with direct code evidence → verdict CONFIRMED; ≥ 75 on strong reasoning without full confirmation → PLAUSIBLE.

## Phase 5 — Report

Report surviving findings with the **ReportFindings** tool, ranked most-severe first, using this severity order:

1. correctness / security (bugs, auth gaps, injection, data loss)
2. layering (fat handlers, logic in the wrong layer, unsound types)
3. convention (validation, error mapping, transactions, migrations, repo idioms)
4. performance
5. accessibility / mobile
6. test-coverage
7. naming / maintainability

Use those slugs as `category`, set `verdict` from Phase 4, and make each `failure_scenario` a concrete input/state → wrong outcome chain. Empty array if nothing survived. Do not repeat the findings as prose; after the tool call, give a one-paragraph overall assessment of the change (what it does well, dominant theme of the findings). If ReportFindings is unavailable, fall back to a markdown list grouped by the same severity order with file:line, problem, and concrete fix for each.
