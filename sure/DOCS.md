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
5. Set `postgres_password` and `redis_password` (the Valkey app's `requirepass`). Adjust `postgres_host`, `postgres_port`, `postgres_user`, `postgres_db`, and `redis_url` if needed.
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
| `redis_url` | `redis://59d2cbac-valkey:6379/1` | Redis URL. Points at the Valkey app by default. |
| `redis_password` | empty | Valkey `requirepass`. Added to `redis_url` automatically. |
| `self_hosted` | `true` | Self-hosted mode. |
| `onboarding_state` | `open` | `open`, `closed`, or `invite_only`. |
| `rails_force_ssl` | `false` | Force SSL; only behind HTTPS. |
| `rails_assume_ssl` | `false` | Assume SSL; only behind a TLS proxy. |
| `app_domain` | optional | Public URL for WebAuthn/OIDC. |
| `openai_access_token` | optional | Enables AI features; incurs API costs. |
| `openai_model` | optional | OpenAI model name. |
| `sidekiq_cron_grace_period_seconds` | `600` | Seconds a missed scheduled job may run late. |

## Redis (Valkey)

Sure needs Redis for caching and background jobs. The [Valkey](../valkey/) app in this repository is the intended pairing:

- It is reachable on the internal network as `59d2cbac-valkey` (the app ID with `_` replaced by `-`) on port `6379`.
- The default `redis_url` already points there: `redis://59d2cbac-valkey:6379/1`.
- Set `redis_password` to Valkey's `requirepass` value. The wrapper adds it to the URL, so you do not have to edit `redis_url`.
- To go through the published host port instead, use `redis://172.30.32.1:6379/1` with the same `redis_password`.

If Sure returns HTTP 500 and the log shows `NOAUTH Authentication required`, the Redis password is missing or wrong.

## Access

Sure does not support ingress: it builds absolute asset and API paths, which break under the changing ingress subpath. Use the **Open Web UI** button on the app page instead. It opens the published host port (container port `3000`); the host port is shown in the app's **Network** settings.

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
- Run this app on your LAN or behind a VPN. It is not hardened for direct exposure to the internet.

### Known scan exceptions

Version `1.0.0` ships with a documented exception list in [`.trivyignore.yaml`](.trivyignore.yaml). Each entry states why the finding is not reachable here and when it expires. The release gate stays fail-closed: when an entry expires, the build fails until it is re-evaluated.

| Finding | Component | Why it is accepted |
| --- | --- | --- |
| `GHSA-v99p-m5vm-fqqc`, `GHSA-jm85-wxjw-3vv5` | `image_processing` 1.14.0 | RCE requires user-controlled operations/option names. Sure calls it with hard-coded transformations; request input cannot reach those code paths. |
| `GHSA-h4fh-g8xf-8255` | `oauth2` 2.0.22 | Credential leak requires a cross-origin redirect from a malicious OAuth provider. The provider is operator-configured (Google). |
| `CVE-2026-142592`, `GHSA-58mf-c3jj-277p` | `rack` 3.2.8 | Multipart-parser CPU exhaustion. LAN/VPN deployment, no untrusted upload surface. |
| `GHSA-g35w-vq7x-8qcv` | `webauthn` 3.4.3 | ReDoS through unauthenticated passkey requests. Passkeys are optional and the app is not internet-exposed. |
| `CVE-2026-144293`, `CVE-2026-144294` | `websocket-driver` 0.9.1 | Memory-exhaustion DoS via crafted frames. Reachable only through ActionCable, which is not exposed to untrusted clients. |
| `CVE-2026-115905`, `CVE-2026-115907`, `CVE-2026-115908`, `CVE-2026-115909` | Rust `zip` 8.6.0 in `selenium-manager` | The binary only downloads browser drivers and never parses untrusted archives at runtime. Fixing it requires upstream to bump `selenium-webdriver`. |

The Ruby gem entries are already fixed on upstream `main` and are removed when the next stable release is adopted (expected end of December 2026). The Selenium entries stay until upstream bumps `selenium-webdriver` past 4.49.0.

Debian findings in the upstream image (openssl, zstd) are **not** listed: the Dockerfile runs `apt-get upgrade`, and CI scans the rebuilt image, where the Debian target reports zero findings.

## Upgrading

Bump the app version in this repository; CI publishes the image. Keep `secret_key_base` unchanged. `db:prepare` applies migrations on start. Back up the database first.

## Troubleshooting

- **App unhealthy:** check `/up`, the app logs, and PostgreSQL/Redis connectivity.
- **Database errors:** verify `postgres_host`, `postgres_port`, `postgres_user`, `postgres_password`, `postgres_db`, and that the user can create the database.
- **Redis errors:** verify `redis_url`, `redis_password`, and that the Valkey app is running.
- **WebAuthn/OIDC:** set `app_domain` and the matching upstream settings.

## License and source

Sure is AGPL-3.0. The upstream license is included in [LICENSE](LICENSE). The corresponding source is:

- Upstream: <https://github.com/we-promise/sure/tree/ca1a2a3471095f197be96c2591e1d89ba0190cfe>
- Wrapper: this repository's `sure/` folder.

The combined image is distributed under the AGPL. The repository's root MIT license does not apply to Sure.
