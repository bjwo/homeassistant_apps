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

### Required

| Option | What it does |
| --- | --- |
| `secret_key_base` | Rails secret for sessions and encryption. Generate once with `openssl rand -hex 64`. Never change it after the first start: sessions and encrypted data become unreadable. |
| `postgres_password` | Password for the PostgreSQL user. |
| `redis_password` | Valkey's `requirepass`. The wrapper inserts it into `redis_url`. |

### PostgreSQL

| Option | Default | What it does |
| --- | --- | --- |
| `postgres_host` | `172.30.32.1` | Host name or IP of PostgreSQL. `172.30.32.1` is the Home Assistant host. |
| `postgres_port` | `5432` | PostgreSQL port. |
| `postgres_user` | `postgres` | User Sure connects as. It must be allowed to create `postgres_db`, or the database must already exist. |
| `postgres_db` | `sure_production` | Database name. Created by `rails db:prepare` on first start. |

### Redis

| Option | Default | What it does |
| --- | --- | --- |
| `redis_url` | `redis://59d2cbac-valkey:6379/1` | Redis URL. Points at the Valkey app on the internal network. Use `redis://172.30.32.1:6379/1` to go through the published host port. |
| `redis_password` | empty | Valkey's `requirepass`. Added to the URL automatically; credentials already present in the URL win. |

### Access

| Option | Default | What it does |
| --- | --- | --- |
| `self_hosted` | `true` | Self-hosted behaviour: local accounts, no invitation emails, self-hosting settings page. Keep it on. |
| `rails_force_ssl` | `false` | Redirect every request to HTTPS. Enable only when Sure is served over HTTPS. |
| `rails_assume_ssl` | `false` | Trust `X-Forwarded-Proto` from a TLS-terminating proxy. Enable behind a reverse proxy. |
| `app_domain` | empty | Public host name, without scheme (for example `sure.example.com`). Used for links in emails and for WebAuthn. Optional for LAN-only use. |

### Onboarding

`onboarding_state` controls who may create an account:

| Value | Behaviour |
| --- | --- |
| `open` | Anyone who can reach the app. The first account becomes admin and creates the family. |
| `closed` | No registrations at all. This also blocks invitation links. |
| `invite_only` | Registration needs an invitation. With a default family set under Settings → Self-Hosting, signups join that family without a code; otherwise they need an invitation link or a single-use invite code. |

Set it in **Settings → Self-Hosting**. The app option only seeds the initial value: once you change it in the UI, the value stored in the database wins and the option no longer overrides it.

### Invitations and email

- Create an invitation in **Settings → Profile Info** (email address and role).
- Self-hosted Sure **never sends invitation emails** — copy the link from that page and send it yourself. The link uses the host you were browsing, so use the address the invitee will use.
- Invite codes, for `invite_only` without a default family, are generated under Settings → Self-Hosting.
- Email is optional. It is only used for email-change confirmation, rule notifications, and the PDF-import follow-up. This wrapper does not expose SMTP settings yet, so leave **Require email confirmation** off in Settings → Self-Hosting.

### AI and background jobs

| Option | Default | What it does |
| --- | --- | --- |
| `openai_access_token` | empty | Optional OpenAI API key. Enables AI features and incurs API costs. |
| `openai_model` | empty | Model used for AI features, for example `gpt-4o-mini`. |
| `sidekiq_cron_grace_period_seconds` | `600` | How many seconds a missed scheduled job may still run late. |

## Redis (Valkey)

The [Valkey](../valkey/) app in this repository is the intended pairing. It is reachable on the internal network as `59d2cbac-valkey` (the app ID with `_` replaced by `-`), which is why the default `redis_url` points there.

If Sure returns HTTP 500 and the log shows `NOAUTH Authentication required`, `redis_password` is missing or wrong.

## Web access

Sure does not support ingress: it builds absolute asset and API paths, which break under the changing ingress subpath. Use the **Open Web UI** button on the app page instead. It opens the published host port (container port `3000`); the host port is shown in the app's **Network** settings.

## Background jobs

The app runs two processes in the same container: the Rails web server and a Sidekiq worker. Imports, bank syncs, PDF extraction and scheduled jobs are processed by the worker — without it an import stays pending forever. The worker uses the same PostgreSQL and Redis settings as the web process, and supervisor restarts either process if it exits.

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
- **Import stays pending:** the Sidekiq worker is not running. Check the log for its startup line; supervisor should keep both processes up.
- **WebAuthn/OIDC:** set `app_domain` and the matching upstream settings.

## License and source

Sure is AGPL-3.0. The upstream license is included in [LICENSE](LICENSE). The corresponding source is:

- Upstream: <https://github.com/we-promise/sure/tree/ca1a2a3471095f197be96c2591e1d89ba0190cfe>
- Wrapper: this repository's `sure/` folder.

The combined image is distributed under the AGPL. The repository's root MIT license does not apply to Sure.
