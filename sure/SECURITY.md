# Security policy — Sure app wrapper

This repository packages the upstream Sure image for Home Assistant. It does not
modify Sure's application code.

## Supported versions

Only the latest published version of the `sure` app in this repository receives
fixes. Older versions are not maintained.

## Reporting a vulnerability

**In Sure itself** — follow the upstream policy in
[`we-promise/sure`](https://github.com/we-promise/sure/blob/main/SECURITY.md):
report privately to the maintainers (Discord DM to `@Juanjo`). Do not open a
public issue for an exploitable bug.

**In this wrapper** (Dockerfile, entrypoint, options, AppArmor profile, build
pipeline) — use GitHub's private vulnerability reporting on
<https://github.com/bjwo/homeassistant_apps/security/advisories/new>. Do not
open a public issue first.

Please include the app version, the upstream image digest, and enough detail to
reproduce the issue.

## Accepted findings

The wrapper ships with a documented exception list in
[`.trivyignore.yaml`](.trivyignore.yaml). It exists because Sure 2026.12.9
ships `action_text-trix` 2.1.19, which upstream has already fixed on `main`
but not yet released.

- Every entry has a written statement explaining why the finding is not
  reachable in this deployment, and an expiry date.
- The release gate remains fail-closed: an expired entry stops suppressing the
  finding and the build fails.
- Gem entries are removed when the next stable release is adopted; the Selenium
  entries are removed when upstream bumps `selenium-webdriver`.

See [DOCS.md](DOCS.md#known-scan-exceptions) for the current list.
