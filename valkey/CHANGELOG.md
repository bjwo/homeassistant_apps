# Changelog

## 1.0.2

- Update upstream Valkey to 9.2.2 (Alpine 3.25).
- Rebuild to pick up the Alpine busybox security update (CVE-2026-38754).
- Refresh the package index with `--force-refresh` and add a temporary,
  aarch64-only scan exception for busybox CVE-2026-124747 while Alpine
  publishes the fixed aarch64 package.

## 1.0.1

- Install `bash`; 1.0.0 failed to start on the Alpine base with
  `env: can't execute 'bash': No such file or directory`.

## 1.0.0

- Initial release, wrapping `valkey/valkey:9.2.1-alpine`.
- Requires `requirepass`; the app refuses to start without it.
- Applies Alpine security updates and scans the image before publishing.
- Data in `/data` (snapshot and append-only files); cold backup.
- Non-root server process via the upstream entrypoint; AppArmor complain profile.
