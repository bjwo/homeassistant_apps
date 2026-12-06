# Upstream pin

| Field | Value |
| --- | --- |
| Project | Valkey |
| Repository | <https://github.com/valkey-io/valkey> |
| Container build | <https://github.com/valkey-io/valkey-container> |
| Image | `valkey/valkey:9.2.1-alpine` |
| Image digest | `sha256:89a978dab433c98ba6dfcd06cb94a8adb57ccc465306d35e4e03bd3ce5083b66` |
| Upstream version | `9.2.1` |
| Upstream commit | `d1a551720f5feb1a2ff5b9a7b5e22520ae77eeef` |
| Base | Alpine 3.24 |
| Image built | 2026-12-04 |
| License | BSD-3-Clause |

The wrapper adds `apk upgrade`, `jq`, a startup script, and an AppArmor profile.
The Valkey server itself is unmodified and runs as the image's `valkey` user.
