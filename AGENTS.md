# AGENTS.md — Home Assistant Apps

This repository is a small, curated set of Home Assistant Apps (formerly add-ons) that I run. Every app folder is built and published by the shared GitHub Actions pipeline. This file is the contract for any agent or human adding or changing an app.

Read this file and load the `home-assistant-best-practices` skill before changing an app.

## Hard rules

1. **Never push to `main`.** Open a PR. The `Protect main` ruleset requires the `CI` check and an up-to-date branch.
2. **Pin upstream images by digest.** `FROM image:tag@sha256:...`. No floating tags.
3. **Pin GitHub Actions by full commit SHA.** Renovate updates them.
4. **No secrets in the repo or image.** User secrets go in `config.yaml` options with `password`/`password?` schema.
5. **Every app has `apparmor.txt`.** Start in `complain` mode; remove `complain` only after testing.
6. **Least privilege by default.** No `docker_api`, `host_pid`, `full_access`, `privileged`, `host_network`, or `share` unless the app genuinely needs it. Document any exception in the app's `DOCS.md`.
7. **Bump `version`** for every change that affects the image or its config. The pipeline refuses to overwrite an existing tag.
8. **Record the upstream project, pinned version, and license.** AGPL/GPL apps include the upstream license in the app folder; state the combined license.
9. **Do not auto-open upstream issues.** For vulnerabilities, use the upstream's `SECURITY.md`/private reporting. A polite issue/PR asking for a rebuild is fine; do not push tooling changes unsolicited.

## App layout

```text
<slug>/
  config.yaml
  Dockerfile
  run.sh                 # if HA options must become env vars
  apparmor.txt
  README.md              # store blurb
  DOCS.md                # full docs
  CHANGELOG.md
  LICENSE                # if required by the upstream license
  icon.png
  logo.png
  translations/en.yaml
```

The folder name and `slug` must match. Apps are found at any depth, but keep them at the repo root.

## config.yaml

Required keys: `name`, `version`, `slug`, `description`, `arch`, `image`.

- `image: ghcr.io/bjwo/<slug>`.
- `arch: [amd64, aarch64]`. The builder does not support `armv7`.
- `version` is independent SemVer. Bump it for any image/config change.
- `init: true` for non-S6 images; `init: false` only for HA base images with S6.
- Prefer `ingress` for web UIs. If the app cannot handle a subpath, use a mapped port and document why.
- Use `watchdog` with a real health endpoint.
- No `host_network`, `host_pid`, `docker_api`, `full_access`, `privileged`, or `share` without a documented need.
- Use `/data` for app state. `data` is always mounted; do not add a `map` for it.
- Secrets use `password`/`password?`; never ship a working default secret. Validate required options in `run.sh`.
- Add `translations/en.yaml` for option names/descriptions.

## Dockerfile

- `FROM <upstream>:<tag>@sha256:<digest>`.
- Apply current security updates (`apk upgrade` on Alpine, `apt-get upgrade` on Debian) or pin packages.
- Install only the wrapper's needs (`jq`, `gosu`, etc.).
- Alpine has no `bash`. Either install it (`apk add bash`) or use `#!/bin/sh`; a `bash` shebang without the package fails at start with `env: can't execute 'bash'`.
- Run the app as non-root where possible. If the entrypoint needs root to prepare `/data`, use `gosu`/`setpriv` and drop privileges before the app.
- `LABEL org.opencontainers.image.licenses=<SPDX>`.
- Never `COPY` secrets.

## Build, scan, release

- `builder.yaml` detects changed apps and calls `build-app.yaml`.
- `build-app.yaml` builds per-arch images, scans them with Trivy (`vuln,secret`, CRITICAL/HIGH, fixable) on every build (pull request and publish), generates and attests a CycloneDX SBOM, then publishes the multi-arch manifest.
- A CRITICAL/HIGH finding or a secret blocks the build, and therefore the release. Fix it or bump the upstream pin; do not bypass.
- A scheduled scan re-checks every published app image every six hours with the same scanners and opens an issue; it honours each app's exception file.
- Never reuse a version tag. Bump `version`.
- Renovate updates `FROM` and Actions after a three-day cooldown. Review the PR, bump the app version, add a changelog entry, merge.
- The cooldown exists because upstream images here carry no signatures or provenance: it buys time for someone to notice a compromised publish. It delays Renovate's PR, not adoption.
- For an actively exploited CVE, do not wait for Renovate. Bump the upstream digest by hand in a PR, state the CVE and why it cannot wait, and merge. The Trivy gate and the review still apply.

### Scan exceptions

The gate is fail-closed. The only way to accept a finding is an app-scoped `<slug>/.trivyignore.yaml`; the build passes it to Trivy automatically.

- Every entry needs `id`, a `statement` explaining why the finding is **not reachable** in this deployment, and `expired_at` (`yyyy-mm-dd`, a date you will genuinely re-check). No entry without an expiry.
- Scope with `paths` (or `purls`) to the exact vulnerable file/version where possible, so a fixed version stops matching.
- Never ignore a whole severity, a scanner, or an ID you have not analysed. "The build is red" is not a statement.
- Prefer a real fix: bump the pin, or wait for the upstream release if it is days away.
- When an entry expires the finding reappears and the build fails; then remove or renew it with a fresh statement.
- Keep the app's `DOCS.md` "Known scan exceptions" table in sync with the file.

## Home Assistant best practices

- Use the `home-assistant-best-practices` skill for app configuration and docs.
- New multi-process apps should use an HA base image + S6 (`rootfs/etc/s6-overlay/...`, `init: false`).
- On HA base images, use `bashio` for options and the Supervisor API.
- Use accurate schema types: `port`, `url`, `password`, `list(...)`, `int(min,max)`.
- Document upstream, license, external services, ports, data locations, backup/restore, upgrade notes, and security notes.
- Backups: state lives in `/data` and/or an external database. Document both.

## Logging and observability

Every app must log its **wrapper** version at startup. The upstream process usually logs its own version; that is not the wrapper version and is not enough.

- Bake the version at build time: `ARG BUILD_VERSION` / `ENV APP_VERSION=${BUILD_VERSION}` in the Dockerfile. The shared builder passes `BUILD_VERSION`.
- Bake the repository URL too: `ARG BUILD_REPOSITORY` / `ENV APP_REPOSITORY=${BUILD_REPOSITORY}`. The shared builder passes `BUILD_REPOSITORY`.
- Print both before starting the upstream process, for example in `run.sh`:
  `echo "[INFO] Running ${APP_REPOSITORY:-<repo URL>} <App Name> app version: ${APP_VERSION:-unknown}"`
- Keep the upstream's own version line; both are useful.
- If the app uses S6, put the same line in the init/run script.
- Retrofit this when touching an existing app.

## Adding an app — checklist

1. Find the upstream project and license; read its Docker/self-hosting docs.
2. Confirm the upstream image is multi-arch (amd64/arm64) and pin its digest.
3. Create `<slug>/` with the layout above.
4. Write `config.yaml` with least privilege, options/schema, `image`, version.
5. Write the Dockerfile, `run.sh`, and `apparmor.txt` (complain), and log the wrapper version at startup.
6. Write README/DOCS/CHANGELOG/translations and add icon/logo.
7. Validate: YAML parse, `apparmor_parser -Q -K`, `bash -n`, Docker build if available.
8. Add the app to the root README table.
9. Open a PR; wait for `CI`; merge.
10. Trigger the build, watch the Trivy gate, publish, verify the manifest/tag.
11. For a critical fix, bypass the cooldown manually, bump the version, release.

## Upstream notification policy

- Renovate only opens PRs in this repo; it does not open upstream issues.
- For a base-image CVE, the fix is usually a rebuild. You may open a polite upstream issue with the scan command, image digest, CVE list, and fixed versions; check for duplicates first.
- For a vulnerability in upstream code, use their `SECURITY.md`/private reporting, not a public issue.
- Suggesting Renovate/Dependabot is fine as a concrete, minimal PR or a short note; do not push process changes unsolicited.
