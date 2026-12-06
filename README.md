# bjwo's Home Assistant Applications

[![Open your Home Assistant instance and show the app repository dialog with this repository pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fbjwo%2Fhomeassistant_apps)

A small, curated collection of Home Assistant Apps that I run on my own instance. It is public because Home Assistant repositories are added by URL, not because it is a general-purpose app store.

## Why this repository exists

A Home Assistant App runs inside my home. It can reach the Supervisor API, the devices Home Assistant manages, and the network my home automation depends on. That makes the app repository a supply-chain trust boundary, not just a convenience: whoever controls the repository controls what runs on my instance.

I don't want that trust to sit with a third-party app repository that I don't control and can't review, and I don't want updates to arrive automatically from one. Recent supply-chain attacks have shown how quickly a compromised upstream project, container image, or CI action can turn into malicious code in someone else's install.

So I keep the apps I actually run here, in one repository I control:

- **One place to review.** Everything I run is in this repository. A change to what runs on my instance is a commit I can read, not an update that appears from a third party.
- **Pinned upstreams.** When an app wraps another project, the upstream version is pinned and recorded in that app's documentation. I review the upstream change before bumping the pin; I don't follow a floating `latest`.
- **Deliberate updates.** Updating an app is a change with a diff, not an automatic pull. It is slower on purpose.
- **Small surface.** I add only apps I need, and each app asks for the least access it can work with.

This does not make the apps risk-free. It moves the trust decision from "whoever maintains the upstream app repository" to "me, reviewing a pinned upstream." If an upstream project is compromised, I still have to notice it; pinning and review are what give me the chance to.

## Apps

| App | Description | Upstream | License |
| --- | --- | --- | --- |
| [Netcup Dynamic DNS](netcup-dyndns/) | Updates netcup DNS records with the current public IP address (IPv4/IPv6). | [stecklars/dynamic-dns-netcup-api](https://github.com/stecklars/dynamic-dns-netcup-api) | MIT |
| [Sure](sure/) | Self-hosted personal finance app. | [we-promise/sure](https://github.com/we-promise/sure) | AGPL-3.0 |
| [Valkey](valkey/) | Redis-compatible in-memory key/value store. | [valkey-io/valkey](https://github.com/valkey-io/valkey) | BSD-3-Clause |

## Installation

1. In Home Assistant, go to **Settings** → **Apps** → **Install app**.
2. Open the top-right menu and select **Repositories**.
3. Add `https://github.com/bjwo/homeassistant_apps`.
4. Install the app you need and configure it.

Or use the badge at the top of this page.

## Security measures

These are the controls this repository actually uses. Each app's README records its upstream pin and its own permissions.

### Dependency updates

- [Mend Renovate](https://www.mend.io/renovate/) Community Cloud checks the repository every four hours. It is free for public and private repositories; thank you to Mend for hosting it.
- The configuration extends `config:best-practices`, so container images are pinned by digest and GitHub Actions by commit SHA.
- A new upstream image is not proposed until its tag has been public for three days (`minimumReleaseAge`), giving the ecosystem time to notice a compromised release.
- GitHub Actions updates are grouped into one weekly pull request.
- Nothing is auto-merged. I review the diff and the upstream notes, bump the app version, add a changelog entry, and merge by hand.
- Configuration: [`.github/renovate.json`](.github/renovate.json).

### Builds and images

- Images are built in GitHub Actions from the pinned Dockerfile, not on the Home Assistant device.
- The Dockerfile applies the current base-image security updates (`apk upgrade` on Alpine, `apt-get upgrade` on Debian) on every build.
- They are published to GHCR as multi-arch `amd64`/`aarch64` images.
- The GHCR package is public, so Home Assistant pulls it anonymously.
- Each per-arch image is scanned with Trivy before the multi-arch manifest is published; a fixable CRITICAL/HIGH finding or a detected secret blocks the release.
- Every image is signed with Cosign using GitHub OIDC and carries OCI labels for its source and revision.
- A CycloneDX SBOM is generated and attested with Cosign for each per-arch image, and uploaded as a workflow artifact.
- A version guard refuses to publish an existing version tag, and `skip-existing` prevents overwriting per-arch images.
- The app version is its own SemVer and is not tied to the upstream version.

### Vulnerability scanning

- Every build scans each per-arch image with [Trivy](https://trivy.dev/) — on pull requests and again before the multi-arch manifest is published. A fixable CRITICAL/HIGH vulnerability or a detected secret fails the build, so it blocks the release.
- A scheduled scan runs every six hours over every published app image with the same `vuln,secret` scanners and opens an issue for fixable CRITICAL/HIGH findings.
- The scheduled scan publishes results to the Actions job summary, the GitHub code scanning tab (SARIF), and an issue that mentions me. The build gate only blocks the release and reports in the job log.
- Findings that are not reachable in a given app's deployment can be accepted only through an app-scoped `.trivyignore.yaml` with a written statement and an expiry date; the gate fails once an entry expires. See `AGENTS.md`.
- The SARIF upload is limited to CRITICAL/HIGH so the code scanning tab stays focused.
- Renovate's vulnerability alerts also skip the cooldown, but they only cover manifest-based dependencies. Trivy is what covers the container image.
- A known critical fix bypasses the three-day cooldown: bump the `FROM` tag or digest, bump `version`, merge, and release by hand.

### Least privilege

- Apps request no `docker_api`, no `hassio_api`, no `homeassistant_api`, no `privileged` capabilities, and no host PID unless their `DOCS.md` explains why.
- **Netcup Dynamic DNS** runs on the app network with `ipv6: true`, has no `share` mount, and loads a complain-mode AppArmor profile. It still runs as root because the upstream image has no `USER`.
- **Sure** runs as UID 1000 via `gosu`, has no host network or `share` mount, and loads a complain-mode AppArmor profile.

### Repository controls

- `main` is protected by the **Protect main** ruleset: changes must go through a pull request, the `CI` check must pass, branches must be up to date, and force pushes and branch deletion are blocked. There is no bypass actor.
- `CI` is a single gate that passes when app discovery succeeds and the per-app build either succeeds or is skipped (for a docs-only change).
- GitHub security settings: dependency graph and Dependabot alerts are on as an alert feed for Renovate; private vulnerability reporting is on; secret scanning and push protection are on; code scanning receives the Trivy SARIF. Dependabot's own PR features and CodeQL are off, because Renovate owns updates and there is no CodeQL-supported code.

## Renamed from `ha-netcup-dyndns`

This repository used to be called `ha-netcup-dyndns`. It is now `homeassistant_apps`, because it holds more than one app.

Home Assistant derives a repository's ID from the URL you add, so the rename creates a new repository identity. An install that still points at the old URL keeps working for as long as GitHub redirects it, but it is not the same repository to the Supervisor as the new URL.

To migrate an existing install:

1. Back up the app's configuration, and its data if that matters to you.
2. Add `https://github.com/bjwo/homeassistant_apps` as a repository.
3. Install the app from the new repository and re-enter its options.
4. Verify it works, then uninstall the old instance and remove the old repository.

Running both for a short while is harmless for the DNS updater.

## License

The repository scaffolding and the Netcup Dynamic DNS app are **MIT** — see [LICENSE](LICENSE).

The Sure app is **AGPL-3.0** because it wraps [Sure](https://github.com/we-promise/sure), which is AGPL-3.0. Its license is in [sure/LICENSE](sure/LICENSE), and the exact upstream commit is recorded in [sure/UPSTREAM.md](sure/UPSTREAM.md). The combined Sure image is distributed under the AGPL.

Each app's README and DOCS state its license. The root MIT license does not relicense AGPL components.
