# Changelog

## 1.0.0

- Initial release, wrapping `ghcr.io/we-promise/sure:stable`.
- Non-root app process via `gosu`; AppArmor complain profile.
- Requires external PostgreSQL and Redis.
- Adds a documented, time-boxed Trivy exception list for gems already fixed on
  upstream `main` but not yet in a stable release.
