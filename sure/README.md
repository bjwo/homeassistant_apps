# Sure

A self-hosted personal finance app, packaged as a Home Assistant app.

> This is an unofficial wrapper, not affiliated with the Sure project. Sure and its logo belong to the Sure project.

[![Open your Home Assistant instance and show the app repository dialog with this repository pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fbjwo%2Fhomeassistant_apps)

See [DOCS.md](DOCS.md) for the PostgreSQL/Redis prerequisites, installation, options, and backups.

## Security

- **Pinned upstream.** The upstream image is pinned by digest in the [`Dockerfile`](Dockerfile). Renovate proposes updates only after a three-day cooldown.
- **Prebuilt, signed image.** CI builds `ghcr.io/bjwo/sure` for `amd64` and `aarch64`, scans it with Trivy (`vuln,secret`) before publishing, and signs/attests the image and SBOM.
- **Non-root app process.** The entrypoint prepares `/data` as root, then drops to UID 1000 with `gosu` for the Rails process.
- **Least privilege.** No `host_network`, `privileged` capabilities, `docker_api`, or `host_pid`.
- **Contained.** A complain-mode AppArmor profile is loaded; it logs what would be blocked before enforcement.
- **External services.** PostgreSQL and Redis are not bundled; they are additional trust boundaries. See [DOCS.md](DOCS.md).
- **Documented exceptions.** Known findings that are not reachable in this deployment are listed with a reason and an expiry date in [`.trivyignore.yaml`](.trivyignore.yaml). The release gate fails once an entry expires. See [DOCS.md](DOCS.md#known-scan-exceptions).
- **License.** Sure is AGPL-3.0; the upstream license is included in [LICENSE](LICENSE), and the pinned commit is recorded in [UPSTREAM.md](UPSTREAM.md).
