# Changelog

## 1.0.6

- Update upstream Sure to 2026.12.9.
- Rebuild to pick up the Debian shadow-utils security update (CVE-2026-150246).
- Refresh the scan exceptions: the previous Ruby gem findings are fixed in
  2026.12.9; add an exception for `action_text-trix` 2.1.19 (unused ActionText
  code path, fixed on upstream `main`).

## 1.0.5

- Run the Sidekiq worker alongside the web process, so imports, bank syncs,
  PDF extraction and scheduled jobs are processed.

## 1.0.4

- Rebuild to pick up the Debian glibc security update (CVE-2026-136270).

## 1.0.3

- Explain every option in `DOCS.md` and on the configuration screen.
- Document the onboarding states, invitations, invite codes and email behaviour.
- Add a description for the web interface port.

## 1.0.2

- Add a `redis_password` option; the wrapper adds it to `redis_url`.
- Point the default `redis_url` at the Valkey app (`redis://59d2cbac-valkey:6379/1`).
- Document that Sure does not support ingress (absolute asset and API paths).

## 1.0.1

- Log the wrapper version and repository URL at startup.

## 1.0.0

- Initial release, wrapping `ghcr.io/we-promise/sure:stable`.
- Non-root app process via `gosu`; AppArmor complain profile.
- Requires external PostgreSQL and Redis.
- Adds a documented, time-boxed Trivy exception list for gems already fixed on
  upstream `main` but not yet in a stable release.
