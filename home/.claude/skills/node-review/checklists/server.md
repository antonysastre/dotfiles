# Server checklist — handlers, domain modules, database, runtime

## 1. Thin handlers, deep modules

A handler does four things: authorize, parse input, make one domain call, respond. Everything else is a finding.

- Business rules, calculations or state decisions in a route, handler, server action or component.
- Several writes composed in the handler — that is one domain operation; give it a domain name and a transaction.
- SQL or ORM queries in handlers where the repo keeps them in a store or data module.
- Repeated auth, parsing or error mapping that belongs in the repo's existing wrapper, guard or middleware.
- Module side effects at import (opening databases, reading env, starting timers) where the repo injects dependencies through a factory.
- Do not invent a service layer, repository interface or class the repo has no pressure for. A plain function in the owning module is usually enough.

## 2. Types

- `any`, non-null `!`, and `as` casts that silence a real mismatch. Parsed JSON, `req.json()`, database rows, env and third-party responses are `unknown` until checked.
- A type declared by hand beside a schema that could infer it.
- The same shape declared separately on server and client where a shared module exists.
- Boolean or optional-field bags that allow impossible states where a discriminated union fits.
- Missing exhaustiveness on a union that grows (a new status silently falling through).

## 3. Design, DRY, naming

- Functions whose honest description needs "and".
- Duplicated business rules, queries, schemas or formatting; check for an existing helper before accepting a new one. Do not abstract code that merely looks similar.
- Dependencies that duplicate the platform: `fetch`, `Bun.*`, `node:crypto`, `Intl`, `URL`, `structuredClone`.
- Names from the business domain, consistent with the repo; not `process`, `handle`, `data`, `manager`, `utils`.
- Dead code, unused exports, commented-out code, TODOs without owner, explanatory comments.

## 4. Boundaries and security

- Every external input validated at the boundary with the repo's validation library: body, query, path params, headers, uploads, webhooks, LLM output, third-party responses.
- Client-controlled fields spread or assigned straight into a write.
- Every mutating and every private route behind the repo's auth guard; cookie-authenticated mutations also behind the same-origin or CSRF check. A new route that skips the usual wrapper chain is the first thing to look for.
- One credential must not open another surface (API token, MCP token, OAuth, session cookie).
- Secrets compared in constant time; never logged, returned, committed or sent to the client bundle.
- Session cookies `HttpOnly`, `SameSite`, `Secure` outside development.
- Responses go through the repo's helper that sets security headers.
- SQL built by string interpolation; shell commands built from input; path traversal from a user-supplied name; server-side fetch of a user-supplied URL.
- HTML built as strings without escaping.
- Body, upload, array and string sizes bounded; file type checked by content, not name.
- Login and other guessable endpoints without a rate limit, when newly added.

## 5. Async, errors, transactions

- Floating promises, missing `await`, `forEach` with an async callback, unhandled rejections.
- `await` inside a `db.transaction` callback in synchronous drivers (`bun:sqlite`, `better-sqlite3`) — the transaction commits before the work finishes.
- Multi-write operations without a transaction; check-then-write races; lost updates where the repo uses a version column.
- Empty or catch-all `catch` that swallows or turns a bug into a 200 or a generic 400. Errors map to the repo's domain errors and status codes.
- Internal error messages or stacks returned to the client.
- Outbound calls without a timeout or abort; retries on non-idempotent work.
- Timers, listeners, streams, file handles and servers never closed.

## 6. Data and deploy

- Never edit a shipped migration; add a new one. Consolidate several unshipped migrations on one branch into one per context.
- Real invariants enforced in the database: `NOT NULL`, foreign keys, unique, check.
- Migrations safe on existing rows and on a populated production volume.
- A schema change without the matching migration.
- New env vars missing from `.env.example`, deploy config and secrets list.
- Files written outside the persistent volume; health endpoint broken; Dockerfile not copying a new source directory.
- Node-only APIs in a Bun app that Bun does not support, or `Bun.*` in code that runs on Node.

## 7. Performance

- Queries in a loop, unbounded selects, filtering or aggregating in JS what SQL should do, missing indexes.
- Synchronous file, crypto or CPU work on a request path.
- Sequential awaits on independent work; unbounded `Promise.all` over user-sized input.
- Whole large files or result sets buffered when they could stream.

## 8. Tests

- Changed behavior has new or updated tests in the repo's runner: happy path, failure path, edge cases, unauthorized and cross-origin requests, validation rejections, migrations.
- Bug fixes get a regression test.
- Tests that mock the thing under test, share state between cases, depend on time or order, or hit the network.
- A repo with no tests is not a finding by itself; name the specific untested scenario that would hurt.
