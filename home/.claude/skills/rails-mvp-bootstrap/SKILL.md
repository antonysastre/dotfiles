---
name: rails-mvp-bootstrap
arguments: input
description: >
  Bootstrap a new Rails 8 MVP from the navet template — clone, rename, boot, plan the domain, then build it one entity at a time.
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
- **Purpose** — one paragraph: what it does, for whom
- **Roles** — who logs in and what separates them
- **Core domain objects** — the 3–6 nouns the app is about
- **MVP scope** — the user stories that must ship
- **Out of scope** — what not to build
- **UI language** — English, Swedish-facing labels, or both
- **Multi-tenant?** — does data scope to an organization/account, or straight to users
- **Deploy target** — domain, server IP, and whether the box already runs the shared Caddy edge (see `references/deploy.md`)

Deploy answers can come later; everything else blocks Phase 3.

Ask the user to attach the **RailsBlocks component markdown library** if they have it. It's the UI source of truth — see `references/design.md`. Without it, say so plainly and hand-roll markup against the same rules.

## Phase 2 — Bootstrap

```bash
git clone git@github.com:thenewconcept/navet.git <app_name>
cd <app_name>
git remote rename origin navet
```

Renaming the remote is what keeps the upgrade path (`git fetch navet && git merge <tag>`) working. Add the app's own `origin` only when the user has a repo for it.

Rename the Ruby module:

```bash
grep -rl "Navet" --include='*.rb' --include='*.erb' --include='*.yml' \
  | xargs sed -i '' 's/Navet/<AppName>/g'
```

Then boot and verify before writing a line of domain code:

```bash
bundle install
bin/rails credentials:edit     # template ships no master.key
bin/rails db:prepare
bundle exec overcommit --install
bin/rails test                 # navet's own suite — must be green
bin/dev
```

Seeded logins are `jane@doe.com` (top-level admin, `admin: true`) and `john@doe.com` (regular user) — both `password`. The `admin` boolean lives on `User` (see Roles).

**What navet already gives you — never rebuild it:**

- Rails 8 built-in auth (sessions, `has_secure_password`, password reset), `User` + `Session`, `Current` attributes, the `Authentication` concern and `AuthenticatedController`
- The app shell: fixed desktop sidebar, sticky topbar, slide-over mobile drawer, cookie-driven dark mode applied pre-paint
- Pundit, Heroicon, Tailwind v4, Importmap/Hotwire, Solid Queue/Cache/Cable
- Production `Dockerfile`, `config/deploy.yml` with both proxy topologies, `.kamal/secrets`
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

Add the CI gate (`bin/ci` + `config/ci.rb`, see `references/deploy.md`), write `CLAUDE.md` and a real `README.md` for the service, then configure `config/deploy.yml` and deploy. Deploy last, once the MVP scope is green.

Before calling anything done: `bin/rails test` and `bin/ci` both pass.

## Rules

- **Don't rebuild the base.** Extend navet's shell, auth and layouts.
- **Don't fork away from navet** without reason — it makes `git merge navet/main` painful later. Note deliberate deviations in `CLAUDE.md`.
- **Nothing speculative.** No abstractions, service objects, or error handling for cases that can't happen. No features that weren't asked for.
- **No code comments.** Naming and structure carry intent. Functional pragmas only (`# frozen_string_literal: true`, rubocop directives, shebangs, schema annotations).
- **Commits:** short, imperative, one logical change. Never mention Claude — no `Co-Authored-By` trailers, no generated-with footers.
