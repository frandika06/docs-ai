# CHANGELOG — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/CHANGELOG.md`
> Developer-facing changelog in [Keep a Changelog](https://keepachangelog.com/) style. The `[Unreleased]` section is the input for the version proposal in `dev-docs/ai/VERSION.md`.
> Update (T2): add entries to `[Unreleased]` when a feature, fix or change is done. Close `[Unreleased]` only during a release, after the owner confirms the version.
> Archive: keep the current year here; at the start of a new year move older entries to `dev-docs/CHANGELOG-{YYYY}.md` and link it at the bottom.
> A separate plain-language changelog for end users MAY be produced at release (T3); this file is for developers.

## Categories and version impact

| Category | Meaning | Usual bump |
|---|---|---|
| Added | new feature | MINOR |
| Changed | change to existing behaviour | MINOR, or MAJOR if breaking |
| Deprecated | will be removed later | MINOR |
| Removed | feature removed | MAJOR |
| Fixed | bug fix | PATCH |
| Security | vulnerability fix or hardening | PATCH |

Entry format: `- {module}: {what changed, user-visible effect} ({repo}, REQ-xxx/TASK-xxx)`. Mark breaking changes with **BREAKING**.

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
