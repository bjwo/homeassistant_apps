# Home Assistant Apps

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

| App | Description | Upstream |
| --- | --- | --- |
| [Netcup Dynamic DNS](netcup-dyndns/) | Updates netcup DNS records with the current public IP address (IPv4/IPv6). | [stecklars/dynamic-dns-netcup-api](https://github.com/stecklars/dynamic-dns-netcup-api) |

## Installation

1. In Home Assistant, go to **Settings** → **Apps** → **Install app**.
2. Open the top-right menu and select **Repositories**.
3. Add `https://github.com/bjwo/homeassistant_apps`.
4. Install the app you need and configure it.

Or use the badge at the top of this page.

## Renamed from `ha-netcup-dyndns`

This repository used to be called `ha-netcup-dyndns`. It is now `homeassistant_apps`, because it holds more than one app.

Home Assistant derives a repository's ID from the URL you add, so the rename creates a new repository identity. An install that still points at the old URL keeps working for as long as GitHub redirects it, but it is not the same repository to the Supervisor as the new URL.

To migrate an existing install:

1. Back up the app's configuration, and its data if that matters to you.
2. Add `https://github.com/bjwo/homeassistant_apps` as a repository.
3. Install the app from the new repository and re-enter its options.
4. Verify it works, then uninstall the old instance and remove the old repository.

Running both for a short while is harmless for the DNS updater.

## How I keep this trustworthy

These are the rules this repository is built around:

- Pin container base images and upstream images to a specific version or digest, never a floating tag.
- Let Renovate propose dependency updates, with digest pinning and a review gate.
- Pin GitHub Actions to a commit SHA.
- Build images in CI from pinned inputs, and keep the build reproducible.
- Keep app permissions, mounts, and API roles as small as the app allows.
- Record the upstream project, version, and license for every wrapped app.

Some of this is still being rolled out; each app's documentation says what it currently pins.

## Dependency updates

Dependency updates are handled by [Mend Renovate](https://www.mend.io/renovate/) through the free **Mend Renovate Community Cloud** app, which Mend provides for public and private repositories at no cost. Thank you to Mend for hosting it.

The configuration lives in [`.github/renovate.json`](.github/renovate.json). It extends Renovate's `config:best-practices`, so container images and GitHub Actions are pinned by digest and commit SHA instead of a mutable tag.

Renovate checks this repository every four hours, which is the Community Cloud schedule. It opens pull requests for:

- **GitHub Actions**, grouped into one weekly update. The weekly schedule only batches those PRs; the check itself still runs every four hours.
- **Container images**, pinned by digest. A new upstream image is not proposed until its tag has been public for three days (`minimumReleaseAge`), so a compromised release has time to be noticed before it reaches me.

Updates are never merged automatically. I review the diff and the upstream release notes, bump the app version, add a changelog entry, and merge by hand. The cooldown and the review gate are the point: they turn "automatically up to date" into "deliberately up to date."

## Container images

Images are built and published to `ghcr.io/bjwo/netcup-dyndns` by GitHub Actions whenever the app version changes. They are multi-arch (`amd64`, `aarch64`) and signed with Cosign. Home Assistant pulls the tag matching `version` in the app's `config.yaml`.

## Security fixes

The three-day cooldown is for normal updates only. A security fix does not wait for it.

- **Detection.** Renovate's vulnerability alerts skip the cooldown, but they only cover manifest-based dependencies and do not scan this Docker image. The image is covered by a scheduled [Trivy](https://trivy.dev/) scan instead. It runs every six hours and opens an issue for fixable CRITICAL/HIGH findings.
- **Response.** If a fixed image is available, bump the `FROM` tag or digest in `netcup-dyndns/Dockerfile`, bump `version`, add a changelog entry, merge, and tag the release. Do not wait for the Renovate PR or the cooldown.
- **If upstream has no fix yet.** Stop the app or restrict it while you wait; a DNS updater can be paused without losing DNS records. Rebuild from a patched base if you can.
- **Blast radius.** The upstream image runs as root (it has no `USER`), and the app uses `host_network: true`. Reducing both, adding AppArmor, and dropping the unused `share:rw` mount are the next hardening steps.

## License

MIT — see [LICENSE](LICENSE).
