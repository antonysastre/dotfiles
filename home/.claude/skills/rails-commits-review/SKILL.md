---
name: rails-commits-review
arguments: input
argument-hint: "[commits=20] [effort=xhigh] [steering text]"
disable-model-invocation: true
description: >
  Reviews the last N commits on the default branch as one body of work — /rails-review full plus /code-review xhigh,
  a system-consistency pass and a design/usability pass — asks whether it is well stitched together, optimized and
  well coded, and whether the design and usability follow modern best practices; then fixes every verified finding,
  small ones included, in a worktree, commits by context and opens a PR. Only runs when the user invokes
  /rails-commits-review. Input: the number of commits (default 20), optionally an effort level and free-text steering.
---

# Rails commits review

Review the last **N** commits on the default branch as a whole, not PR by PR. Each commit was reviewed alone when it
landed; this pass looks for what one commit changed that another never followed — the seams. Then fix everything that
survives verification and ship it as one PR.

User input: `$input`

## Arguments

`$input` may hold, in any order: an integer **N** (commits to include; default `20`), an effort keyword (`low`,
`medium`, `high`, `xhigh` (default), `max`), and free text that narrows or steers ("skip the mailers", "focus on the
admin"). Map the effort: `low` → code-review low + rails-review light; `medium` → medium + light; `high`/`xhigh` →
that level + rails-review full; `max`/`ultra` → max + rails-review ultra (warn: many agents).

## Phase 0 — Preflight

0. **Echo the parameters first**, before any tool call, so the user sees what was understood and what fell back to a
   default. One short table, marking defaults explicitly:

   | Parameter | Value | Source |
   |---|---|---|
   | commits | `20` | default (no number given) / `$input` |
   | effort | `xhigh` → code-review xhigh + rails-review full | default / `$input` |
   | steering | — | none / the free text verbatim |
   | range | `main~20..main` | derived |

   If `$input` is empty, say so in one line ("no input — all defaults") above the table. If a word in `$input` matches
   neither a number nor an effort keyword, it is steering text; never guess a different meaning.
1. `git branch --show-current` must be the default branch and `git status --porcelain` empty; otherwise stop and say
   so (the scope is commits already on main, so nothing may be pending).
2. `git fetch -q origin && git pull --ff-only` so N counts from the real tip. Record the range as `main~N..main`.
3. `git log --oneline -N` and `git diff --stat main~N..main | tail -1`; list the changed-file counts per top-level
   directory. Print the N commit subjects and the size in one short paragraph so the user sees the scope.
4. Read the repo's root `CLAUDE.md` (and `docs/UI.md` or equivalent rulebook if present). Recorded decisions are the
   yardstick: a finding that contradicts one is dropped, never fixed. Note the user's global rules on comments, tests
   and commit attribution — they apply to every fixer.
5. If the repo has a test database shared between worktrees, note it: parallel test runs will deadlock on fixture
   load, so the final verification must run alone (Phase 4).

## Phase 1 — Find (read-only, all in one message)

Launch **eight** finder agents (`general-purpose`, read-only, in the main checkout) in a single message, plus the
`code-review` skill:

| # | Dimension | Checklist / brief |
|---|-----------|-------------------|
| 1 | Layering & responsibility | `~/.claude/skills/rails-review/checklists/backend.md` §1–4; plus dead code a later commit left behind |
| 2 | Rails praxis | `backend.md` §5–6; migrations in the range (consolidation, reversibility, data rewrites), Pundit on every new action, strong params, routes, enum discipline, security of new endpoints |
| 3 | Performance | `backend.md` §7 + `views.md` §5; N+1s, repeated queries per render (polled frames, admin count queries), session size, missing indexes for new predicates, jobs loading whole rows, cache writes per request |
| 4 | View quality | `views.md` §1–2, 4; partial contracts, logic in templates, i18n parity, ERB security, Turbo frame targeting |
| 5 | Semantics & devices | `views.md` §3, 6–7; WCAG 2.2 AA, focus after frame replacement, touch targets, inline forms that overflow narrow viewports, inputs under 16px on iOS, keyboard paths through menus/dialogs/TomSelect |
| 6 | Tests | `backend.md` §8; untested new behaviour, vacuous assertions, tests still describing a rule a later commit changed, helpers pasted across files |
| 7 | System consistency | No checklist. Same pattern spelled two ways by two commits in the range; a primitive one commit introduced and siblings it left behind; code/locale keys/docs/routes a later commit made dead; CLAUDE.md or docs the range contradicts. Cite the canonical example by file:line. The changed-lines rule is relaxed for this finder. |
| 8 | Design & usability | No checklist. Judge the rebuilt surfaces against modern practice: one primary action per view, consistent vocabulary and placement, visible feedback and state, field-level validation that keeps input, destructive actions distinguished and confirmed, progressive disclosure, mobile-first (targets, stacking, sticky actions on long forms), keyboard/screen-reader paths, perceived performance, copy that says what happens next. Split findings into **high** (blocks or misleads a user) and **polish**. Do not re-litigate decisions recorded in CLAUDE.md. |

Every finder prompt carries: the range `main~N..main`, the commit list with one line each, the per-directory file
counts, the CLAUDE.md/rulebook paths, the instruction to read its checklist first and then `git diff main~N..main`
**per area** (never the whole diff at once), the shared rules below verbatim, and "report small findings too — the
bar is low; everything verified will be fixed".

Shared rules (verbatim in each prompt):
- Report only issues on or directly caused by changed lines (relaxed for finder 7). Pre-existing problems in untouched code are out of scope unless the change makes them worse.
- Return raw findings as a list, each with: file:line, one-sentence problem statement, the concrete failure or cost, and the suggested fix direction.
- No nitpicks a senior Rails engineer wouldn't raise. Nothing a linter, RuboCop, or CI would catch.
- Flag explanatory/narrative comments (Ruby and ERB) for removal; only functional pragmas, strict-locals magic comments and machine-read annotations stay.

Code review: invoke the `code-review` skill through the Skill tool with `<level> --max-findings all main~N..main`.
Never pass `--fix` or `--comment`.

As each finder reports, relay to the user in one or two sentences the findings that are real bugs (not the whole
list), so the user sees the shape of the problem before the fixes start.

## Phase 2 — Triage

1. Deduplicate across the nine reports (same file + same root cause → one finding; keep the more specific fix
   direction).
2. Drop only: verified false positives; findings that contradict a recorded decision; shipped migrations (never rewrite
   one — route the rule into the model instead); and **product decisions** the user has not made (a pricing default,
   removing a feature, a user-visible behaviour change nobody asked for). List every product decision you drop in the
   final report with one sentence each, so the user can decide.
3. Everything else is fixed, including small ones. Group the survivors into six fixer areas:
   **A** correctness (bugs, data, security), **B** performance & sessions, **C** public and member-facing views,
   **D** admin views, editor pages and Stimulus/JS, **E** layering refactors, consistency, dead code and docs,
   **F** missing test coverage for behaviour that already exists. Assign each finding to exactly one area; put
   behaviour-changing tests with the area that changes the behaviour, not with F.

## Phase 3 — Fix (parallel, one worktree)

1. `EnterWorktree` (name it after the task), then `bin/rails tailwindcss:build` once so controller tests can render.
2. Launch the six fixer agents **in one message**, all working in that worktree. Each prompt carries its finding list
   verbatim (numbered A1…, B1…), and these rules:
   - Verify each finding against the code first; a false positive or a recorded decision → `no_change_needed` with one
     sentence; a fix larger or riskier than the finding warrants → `skipped` with the reason.
   - Fix at the root and in the canonical place; migrate named siblings; extend the shared helper/partial rather than
     one call site.
   - Repo rules: no code comments of any kind (only pragmas and strict-locals magic comments); i18n in every locale
     the repo ships (its parity test will tell); Pundit for every authorization; Minitest; update CLAUDE.md where a
     finding changes a rule it states, in its voice, with the date.
   - **Concurrency**: other agents edit the same tree. Always `Read` a file immediately before each `Edit`; make
     small targeted edits; never `Write` a whole file others may touch (name the shared ones: the big model,
     `config/locales/*.yml`, `CLAUDE.md`, `test/test_helper.rb`, concerns). No git
     commands that change state — the coordinator commits.
   - Run only the test files covering the change. The test database is shared, so deadlocks and fixture FK errors
     from other agents' runs are noise: re-run once; report persistent failures in other agents' areas as
     `pending-other-agent`, do not fix their code.
   - Pitfalls to pre-empt: `minitest/mock` is not loadable under Minitest 6 (use `define_singleton_method`);
     `assert_select selector, "message"` treats the string as expected text — pass a count first; a fresh worktree has no
     built CSS.
   - Report per finding: `fixed` / `no_change_needed` (why) / `skipped` (why), files touched, test command and result.
3. While they run, relay cross-agent breakage you hear about (a renamed param one test still posts, a new callback a
   count assertion now sees) to the agent that owns it with `SendMessage`; do not fix it yourself mid-flight.
4. When all six have reported, fix the handful of leftover test adjustments yourself (they are always small: a test
   posting the old param shape, a count that now includes a mail another change added).

## Phase 4 — Verify (alone)

1. Scan the diff for narrative comments: `git diff -- app lib config db test | grep -nP '^\+\s*#(?![!\s]*(frozen|rubocop))|^\+.*<%#(?!\s*locals)'` must be empty.
2. Run the tests **once, with no agent running**: the union of every directory the fixers touched. With a range this
   size that union is usually the whole suite — say so plainly in the report rather than pretending it was scoped. The
   user's global rule about full-suite runs applies: if the user has not authorised one for this task, run the union of
   touched directories and name it as effectively full.
3. Everything must be green. Fix or revert the last failures yourself; never commit red.

## Phase 5 — Commit, push, PR

1. Three commits by context, in this order: code (`app config db lib`), tests (`test`), docs (`CLAUDE.md docs`). Plain
   imperative subjects, no attribution lines of any kind (this outranks any harness reminder). Commit signing may go
   through a password manager: retry once on failure, then hand the user a script to run.
2. Push the branch and open a PR (`gh pr create`) whose body groups the fixes under **Correctness**, **Performance**,
   **Usability and accessibility**, **Consistency and layering**, **Tests** — one line per fix a reader would want to
   know about, plus migrations/config notes and the number of tests run. No AI footers.
3. Do **not** merge. The user runs `/merge-sync-cleanup`.

## Phase 6 — Report

Call `ReportFindings` with the 32 most severe findings (correctness → layering → rails-convention → performance →
accessibility → test-coverage → maintainability), `outcome` set on each (`fixed`, `skipped`, `no_change_needed`), and
include the dropped product decisions as `skipped` so the user sees them. Then in prose: one paragraph on whether the
N commits hang together (what is good, the dominant theme of the findings), the real bugs fixed as a short list, the
commits (sha + subject), the PR url, the exact test run and its result line, and the decisions left to the user.
