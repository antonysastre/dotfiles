# Conventions

The stack and patterns every North Collective service follows. Self-contained — no other repo needs to be on disk.

## Stack — non-negotiable

- Ruby 3.4 (`.ruby-version`), Rails ~> 8.1
- **SQLite in every environment, including production.** This is deliberate. Never propose Postgres.
- Solid Queue / Solid Cache / Solid Cable, with `SOLID_QUEUE_IN_PUMA: true` in production
- Propshaft + Importmap. **No Node, no package.json, no build step.** Pin new JS with `bin/importmap pin`; never `npm install`.
- Hotwire — Turbo + Stimulus
- Tailwind CSS v4 via `tailwindcss-rails`
- `heroicon` for icons — the helper, never inline SVG
- `pundit` for authorization
- Rails 8 built-in authentication — `bcrypt`, sessions, `Current.user` / `Current.session`. **No Devise.**
- `rails-i18n`, with `config.i18n.available_locales = [ :sv, :en ]` and Swedish as the default
- `kamal`, `thruster`, `bootsnap`
- Resend for mail. 46elks for SMS, only in an app that sends SMS.
- Dev/test: `letter_opener`, `debug`, `brakeman`, `bundler-audit`, `rubocop-rails-omakase`, `rails-controller-testing`, `web-console`, `htmlbeautifier`, `overcommit`
- **Minitest.** Not RSpec. No system tests (`config.generators.system_tests = nil`).

## Authentication

Session-based, from `navet`:

- `Current.session` / `Current.user` via `CurrentAttributes`
- Sessions capture `user_agent` and `ip_address`
- The `Authentication` concern provides `authenticated?`, `authenticate`, `start_new_session_for`, `terminate_session`, and restores the pre-login URL after sign-in
- `AuthenticatedController` is the parent for signed-in screens. Public ones use `layout "public"` in the app shape and inherit `PublicController` in the tool shape
- Password reset tokens come from `generates_token_for :password_reset`, salted with `password_salt` so a token dies when the password changes

## Authorization

Pundit policies only.

- Every policy inherits `ApplicationPolicy`
- Always `policy(@resource).action?` — **never** an inline `current_user.admin?` in a controller or view
- Scope collections through policy scopes, not ad-hoc `where` clauses

## Roles

Model roles as **associations, not a `role` column and not STI**. Only a genuinely binary flag (`admin`) belongs as a boolean column.

```ruby
def trainer? = trainer.present?
def client?  = client.present?
def manager? = admin? || trainer?
```

Seed the same cast in every app, all surnamed Doe, with the password given under Seeds in the app's `CLAUDE.md`:
`jane@doe.com` is the super admin and holds every top-level role, `john@doe.com` is the regular
user, and `mia@doe.com` is the client or other outside party once the domain has one. More people
keep the pattern (`jim@`, `jonna@`, `jake@doe.com`). `doe.call("Mia")` in `db/seeds.rb` adds one.
The seeds abort in production and end by printing who to sign in as.

A user can hold several roles at once. Guard controllers with small concerns (`ManagerRequired`, `TrainerRequired`) rather than branching on a role string.

## Multi-tenancy

When data scopes to an organization or account:

- The active tenant lives on the **session**, not the URL — a `current_organization_id` column on `sessions`, surfaced as `Current.organization`
- Set it on login (first membership) and via an explicit switch action
- Add an `OrganizationScopedController` that requires `Current.organization` and redirects to the picker when absent
- **Every domain query goes through the tenant.** `current_organization.todos.find(id)`, never `Todo.find(id)`
- Routes stay top-level — `/projects/:id`, not `/organizations/:id/projects/:id`

## Controllers & routes

- Fat models, thin controllers. Business logic lives in models and concerns; reach for `app/services/` only when a controller action outgrows a few lines.
- RESTful and resourceful. A new controller beats a non-REST action on an existing one.
- Routes top-level and shallow.
- Server-side first: Turbo Frames and Turbo Streams before any JavaScript.

## Strings & i18n

- All UI text via `t(".key")`
- `sv.yml` and `en.yml` carry the same keys, laid out like the controller path; `test/i18n_test.rb` checks this
- Keys are English, whatever the interface language

## JavaScript

- Stimulus controllers in `app/javascript/controllers/`
- **No `<script>` tags in views**, ever
- No inline event handlers

## Testing

- Minitest, fixtures, and the `sign_in_as` integration helper from `test_helper.rb`
- Cover: model validations and invariants, every Pundit policy, and an integration test per user-facing flow
- Freeze time with `travel_to` or a per-file `with_fixed_time` helper for anything time-dependent — and make the frozen day match what recurring/weekday logic expects
- While working, run only the tests for the files you touched. `bin/ci` is the merge gate; it also runs on GitHub

## Code style

- RuboCop omakase, auto-fixed pre-commit by Overcommit
- **No explanatory comments.** Names and structure carry intent. Keep only functional pragmas: `# frozen_string_literal: true`, `# rubocop:...`, shebangs, schema/codegen annotations.
- Fail fast — raise on impossible states rather than returning nil or rescuing silently
- Validate at system boundaries (user input, external APIs); trust internal code
