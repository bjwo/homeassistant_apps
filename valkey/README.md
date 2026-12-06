# Valkey

A Redis-compatible in-memory key/value store, packaged as a Home Assistant app.

> This is an unofficial wrapper, not affiliated with the Valkey project. Valkey and its logo belong to the Valkey project.

[![Open your Home Assistant instance and show the app repository dialog with this repository pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fbjwo%2Fhomeassistant_apps)

See [DOCS.md](DOCS.md) for installation, options, connection details, and backups.

## Security

- **Pinned upstream.** The official `valkey/valkey` image is pinned by digest in the [`Dockerfile`](Dockerfile). Renovate proposes updates only after a three-day cooldown.
- **Prebuilt, signed image.** CI builds `ghcr.io/bjwo/valkey` for `amd64` and `aarch64`, scans it with Trivy (`vuln,secret`) on every build, and signs/attests the image and SBOM.
- **Password required.** The app refuses to start without `requirepass`.
- **Non-root server.** The wrapper writes the configuration and hands over to the upstream entrypoint, which drops to the unprivileged `valkey` user.
- **Least privilege.** No `host_network`, `privileged` capabilities, `docker_api`, or `host_pid`.
- **Contained.** A complain-mode AppArmor profile is loaded; it logs what would be blocked before enforcement.
- **License.** Valkey is BSD-3-Clause; the upstream license is included in [LICENSE](LICENSE), and the pinned commit is recorded in [UPSTREAM.md](UPSTREAM.md).
