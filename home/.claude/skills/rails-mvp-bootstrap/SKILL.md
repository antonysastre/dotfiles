---
name: rails-mvp-bootstrap
arguments: input
description: >
  Bootstrap a new Rails 8 MVP from the navet template — create, rename, boot, plan the domain, then build it one entity at a time.
  Use when the user wants to start a new Rails app, service, or MVP; mentions kickstarting, scaffolding, or spinning up a new project;
  or invokes /rails-mvp-bootstrap. Carries the North Collective stack (Rails 8.1, SQLite, Hotwire, Tailwind v4, Pundit, Importmap,
  Kamal) and its conventions, so it needs no other repo checked out.
---

# Rails MVP Bootstrap

Start a new service from `navet`, the North Collective Rails 8 template, and build its MVP.

`$input` is the app's purpose in the user's words. It may be a single line ("a booking app for padel courts") or a full brief. Treat it as the seed for Phase 1, never as the complete spec.

This skill is self-contained — everything it needs is here or in `references/`. Do not go looking for other apps on disk to copy from.

## Phase 1 — Brief

Before touching the filesystem, get these answered. Ask them as one batch; infer what you safely can from `$input` and confirm rather than interrogate.

- **Name** — snake_case app name (also the Kamal service and image name) and its CamelCase Ruby module
- **Shape** — `app` (landing page, sign-in, sidebar shell; users have accounts) or `tool` (the tool opens at `/`, no account needed, access by token links, sign-in for admins only). Suggest `tool` for one-job utilities
- **Purpose** — one paragraph: what it does, for whom
- **Roles** — who logs in and what separates them
- **Core domain objects** — the 3–6 nouns the app is about
- **MVP scope** — the user stories that must ship
- **Out of scope** — what not to build
- **UI language** — Swedish (the default), English, or both
- **Multi-tenant?** — does data scope to an organization/account, or straight to users
- **Deploy target** — hostname and server for staging and production (see `references/deploy.md`)

Deploy answers can come later; everything else blocks Phase 3.

UI components come from the `rails-blocks` CLI; see `references/design.md`.

## Phase 2 — Bootstrap

```bash
~/Projects/_tools/navet/bin/navet-new <folder> <app_name> --shape <app|tool> [--port 3000]
cd <folder>/<app_name>
```

`bin/navet-new` copies navet's latest release tag into `<folder>/<app_name>` (`<folder>` is usually `~/Projects`), renames the module, Kamal service, image and 1Password vault, sets `config.x.shape` and the port, drops the template-only files, writes `.navet` (the release it came from) and starts a **new git repository** with one bootstrap commit: no navet history, no navet remote. It runs `bin/setup --skip-server` and installs and signs the Overcommit hooks. The target folder may already exist with only a `PLAN.md` in it; never delete the user's folder to make room. If the navet checkout is missing, clone it to `~/Projects/_tools/navet` first. Add the app's own `origin` only when the user has a repo for it. Template updates later come through `bin/navet-update` in the app. In the `tool` shape, follow the Shape rules in the app's CLAUDE.md: public pages inherit `PublicController`, records are found by token, public writes are bot-protected and rate-limited.

Then verify before writing a line of domain code:

```bash
bin/rails test                 # navet's own suite — must be green
bin/dev                        # -p PORT picks another port
```

Seeded logins are `jane@doe.com` (super admin, `admin: true`) and `john@doe.com` (regular user); the password is under Seeds in the app's `CLAUDE.md`. Add `mia@doe.com` when the domain has a client or other outside party; the rules are there too. The `admin` boolean lives on `User` (see Roles).

**What navet already gives you — never rebuild it:**

- Rails 8 built-in auth (sessions, `has_secure_password`, password reset), `User` + `Session`, `Current` attributes, the `Authentication` concern and `AuthenticatedController`
- The app shell: fixed desktop sidebar, sticky topbar, slide-over mobile drawer, cookie-driven dark mode applied pre-paint
- Pundit, Heroicon, Rails Blocks components, Tailwind v4 with light and dark colour tokens, Importmap/Hotwire, Solid Queue/Cache/Cable
- Deploys: `Dockerfile`, `config/deploy.yml`, `bin/navet-launch`, the CI and deploy workflow, and `docs/DEPLOY.md`
- Mail through Resend in production (`RESEND_API_KEY`), `letter_opener` in development
- Minitest suite with a `sign_in_as` integration helper, plus fixtures
- RuboCop omakase + Overcommit pre-commit autofix

If a task seems to need auth, a layout, or a deploy file, you are almost certainly meant to *extend* what's there.

## Phase 3 — Plan

Write `docs/PLAN.md` and **stop for approval before any code**. Use plan mode. Cover:

- What the service does, in one paragraph
- Entities, their fields, and what each represents
- Relationships
- Key flows — who does what, and which state transitions result
- Authorization rules, per role
- Constraints and invariants (the things that must never be true)
- Out of scope for v1

This file is the living spec. Re-read and update it between entities; don't let it drift from the code.

## Phase 4 — Build

One entity at a time, end to end. Resist scaffolding everything at once — quality drops fast.

Per entity: **migration → model + tests → Pundit policy + tests → controller → views → i18n keys → commit.**

Each step leaves the suite green. Between entities, re-read `docs/PLAN.md` and revise what remains.

Apply `references/conventions.md` throughout, and `references/design.md` for every view.

## Phase 5 — Ship

Fill in the Project section of `CLAUDE.md` and write a real `README.md` for the service. Once the MVP scope is green, prepare the first launch as `references/deploy.md` describes and give the user the `bin/navet-launch staging` command to run. Production follows the same way once staging has been checked.

Tell the user which keys the app needs: `RESEND_API_KEY` always, the 46elks keys only if it sends SMS. `bin/navet-launch` asks for them and stores them in the app's 1Password vault. Never invent or commit a key.

Follow the branching, pull-request and testing rules in the app's `CLAUDE.md`. `bin/ci` must pass before merging.

## Rules

- **Don't rebuild the base.** Extend navet's shell, auth and layouts.
- **Don't fork away from navet** without reason — it makes applying navet releases with `bin/navet-update` conflict later. Note deliberate deviations under **Deviations** in `CLAUDE.md`.
- **Nothing speculative.** No abstractions, service objects, or error handling for cases that can't happen. No features that weren't asked for.
- **No code comments.** Naming and structure carry intent. Functional pragmas only (`# frozen_string_literal: true`, rubocop directives, shebangs, schema annotations).
- **Commits:** short, imperative, one logical change. Never mention Claude — no `Co-Authored-By` trailers, no generated-with footers.
