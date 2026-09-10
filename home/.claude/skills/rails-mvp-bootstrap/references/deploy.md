# Deploy & CI

navet ships the `Dockerfile`, `config/deploy.yml` and `.kamal/secrets`. This is what to change and why.

## config/deploy.yml

Replace `navet` with the service name in three places — `service`, `image`, and the `navet_storage` volume — then set `servers.web.hosts` and the proxy `host`.

### Proxy topology — pick one

**Topology A (default, uncommented).** kamal-proxy terminates TLS itself. Correct when the app owns the box.

```yaml
proxy:
  ssl: true
  host: app.example.se
  run:
    log_max_size: 100m
```

**Topology B (commented in the file).** The box already runs a host-level Caddy edge that owns public 80/443 — it does on-demand TLS and forwards every host to the shared kamal-proxy on loopback.

```yaml
proxy:
  ssl: false
  host: app.example.se
  run:
    log_max_size: 100m
    http_port: 8080
    https_port: 8443
    bind_ips:
      - 127.0.0.1
```

**The trap:** those `run:` keys configure the *shared* proxy on that host, not this app's. Every app on the box must set identical values — a deploy with different ones silently reconfigures the proxy for all of them. If the user is deploying alongside existing apps, confirm the values match before shipping.

### The rest

- `volumes: ["<app>_storage:/rails/storage"]` — a Docker named volume holding both the SQLite databases and Active Storage blobs, since both live under `/rails/storage`. It survives rebuilds and `kamal deploy`; only `docker volume rm` clears it.
- `asset_path: /rails/public/assets` — bridges fingerprinted assets between versions so in-flight requests don't 404 mid-rollout.
- `builder.arch: amd64`
- `env.clear`: `SOLID_QUEUE_IN_PUMA: true`, `STORAGE_PATH: /rails/storage`
- Aliases: `console`, `shell`, `logs`, `dbc`, `migrate`

## Secrets

`.kamal/secrets` is committed, so it holds **references only** — never raw credentials. Point the 1Password `--from` at this service's item. The template ships no `config/master.key`, so run `bin/rails credentials:edit` once, then either store `RAILS_MASTER_KEY` in 1Password or uncomment the local fallback.

`ssh.keys_only: true` plus `key_data: [SSH_DEPLOY_KEY]` makes net-ssh use exactly one key, so a loaded agent can't trip the server's `MaxAuthTries`.

## Dockerfile

Multi-stage, non-root `rails` user (uid 1000), jemalloc preloaded, Thruster in front of Puma. Two details worth preserving:

- `tailwindcss:build` runs in its **own** `RUN` layer, before `assets:precompile`. Combined, a QEMU/buildkit ordering issue leaves `tailwind.css` on disk but out of the Propshaft manifest.
- `bin/docker-entrypoint` runs `db:migrate`, **not** `db:prepare` — a fresh production database must never be auto-seeded, since `db/seeds.rb` is a development convenience and often destructive.

## First deploy

```bash
kamal setup       # first time
kamal deploy      # thereafter
kamal console     # plus shell, logs, dbc, migrate
```

## CI gate

Add `bin/ci` and `config/ci.rb` — navet doesn't ship them:

```ruby
# config/ci.rb
CI.run do
  step "Setup", "bin/setup --skip-server"
  step "Style: Ruby", "bin/rubocop"
  step "Security: Gem audit", "bin/bundler-audit"
  step "Security: Importmap vulnerability audit", "bin/importmap audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
end
```

```ruby
#!/usr/bin/env ruby
# bin/ci
require_relative "../config/boot"
require "active_support/continuous_integration"

CI = ActiveSupport::ContinuousIntegration
require_relative "../config/ci.rb"
```

## Development gotcha

`bin/dev` deletes `public/assets` on every boot. A precompiled bundle makes Propshaft serve a frozen manifest even in development, silently hiding any file newer than the bundle. Never leave one in a dev checkout.
