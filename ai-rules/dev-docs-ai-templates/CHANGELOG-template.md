# CHANGELOG — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/CHANGELOG.md`
> Developer-facing changelog in [Keep a Changelog](https://keepachangelog.com/) style, plus the current version per repo and the next-version proposal (formerly `dev-docs/ai/VERSION.md`). Versions follow [SemVer 2.0.0](https://semver.org/). **The agent proposes the version from `[Unreleased]`; the owner confirms it.** Each release is an annotated tag `vX.Y.Z` on `main` (`workflow/01-git-branching.md`); the release steps are in `workflow/03-release-sop.md`.
> Update (T2): add entries to `[Unreleased]` when a feature, fix or change is done. (T3) At release: write the proposal, get the number confirmed, rename `[Unreleased]` to `[X.Y.Z] — YYYY-MM-DD`, add a fresh `[Unreleased]`, update "Current version".
> Archive: keep the current year here; at the start of a new year move older entries to `dev-docs/CHANGELOG-{YYYY}.md` and link it at the bottom.
> End users get a separate plain-language changelog, `reports/user-changelog.md`, updated at every release (T3); this file is for developers.

## Current version

| Repo | Version | Tag | Released | Stage |
|---|---|---|---|---|
| `{apps}` | `{0.1.0}` | `v0.1.0` | {YYYY-MM-DD} | {development / beta / stable} |

For `fullstack`, one row per repo; `backend` and `frontend` may have different versions.

## Next version proposal

| Repo | Current | Proposed | Bump | Reason (changelog entries that decide it) |
|---|---|---|---|---|
| `{apps}` | `{1.2.0}` | `{1.3.0}` | MINOR | {Added: monthly PDF export; Fixed: 2 bugs} |

| Confirmation | Value |
|---|---|
| Status | {PENDING / CONFIRMED / CHANGED to x.y.z} |
| Confirmed by owner on | {YYYY-MM-DD} |

## Bump rules

| Changelog content | Bump |
|---|---|
| `Removed`, breaking `Changed` (API signature/response, non-backward-compatible migration, auth mechanism, major framework upgrade) | **MAJOR** |
| `Added`, `Deprecated`, new integration, significant backward-compatible enhancement | **MINOR** |
| only `Fixed`, `Security`, performance, dependency patches, minor UI fixes | **PATCH** |

- Reset lower numbers on bump (MAJOR → `X.0.0`, MINOR → `x.Y.0`).
- Before `1.0.0`: `0.Y.0` for features or breaking changes, `0.y.Z` for fixes. `1.0.0` = first stable production release.
- Documentation-only changes do not need a release.

## Categories and version impact

| Category | Meaning | Usual bump |
|---|---|---|
| Added | new feature | MINOR |
| Changed | change to existing behaviour | MINOR, or MAJOR if breaking |
| Deprecated | will be removed later | MINOR |
| Removed | feature removed | MAJOR |
| Fixed | bug fix | PATCH |
| Security | vulnerability fix or hardening | PATCH |

Entry format: `- {module}: {what changed, user-visible effect} ({repo}, REQ-xxx/TASK-xxx)`. Mark breaking changes with **BREAKING**. For a versioned module (`modules-template/README.md`), add its proposed module version to the entry: `- {module} ({2.1.0}): …`.

---

## [Unreleased]

### Added
- {module}: {…} ({repo}, TASK-xxx)

### Changed

### Fixed

### Security

---

## [{X.Y.Z}] — {YYYY-MM-DD}

### Added
- {…}

### Fixed
- {…}

---

## Archives

- [CHANGELOG-{YYYY}.md](./CHANGELOG-{YYYY}.md)
