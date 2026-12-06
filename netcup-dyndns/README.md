# Netcup Dynamic DNS

A Home Assistant app that automatically updates your [netcup](https://www.netcup.de) DNS records with your current public IP address (IPv4/IPv6).

[![Open your Home Assistant instance and show the app repository dialog with this repository pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fbjwo%2Fhomeassistant_apps)

See [DOCS.md](DOCS.md) for installation, configuration, and how it works.

## Security

This app is part of [homeassistant_apps](../README.md), which pins and reviews what it runs. Specific to this app:

- **Pinned upstream.** The upstream image is pinned by digest in the [`Dockerfile`](Dockerfile). Renovate proposes updates only after a three-day cooldown, and I review them before merging.
- **Rebuilt with current packages.** The Dockerfile applies the current Alpine security updates (`apk upgrade`) on every build.
- **Prebuilt, signed image.** CI builds `ghcr.io/bjwo/netcup-dyndns` for `amd64` and `aarch64` and signs it with Cosign. The GHCR package is public, so Home Assistant pulls it anonymously; it uses the tag that matches `version` in [`config.yaml`](config.yaml).
- **Reviewed changes.** `main` is protected: changes go through a pull request and must pass the repository `CI` check.
- **Scanned before publishing.** Each per-arch image is scanned with Trivy before the multi-arch manifest is published; a fixable CRITICAL/HIGH finding or a detected secret blocks the release. A scheduled scan runs every six hours and opens an issue for fixable CRITICAL/HIGH findings.
- **SBOM.** A CycloneDX SBOM is generated and attested with Cosign for each per-arch image.
- **No extra privileges.** The app requests no `docker_api`, no `hassio_api`, no `privileged` capabilities, and no host PID. It runs on the app network with `ipv6: true`, does not use `host_network`, and does not mount `share`.
- **Contained.** A complain-mode AppArmor profile is loaded; it logs what would be blocked before enforcement.
- **Remaining gap.** The upstream image runs as root (it has no `USER`); running as non-root needs a rebuilt image and entrypoint changes.
