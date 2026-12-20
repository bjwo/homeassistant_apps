# Upstream pin

| Field | Value |
| --- | --- |
| Project | Valkey |
| Repository | <https://github.com/valkey-io/valkey> |
| Container build | <https://github.com/valkey-io/valkey-container> |
| Image | `valkey/valkey:9.2.2-alpine` |
| Image digest | `sha256:ae04a5023e8dcdcf6aee74542ca38e1e55769bad888e7b2fb99c232b6a63b21a` |
| Upstream version | `9.2.2` |
| Upstream commit | `c949477343c6fcdd984530d905f8b73f35951da8` |
| Base | Alpine 3.25 |
| Image built | 2026-12-09 |
| License | BSD-3-Clause |

The wrapper adds `apk upgrade`, `jq`, a startup script, and an AppArmor profile.
The Valkey server itself is unmodified and runs as the image's `valkey` user.
