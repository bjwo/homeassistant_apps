# Changelog

## 8.0.7

- Rebuild to pick up the Alpine sqlite security updates (CVE-2026-119373,
  CVE-2026-119374, CVE-2026-119379).
- Refresh the package index with `--force-refresh` and add temporary,
  aarch64-only scan exceptions for busybox and sqlite-libs while Alpine
  publishes the fixed aarch64 packages.

## 8.0.6

- Include the repository URL in the startup log line.

## 8.0.5

- Log the wrapper app version at startup, alongside the upstream client version.

## 8.0.4

- Added the OCI license label (`org.opencontainers.image.licenses=MIT`) to the image. No functional changes.

## 8.0.3

- Removed `host_network`; the app now uses the container network with `ipv6: true`. Test `use_ipv6` after upgrading.
- Removed the unused `share` mount; the IP cache lives in `/app/data`.
- Added a complain-mode AppArmor profile. It logs what would be blocked; enforcement comes after testing.

## 8.0.2

- Updated the upstream image to `stecklars/dynamic-dns-netcup-api` v7.0.2.
- Rebuilt on the upstream v7.0.2 image, picking up its current base packages.

## 8.0.1

- Images are now built and published to `ghcr.io/bjwo/netcup-dyndns` by GitHub Actions, signed with Cosign.
- The published image supports `amd64` and `aarch64`; `armv7` was dropped.

## 8.0.0

- Decoupled the app version from the upstream version. The app now has its own SemVer; the upstream image is pinned in the Dockerfile.
- Replaced the custom upstream-update workflow with Renovate, which also pins GitHub Actions and Docker images by digest.
- Removed `build.yaml`; Home Assistant deprecates it in favour of the Dockerfile.

## 7.0.1.0

Security: the Docker image is rebuilt on PHP 8.5.12, which fixes the "php2shell" vulnerabilities (CVE-2026-109618, CVE-2026-109619). This container only runs PHP from the command line and doesn't serve HTTP requests, which the published attacks rely on, so the practical risk was low. Updating is still recommended. (#45)

- Docker builds now always pull the latest base image, and a manual rebuild workflow lets base-image security updates be shipped without a code change.
- No changes to the update script itself. If you don't use Docker, you don't need to do anything.

## 7.0.0.1

Based on [dynamic-dns-netcup-api v7.0.0](https://github.com/stecklars/dynamic-dns-netcup-api/releases/tag/v7.0.0).

**New features:**
* **CloudDNS support.** New `clouddns_domains` and `clouddns_dyndns_apikey` options for domains managed through netcup's new CloudDNS system. Mixed setups (some classic, some CloudDNS) work in a single run.
* **Pure-CloudDNS setups** no longer require `customer_number`, `api_key`, or `api_password`.

**Changes:**
* `customer_number`, `api_key`, `api_password`, and `domains` are now optional — required only when using classic CCP DNS domains.

**Bugfix:**
* Remove `clouddns_dyndns_apikey` and `clouddns_dyndns_apiurl` from default options — empty string defaults failed HA's `url?` / `password?` schema validation on install.

## 6.2.1

Hotfix release on top of v6.2.

**Bugfix:**
* **`TZ` env var now actually takes effect inside the container.**

## 6.2

**New features:**
* **Configure the Docker container via environment variables.**
* **Schedule-aware Docker `HEALTHCHECK`.**
* **Fail-fast Docker startup.**

**Bugfixes:**
* **Malformed API responses no longer leak PHP warnings.**
* **`DOMAINLIST` parsing rejects malformed entries cleanly.**
* **`USE_IPV6` is no longer required in `config.php`.**
* **`TZ` is now respected for cron-fired runs in Docker mode.**

## 6.1

- Initial release as Home Assistant app
- Based on [dynamic-dns-netcup-api v6.1](https://github.com/stecklars/dynamic-dns-netcup-api/releases/tag/v6.1)
- IPv4 and IPv6 support
- Configurable cron schedule
