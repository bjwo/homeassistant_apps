# Sure — Home Assistant app

[Sure](https://github.com/we-promise/sure) is a self-hosted personal finance app. This app wraps the official `ghcr.io/we-promise/sure:stable` image.

> This is an unofficial wrapper, not affiliated with the Sure project. Sure and its logo belong to the Sure project.

- Upstream: <https://github.com/we-promise/sure>
- Pinned image: `ghcr.io/we-promise/sure:stable@sha256:028986bfc868cd3d3ba58a82b85aa741700ecf7d3a1da29e2592f3278c533913`
- Upstream version: `2026.11.30`, commit `ca1a2a3471095f197be96c2591e1d89ba0190cfe`
- License: AGPL-3.0 — see [LICENSE](LICENSE)
- App image: `ghcr.io/bjwo/sure`
- Exact pin record: [UPSTREAM.md](UPSTREAM.md)

## Prerequisites

Sure needs PostgreSQL and Redis. They are **not** bundled in this app.

- **PostgreSQL 18** (the upstream compose uses `postgres:18`). The configured user must be able to create the database, or you create `sure_production` in advance.
- **Redis 7+**.

The upstream add-on recommends community PostgreSQL and Redis apps. Those are additional trust boundaries: review their repositories, or run your own. Then configure this app with the host/port, user, password, database, and Redis URL.

## Installation

1. Add `https://github.com/bjwo/homeassistant_apps` as a repository.
2. Install and start PostgreSQL and Redis; set strong passwords.
3. Install **Sure**.
4. Set `secret_key_base` to the output of `openssl rand -hex 64`. Keep it stable across upgrades.
5. Set `postgres_password`, and adjust `postgres_host`, `postgres_port`, `postgres_user`, `postgres_db`, and `redis_url` if needed.
6. Start the app and open `http://<home-assistant-host>:3000`.

The first start runs `rails db:prepare`, which creates the database if the PostgreSQL user has permission and applies migrations.

## Options

| Option | Default | Description |
| --- | --- | --- |
| `secret_key_base` | required | Rails secret. Generate with `openssl rand -hex 64`; do not change it after first start. |
| `postgres_host` | `172.30.32.1` | PostgreSQL host. |
| `postgres_port` | `5432` | PostgreSQL port. |
| `postgres_user` | `postgres` | PostgreSQL user. |
| `postgres_password` | required | PostgreSQL password. |
| `postgres_db` | `sure_production` | Database name; created by `db:prepare` if permitted. |
| `redis_url` | `redis://172.30.32.1:6379/1` | Redis URL, including a password if set. |
| `self_hosted` | `true` | Self-hosted mode. |
| `onboarding_state` | `open` | `open`, `closed`, or `invite_only`. |
| `rails_force_ssl` | `false` | Force SSL; only behind HTTPS. |
| `rails_assume_ssl` | `false` | Assume SSL; only behind a TLS proxy. |
| `app_domain` | optional | Public URL for WebAuthn/OIDC. |
| `openai_access_token` | optional | Enables AI features; incurs API costs. |
| `openai_model` | optional | OpenAI model name. |
| `sidekiq_cron_grace_period_seconds` | `600` | Seconds a missed scheduled job may run late. |

## Data and backups

- `/data/storage` — Active Storage files. The app's HA backup is `cold` and includes `/data`.
- **PostgreSQL** — the main database. It is external, so it is **not** included in the app's HA backup. Back it up separately, for example with `pg_dump`.
- **Redis** — cache/queue; no durable data needed.

Back up both `/data/storage` and the PostgreSQL database before upgrading.

## Security

- Upstream image pinned by digest; Renovate proposes updates after a three-day cooldown.
- CI builds `ghcr.io/bjwo/sure` for `amd64`/`aarch64`, scans it with Trivy (`vuln,secret`) before publishing, and signs/attests the image and SBOM.
- The app process runs as UID 1000 via `gosu`; the entrypoint runs as root only long enough to prepare `/data` and drop privileges.
- No `host_network`, `privileged` capabilities, `docker_api`, or `host_pid`.
- AppArmor profile in complain mode. After first start, check the host audit log, then remove `complain` to enforce it.
- PostgreSQL and Redis are external trust boundaries; keep them patched and network-restricted.

## Upgrading

Bump the app version in this repository; CI publishes the image. Keep `secret_key_base` unchanged. `db:prepare` applies migrations on start. Back up the database first.

## Troubleshooting

- **App unhealthy:** check `/up`, the app logs, and PostgreSQL/Redis connectivity.
- **Database errors:** verify `postgres_host`, `postgres_port`, `postgres_user`, `postgres_password`, `postgres_db`, and that the user can create the database.
- **Redis errors:** verify `redis_url` and any password.
- **WebAuthn/OIDC:** set `app_domain` and the matching upstream settings.

## License and source

Sure is AGPL-3.0. The upstream license is included in [LICENSE](LICENSE). The corresponding source is:

- Upstream: <https://github.com/we-promise/sure/tree/ca1a2a3471095f197be96c2591e1d89ba0190cfe>
- Wrapper: this repository's `sure/` folder.

The combined image is distributed under the AGPL. The repository's root MIT license does not apply to Sure.
