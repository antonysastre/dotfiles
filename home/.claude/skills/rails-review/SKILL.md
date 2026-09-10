---
name: rails-review
description: >
  Heavyweight multi-agent review of Rails/Ruby changes for Rails and Ruby praxis and conventions: fat models & thin controllers, single responsibility, DRY, naming, performance, test coverage, plus full ERB view review (organization, Rails conventions, HTML5 semantics, accessibility, security, N+1s, mobile/PWA).
  Use whenever the user asks to review, audit, QA, or improve Rails or Ruby code — models, controllers, services, jobs, concerns, migrations, views, partials, layouts — or asks whether an implementation follows Rails best practices, or wants a quality pass before merging.
  Also trigger on mentions of fat controllers, god models, SRP violations, logic in the wrong layer, XSS, N+1 in views, missing escaping, or messy partials, and when the user pastes Rails or ERB code asking for feedback.
---

# Rails Review

A structured, multi-pass review of Rails/Ruby code modeled on /code-review: scope the change, fan out independent finder agents, adversarially verify every finding, report only what survives. This is a review — flag, don't fix. Never modify code unless the user explicitly asks you to apply fixes afterwards.

## Arguments

The skill input may contain an effort level, review targets, or both, in any order (e.g. `/rails-review ultra`, `/rails-review light app/models/project.rb`, `/rails-review 189`):

- **Effort level** — one of `light`, `full` (alias `heavy`), `ultra` (alias `ultracode`). When given, it overrides the size heuristic in Phase 2. When absent, pick the level from the heuristic.
- **Targets** — file paths, directories, a PR number, or pasted code. Anything that isn't an effort keyword is a target for Phase 1.

## Phase 1 — Scope

Determine what to review, in this order of precedence:

1. Explicit input: files, directories, a PR number, or pasted code named by the user.
2. Otherwise the pending change: staged + unstaged work plus commits on the branch, diffed against the merge-base with the default branch (`git diff $(git merge-base HEAD origin/main)` covers all three).
3. If the working tree and branch are clean and nothing was named, ask what to review.

Collect context once, here, so finders don't repeat it:

- The changed-file list, split into **code files** (`.rb`) and **view files** (`.erb`).
- Repo conventions: root `CLAUDE.md` and any `CLAUDE.md` in directories containing changed files (paths only; finders read them).
- A 3–5 sentence summary of what the change does, from the diff and commit messages.

## Phase 2 — Choose depth

Use the effort level from the arguments if one was given; otherwise pick by size:

- **Light** (default for ≤ 2 files or ≤ ~80 changed lines): skip subagents. Review inline yourself against the applicable checklists in `checklists/`, then go straight to Phase 4 verification (self-verify each finding against the false-positive list) and Phase 5.
- **Full** (default for anything larger, or when the user says thorough/audit/heavy): run Phase 3 with parallel finder agents and Phase 4 with skeptic agents.
- **Ultra** (only when explicitly requested via `ultra`/`ultracode`): replace Phases 3–4 with the Workflow orchestration below — this skill instructing the call is the required opt-in. Warn briefly that it spawns many agents before launching.

### Ultra mode

Author a Workflow script (inline via `script`) that implements find → verify with these properties, passing the scope context from Phase 1 in the finder prompts:

- **Finders**: the same six dimensions as Phase 3, each as an `agent()` call with a findings `schema`, told to read its checklist file and given the shared rules verbatim. Add a seventh finder with no checklist: an open-ended senior-Rails-reviewer pass over the whole diff.
- **Loop-until-dry**: after the first round, re-run the finder pool with the list of already-found issues excluded, until a round yields nothing new (2 dry rounds max, keyed on a `seen` set of file+line+claim — dedup against `seen`, not against confirmed).
- **Verification**: for each fresh finding, 3 parallel skeptic agents with distinct lenses — correctness (is the claim technically true in this code?), materiality (would a senior Rails engineer raise it?), and scope (is it on changed lines and not intentional?). Each returns the 0–100 score from Phase 4; a finding survives if ≥ 2 lenses score ≥ 75.
- **Return** the surviving findings with their verdicts (all-three-agree with code evidence → CONFIRMED, otherwise PLAUSIBLE), then continue to Phase 5 as normal.

## Phase 3 — Parallel finders

Launch the applicable finders concurrently (one Agent call per dimension, all in one message). Skip view finders when no `.erb` files changed; skip code finders when only views changed. Every finder prompt must include: the file list, the CLAUDE.md paths, the change summary, an instruction to read its checklist file from this skill's directory, and the shared rules below.

| # | Dimension | Checklist | Scope |
|---|-----------|-----------|-------|
| 1 | Layering & responsibility — fat controllers, SRP, DRY, coupling, logic in the wrong layer | `checklists/backend.md` §1–4 | code |
| 2 | Rails praxis — conventions, callbacks, transactions, DB constraints, migrations (incl. consolidating unshipped ones), authorization & strong params, naming & domain language, broken windows | `checklists/backend.md` §5–6 + Rails-specific checks | code |
| 3 | Performance — N+1s (controller, model, and view-triggered), unbounded queries, Ruby-side filtering, missing indexes, fragment-caching candidates | `checklists/backend.md` §7 + `checklists/views.md` §5 | code + views |
| 4 | View quality — partial reuse & contracts, logic/queries in templates, route/form/i18n helpers, ERB security (raw/html_safe, sanitize, CSRF) | `checklists/views.md` §1–2, 4 | views |
| 5 | Semantics & devices — HTML5 semantics, accessibility, mobile touch/viewport/inputs, PWA app-shell concerns | `checklists/views.md` §3, 6–7 | views |
| 6 | Tests — changed behavior without new/updated specs, missing regression test for bug fixes, untested policies/scopes/services | `checklists/backend.md` §8 | code |

Shared rules for every finder (include verbatim in each prompt):

- Report only issues on or directly caused by changed lines. Pre-existing problems in untouched code are out of scope unless the change makes them worse.
- Return raw findings as a list, each with: file:line, one-sentence problem statement, the concrete failure or cost, and the suggested fix direction (where the code should live, what the domain-named method would be).
- No nitpicks a senior Rails engineer wouldn't raise. Nothing a linter, RuboCop, or CI would catch.
- Flag explanatory/narrative comments (Ruby and ERB) for removal; only functional pragmas, strict-locals magic comments, and machine-read annotations stay.

## Phase 4 — Adversarial verification

Deduplicate findings across finders (same file+line+claim → one finding). Then verify each one — in Full mode with a parallel skeptic agent per finding; in Light mode by re-examining the code yourself. The skeptic's job is to REFUTE: read the actual code and surrounding context, then score confidence 0–100:

- **0** — false positive; doesn't survive light scrutiny, or is pre-existing.
- **25** — might be real, could not be verified against the code.
- **50** — verified real, but minor or rare in practice.
- **75** — double-checked, very likely hit in practice; the current approach is insufficient, or a CLAUDE.md rule explicitly calls it out.
- **100** — certain, confirmed against the code, will happen frequently.

Drop everything below **75**. Known false-positive patterns to reject: intentional behavior related to the broader change; issues on unmodified lines; style opinions not backed by a checklist item or CLAUDE.md; linter/typechecker territory; "add tests/docs" boilerplate without a concrete missed scenario.

Score ≥ 75 with direct code evidence → verdict CONFIRMED; ≥ 75 on strong reasoning without full confirmation → PLAUSIBLE.

## Phase 5 — Report

Report surviving findings with the **ReportFindings** tool, ranked most-severe first, using this severity order:

1. correctness / security (bugs, XSS, missing CSRF, data loss)
2. layering (fat controllers, SRP, logic in the wrong layer)
3. rails-convention (callbacks, transactions, constraints, authorization, i18n, route/form helpers)
4. performance (N+1, unbounded queries)
5. accessibility / mobile
6. test-coverage
7. naming / maintainability

Use those slugs as `category`, set `verdict` from Phase 4, and make each `failure_scenario` a concrete input/state → wrong outcome chain. Empty array if nothing survived. Do not repeat the findings as prose; after the tool call, give a one-paragraph overall assessment of the change (what it does well, dominant theme of the findings). If ReportFindings is unavailable, fall back to a markdown list grouped by the same severity order with file:line, problem, and concrete fix for each.
