# VERSION — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/VERSION.md`
> Current version per repo, the next-version proposal, and version history. Versions follow [SemVer 2.0.0](https://semver.org/) (`MAJOR.MINOR.PATCH`). **The agent proposes the version from `dev-docs/CHANGELOG.md` `[Unreleased]`; the owner confirms it.** Each release is an annotated tag `vX.Y.Z` on `main` (`workflow/01-git-branching.md` Section 5).
> Update (T3): when preparing a release (proposal) and after it (current version + history).

## 1. Current version

| Repo | Version | Tag | Released | Stage |
|---|---|---|---|---|
| `{apps}` | `{0.1.0}` | `v0.1.0` | {YYYY-MM-DD} | {development / beta / stable} |

For `fullstack`, one row per repo; `backend` and `frontend` may have different versions.

## 2. Next version proposal

| Repo | Current | Proposed | Bump | Reason (changelog entries that decide it) |
|---|---|---|---|---|
| `{apps}` | `{1.2.0}` | `{1.3.0}` | MINOR | {Added: monthly PDF export; Fixed: 2 bugs} |

| Confirmation | Value |
|---|---|
| Status | {PENDING / CONFIRMED / CHANGED to x.y.z} |
| Confirmed by owner on | {YYYY-MM-DD} |

## 3. Release procedure (on explicit release command only)

1. Read `[Unreleased]` in `dev-docs/CHANGELOG.md`; pick the highest bump (rules below); write the proposal in Section 2.
2. Ask the owner to confirm the number.
3. Rename `[Unreleased]` to `[X.Y.Z] — YYYY-MM-DD`; add a fresh empty `[Unreleased]`.
4. Release per `workflow/03-release-sop.md`; tag: `git tag -a vX.Y.Z -m "vX.Y.Z — {summary}"`.
5. Update Section 1 and Section 4, `FINAL_SYSTEM_HANDOVER.md`, the repo `README.md`, and write the release report in `reports/task/YYYY-MM/`.

## 4. Bump rules

| Changelog content | Bump |
|---|---|
| `Removed`, breaking `Changed` (API signature/response, non-backward-compatible migration, auth mechanism, major framework upgrade) | **MAJOR** |
| `Added`, `Deprecated`, new integration, significant backward-compatible enhancement | **MINOR** |
| only `Fixed`, `Security`, performance, dependency patches, minor UI fixes | **PATCH** |

- Reset lower numbers on bump (MAJOR → `X.0.0`, MINOR → `x.Y.0`).
- Before `1.0.0`: `0.Y.0` for features or breaking changes, `0.y.Z` for fixes. `1.0.0` = first stable production release.
- Documentation-only changes do not need a release.

## 5. History

| Date | Repo | Version | Bump | Highlights |
|---|---|---|---|---|
| {YYYY-MM-DD} | `{apps}` | `{x.y.z}` | {MINOR} | {…} |
