---
name: website-review
description: >
  Heavyweight multi-agent review of websites on the North Collective web stack (Bun, Astro, Tailwind v4, optional React islands) for web praxis and design quality: static-first Astro conventions, pragmatic JS/TS, HTML5 semantics, WCAG 2.2 AA accessibility, mobile compatibility, design-token discipline, UX and conversion optimization, SEO, and performance.
  Use whenever the user asks to review, audit, QA, or improve a website, landing page, Astro components, pages, layouts, styles, or client scripts — or asks whether an implementation follows web best practices, wants a design/conversion pass, or wants a quality pass before launch or merge.
  Also trigger on mentions of buried CTAs, weak conversion, hardcoded copy, raw hex colors, unnecessary framework islands, missing alt text, contrast issues, layout shift, slow LCP, or messy client scripts, and when the user pastes Astro, HTML, or frontend JS/TS code asking for feedback.
---

# Website Review

A structured, multi-pass review of Astro/frontend code modeled on /rails-review: scope the change, fan out independent finder agents, adversarially verify every finding, report only what survives. This is a review — flag, don't fix. Never modify code unless the user explicitly asks you to apply fixes afterwards.

## Arguments

The skill input may contain an effort level, review targets, or both, in any order (e.g. `/website-review medium`, `/website-review light src/pages/index.astro`, `/website-review 42`):

- **Effort level** — one of `light`, `medium`, `high`. When given, it overrides the size heuristic in Phase 2. When absent, pick the level from the heuristic.
- **Targets** — file paths, directories, a PR number, or pasted code. Anything that isn't an effort keyword is a target for Phase 1.

## Phase 1 — Scope

Determine what to review, in this order of precedence:

1. Explicit input: files, directories, a PR number, or pasted code named by the user.
2. Otherwise the pending change: staged + unstaged work plus commits on the branch, diffed against the merge-base with the default branch (`git diff $(git merge-base HEAD origin/main)` covers all three).
3. If the working tree and branch are clean and nothing was named, ask what to review. If the user asks for a whole-site review, the scope is all of `src/`, `astro.config.mjs`, and `public/` — the changed-lines-only rule below is lifted for that case.

Collect context once, here, so finders don't repeat it:

- The changed-file list, split into **code files** (`.astro` frontmatter, `.ts`, `.js`, `.tsx`/`.jsx`), **markup files** (`.astro` templates, `.html`), and **style files** (`src/styles/global.css` and other CSS).
- Repo conventions: root `CLAUDE.md`/`AGENTS.md` and any in directories containing changed files (paths only; finders read them).
- The site's design tokens: the `@theme` block in `src/styles/global.css` (path only; finders read it to judge token consistency).
- The site's stated purpose and primary conversion goal, from `src/data/site.ts` and the README — finders judging UX/conversion need to know what the site is trying to make visitors do.
- A 3–5 sentence summary of what the change does, from the diff and commit messages.

## Phase 2 — Choose depth

Use the effort level from the arguments if one was given; otherwise pick by size:

- **Light** (default for ≤ 2 files or ≤ ~80 changed lines): skip subagents and tool runs. Review inline yourself against the applicable checklists in `checklists/`, then go straight to Phase 4 verification (self-verify each finding against the false-positive list) and Phase 5.
- **Medium** (default for anything larger, or when the user says thorough/audit): run Phase 3 with parallel finder agents, Phase 4 with skeptic agents, and Phase 4b tool verification (`bun run build` + `bunx astro check`).
- **High** (only when explicitly requested via `high`): replace Phases 3–4 with the Workflow orchestration below — this skill instructing the call is the required opt-in. Warn briefly that it spawns many agents before launching. Phase 4b additionally runs axe against the preview server.

### High mode

Author a Workflow script (inline via `script`) that implements find → verify with these properties, passing the scope context from Phase 1 in the finder prompts:

- **Finders**: the same six dimensions as Phase 3, each as an `agent()` call with a findings `schema`, told to read its checklist file and given the shared rules verbatim. Add a seventh finder with no checklist: an open-ended senior-frontend-reviewer pass over the whole diff.
- **Loop-until-dry**: after the first round, re-run the finder pool with the list of already-found issues excluded, until a round yields nothing new (2 dry rounds max, keyed on a `seen` set of file+line+claim — dedup against `seen`, not against confirmed).
- **Verification**: for each fresh finding, 3 parallel skeptic agents with distinct lenses — correctness (is the claim technically true in this code?), materiality (would a senior frontend engineer or designer raise it?), and scope (is it on changed lines and not intentional?). Each returns the 0–100 score from Phase 4; a finding survives if ≥ 2 lenses score ≥ 75.
- **Return** the surviving findings with their verdicts (all-three-agree with code evidence → CONFIRMED, otherwise PLAUSIBLE), then continue to Phase 4b and Phase 5 as normal.

## Phase 3 — Parallel finders

Launch the applicable finders concurrently (one Agent call per dimension, all in one message). Skip markup/style finders when no markup or style files changed; skip code finders when only markup changed; skip dimension 2's React section when no `.tsx`/`.jsx` files exist. Every finder prompt must include: the file list, the CLAUDE.md/AGENTS.md paths, the design-token path, the site purpose and conversion goal, the change summary, an instruction to read its checklist file from this skill's directory, and the shared rules below.

| # | Dimension | Checklist | Scope |
|---|-----------|-----------|-------|
| 1 | Astro praxis — static-first (islands only when the interaction demands one), component/props contracts, copy in `src/data/site.ts` not components, `<Image>` usage, content collections, config correctness | `checklists/code.md` §1 | code |
| 2 | JS/TS quality — pragmatic programming: naming, SRP, DRY, dead code, progressive enhancement, listener/observer hygiene, no narrative comments; React island praxis when `.tsx`/`.jsx` present | `checklists/code.md` §2–3 | code |
| 3 | Semantics & accessibility — landmarks, headings, keyboard, contrast, forms, alt text, reduced motion (WCAG 2.2 AA) | `checklists/markup.md` §1–3 | markup |
| 4 | Mobile & forms — 320px reflow, touch targets, input types/autocomplete, viewport units, safe areas | `checklists/markup.md` §4–5 | markup |
| 5 | Design & conversion — token discipline against `@theme`, visual hierarchy, CTA placement and copy, trust signals, form friction, scannability | `checklists/experience.md` §1–3 | markup + style |
| 6 | SEO & performance — per-page metadata, canonicals, JSON-LD, sitemap/robots, LCP/lazy strategy, `widths`/`sizes`, JS payload, fonts, third-party scripts | `checklists/experience.md` §4–5 | code + markup |

Shared rules for every finder (include verbatim in each prompt):

- Report only issues on or directly caused by changed lines (unless the scope is whole-site). Pre-existing problems in untouched code are out of scope unless the change makes them worse.
- Return raw findings as a list, each with: file:line, one-sentence problem statement, the concrete failure or cost (which WCAG criterion, which Lighthouse metric, which visitor behavior), and the suggested fix direction.
- No nitpicks a senior frontend engineer or designer wouldn't raise. Nothing a linter, `astro check`, or CI would catch.
- Conversion and design findings must trace to the site's stated goal or a checklist item — "I would have designed it differently" is not a finding.
- Flag explanatory/narrative comments (JS, CSS, and HTML/Astro template comments) for removal; only functional pragmas, directives, and machine-read annotations stay.

## Phase 4 — Adversarial verification

Deduplicate findings across finders (same file+line+claim → one finding). Then verify each one — in Medium mode with a parallel skeptic agent per finding; in Light mode by re-examining the code yourself. The skeptic's job is to REFUTE: read the actual code and surrounding context, then score confidence 0–100:

- **0** — false positive; doesn't survive light scrutiny, or is pre-existing.
- **25** — might be real, could not be verified against the code.
- **50** — verified real, but minor or rare in practice.
- **75** — double-checked, very likely hit in practice; the current approach is insufficient, or a CLAUDE.md/AGENTS.md rule explicitly calls it out.
- **100** — certain, confirmed against the code, will happen frequently.

Drop everything below **75**. Known false-positive patterns to reject: intentional behavior related to the broader change; issues on unmodified lines; style opinions not backed by a checklist item or CLAUDE.md; linter/typechecker territory; "add tests/docs" boilerplate without a concrete missed scenario; design opinions with no checklist backing; accessibility claims WCAG 2.2 AA does not actually require; conversion tips untethered from the site's stated goal or CTA.

Score ≥ 75 with direct code evidence → verdict CONFIRMED; ≥ 75 on strong reasoning without full confirmation → PLAUSIBLE.

## Phase 4b — Tool verification (Medium and High)

Run from the site root:

```bash
bun run build
bunx astro check
```

In High mode, also run axe against the built site:

```bash
bun run preview &
bunx @axe-core/cli http://localhost:4321 --exit
```

(kill the preview server afterwards). Offer a Lighthouse pass if the user wants measured scores.

Every tool failure becomes a CONFIRMED finding with the tool output as evidence. Tool passes don't erase code-level findings — axe catching nothing does not mean the contrast finding from Phase 3 is wrong.

## Phase 5 — Report

Report surviving findings with the **ReportFindings** tool, ranked most-severe first, using this severity order:

1. correctness / security (broken build, XSS via `set:html`, leaked secrets, broken links/forms)
2. accessibility (WCAG 2.2 AA violations)
3. seo (missing/duplicate metadata, canonical errors, broken structured data)
4. conversion-ux (buried or weak CTA, form friction, unclear hierarchy, missing trust signals)
5. performance (LCP strategy, JS payload, image handling, layout shift)
6. astro-praxis (unnecessary islands, hardcoded copy, token violations, wrong component boundaries)
7. naming / maintainability

Use those slugs as `category`, set `verdict` from Phase 4, and make each `failure_scenario` a concrete visitor/state → wrong outcome chain ("keyboard user tabs to the menu → focus ring invisible against the dark header → can't find their position"). Empty array if nothing survived. Do not repeat the findings as prose; after the tool call, give a one-paragraph overall assessment of the change (what it does well, dominant theme of the findings) and the Phase 4b tool results when they ran. If ReportFindings is unavailable, fall back to a markdown list grouped by the same severity order with file:line, problem, and concrete fix for each.
