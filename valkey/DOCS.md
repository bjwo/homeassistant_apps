# Valkey — Home Assistant app

[Valkey](https://valkey.io/) is an open-source, Redis-compatible in-memory key/value store. This app wraps the official `valkey/valkey` image.

> This is an unofficial wrapper, not affiliated with the Valkey project. Valkey and its logo belong to the Valkey project.

- Upstream: <https://github.com/valkey-io/valkey>
- Pinned image: `valkey/valkey:9.2.2-alpine@sha256:ae04a5023e8dcdcf6aee74542ca38e1e55769bad888e7b2fb99c232b6a63b21a`
- Upstream version: `9.2.2`, commit `c949477343c6fcdd984530d905f8b73f35951da8`
- License: BSD-3-Clause — see [LICENSE](LICENSE)
- App image: `ghcr.io/bjwo/valkey`
- Exact pin record: [UPSTREAM.md](UPSTREAM.md)

## Prerequisites

None. The app is self-contained; data lives in the app's `/data` folder.

## Installation

1. Add `https://github.com/bjwo/homeassistant_apps` as a repository.
2. Install **Valkey**.
3. Set `requirepass` to a strong password, for example `openssl rand -hex 32`.
4. Start the app.

The app listens on port `6379`. If that port is already used on your host, change the host port in the app's **Network** settings.

## Connecting

| From | Address |
| --- | --- |
| Home Assistant Core / host | `localhost:6379` or `<home-assistant-ip>:6379` |
| Another app on the internal network | `valkey:6379` |

Authenticate with the `requirepass` value, for example:

```sh
valkey-cli -h localhost -p 6379 -a '<password>' ping
```

## Options

| Option | Default | Description |
| --- | --- | --- |
| `requirepass` | required | Password clients must authenticate with. |
| `maxmemory` | `0` | Memory limit (`256mb`, `1gb`, …). `0` means unlimited. |
| `maxmemory_policy` | `noeviction` | Eviction policy when the limit is reached. |
| `appendonly` | `true` | Write every change to the append-only file. |
| `save` | `3600 1 300 100 60 10000` | Snapshot save points. Empty disables snapshots. |
| `loglevel` | `notice` | `debug`, `verbose`, `notice`, or `warning`. |
| `databases` | `16` | Number of logical databases. |

## Data and backups

- `/data/valkey.conf` — generated configuration. Do not edit; it is rewritten on start.
- `/data/dump.rdb` — snapshot, if `save` is set.
- `/data/appendonlydir/` — append-only files, if `appendonly` is enabled.

The app backup is `cold`: the container is stopped for the backup, so `/data` is consistent. Back up before upgrading.

## Security

- Upstream image pinned by digest; Renovate proposes updates after a three-day cooldown.
- CI builds `ghcr.io/bjwo/valkey` for `amd64`/`aarch64`, scans it with Trivy (`vuln,secret`) on every build, and signs/attests the image and SBOM.
- A password is mandatory; the app refuses to start without `requirepass`.
- The server process runs as the unprivileged `valkey` user; the wrapper only writes the config and hands over to the upstream entrypoint.
- No `host_network`, `privileged` capabilities, `docker_api`, or `host_pid`.
- AppArmor profile in complain mode. After first start, check the host audit log, then remove `complain` to enforce it.
- Do not publish port `6379` to the internet. Use it on your LAN or through a VPN.

### Known scan exceptions

Temporary architecture-scoped exceptions are listed in [`.trivyignore.yaml`](.trivyignore.yaml). Each entry states why the finding is not reachable and when it expires; the release gate stays fail-closed.

| Finding | Component | Why it is accepted |
| --- | --- | --- |
| `CVE-2026-124747` | BusyBox `wget` 1.38.0-r9 (`aarch64` only) | Alpine has not yet published the fixed aarch64 package. The image never uses BusyBox wget or FTP; no untrusted input reaches that code path. |

## Upgrading

Bump the app version in this repository; CI publishes the image. The data format is compatible across Valkey 9.x. Back up `/data` first.

## Troubleshooting

- **App refuses to start:** `requirepass` is empty. Set it in the app configuration.
- **Authentication errors:** the client password does not match `requirepass`.
- **Port already in use:** change the host port in the app's **Network** settings.
- **Out of memory:** set `maxmemory` and a suitable `maxmemory_policy`.

## License and source

Valkey is BSD-3-Clause. The upstream license is included in [LICENSE](LICENSE). The corresponding source is:

- Upstream: <https://github.com/valkey-io/valkey/tree/c949477343c6fcdd984530d905f8b73f35951da8>
- Wrapper: this repository's `valkey/` folder.

The repository's root MIT license does not apply to Valkey.
