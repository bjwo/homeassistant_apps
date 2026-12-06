# Changelog

## 1.0.1

- Install `bash`; 1.0.0 failed to start on the Alpine base with
  `env: can't execute 'bash': No such file or directory`.

## 1.0.0

- Initial release, wrapping `valkey/valkey:9.2.1-alpine`.
- Requires `requirepass`; the app refuses to start without it.
- Applies Alpine security updates and scans the image before publishing.
- Data in `/data` (snapshot and append-only files); cold backup.
- Non-root server process via the upstream entrypoint; AppArmor complain profile.
