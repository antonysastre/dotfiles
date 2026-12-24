# Deploy & CI

The app's own `docs/DEPLOY.md` is the guide. Read it before any deploy work; this file only covers what a new app needs from you and from the user.

## What ships

- `config/deploy.yml`: what staging and production share. It requires a destination, so every Kamal command takes `-d staging` or `-d production`.
- `config/deploy.<env>.yml`: server, host, `APP_HOST` and storage volume. `bin/navet-launch` writes it; it doesn't exist before the first launch.
- `.kamal/secrets-common`: references only, never values. It names a 1Password vault of the app's own, `<App> deploy`.
- `.github/workflows/ci.yml`: runs `bin/ci` on the self-hosted runner. A push to `main` then deploys staging and a `v*` tag deploys production, once that environment has been launched.

## First launch

The user runs this in a terminal, because it asks for keys and changes the server, 1Password and GitHub:

```bash
bin/navet-launch staging --host staging.example.se --server 203.0.113.10
```

You can run it with `--dry-run`, which changes nothing. Before handing it over, check that:

- the tree is clean, on `main`
- `config/master.key` exists: the template ships none, so `bin/rails credentials:edit` once
- the user has a hostname, a server that meets "Servers" in `docs/DEPLOY.md`, and the app's `origin` on GitHub (CI needs it; keep the repo private)
- the user has a Docker Hub token and a Resend key ready; the script asks for both

It creates the vault, the app's SSH key and a CI token that reads only that vault, prints the DNS record to add, and can be run again. Afterwards commit `config/deploy.<env>.yml`.

Never point an app at a shared vault, and never tag a release unasked: a `v*` tag deploys production.

## SMS

An app that sends SMS uses 46elks. Add `ELKS_API_USERNAME` and `ELKS_API_PASSWORD` to `.kamal/secrets-common` and to `env.secret` in `config/deploy.yml`, and ask the user to add the values to `Secrets` in the app's vault. Lines added before the first launch are asked for by `bin/navet-launch`.

## Worth preserving

- The `proxy.run` values configure the kamal-proxy every app on the server shares. A deploy with different ones reconfigures it for all of them.
- The storage volume holds the SQLite databases and the uploads. Only `docker volume rm` clears it, and no backups are set up.
- In the `Dockerfile`, `tailwindcss:build` runs in its own `RUN` layer before `assets:precompile`. Combined, `tailwind.css` can end up on disk but out of the Propshaft manifest.
- `bin/docker-entrypoint` runs `db:migrate`, not `db:prepare`, so production is never seeded with demo data.
- `bin/dev` deletes `public/assets` on every boot. A precompiled bundle in a dev checkout makes Propshaft hide any newer file.
