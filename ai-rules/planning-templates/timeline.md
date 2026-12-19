# Timeline and Milestones — {Product Name}

> **Type:** TEMPLATE → output: `planning/timeline.md`
> Milestones, phases and release plan. For `fullstack`, every task row names its repo. Versions follow SemVer (`dev-docs/ai/VERSION.md`); the agent proposes, the owner confirms.

## 1. Milestones

| Milestone | Target date | Status | Deliverables |
|---|---|---|---|
| M1 — Foundation | {YYYY-MM-DD} | {Planned / In progress / Done} | {…} |
| M2 — Core modules | {YYYY-MM-DD} | | |
| M3 — UAT and go-live | {YYYY-MM-DD} | | |

## 2. Phases

### Phase 1 — Foundation

| Task | Repo | Depends on |
|---|---|---|
| Repo setup, `.env.example`, deploy folder | {apps / both} | — |
| Auth, users, roles, permissions, audit trail, throttling | {apps / backend} | — |
| Layout, navigation, login pages | {apps / frontend} | auth |
| API contract frozen (fullstack) | both | — |

### Phase 2 — Core modules

| Task | Repo | Depends on |
|---|---|---|
| {module} | {…} | {…} |

### Phase 3 — UAT and launch

| Task | Repo | Depends on |
|---|---|---|
| Staging release + test accounts per role | {…} | phase 2 |
| Stakeholder UAT and fixes | {…} | staging |
| Go-live checklist (`workflow/03-release-sop.md` Section 4) | {…} | UAT sign-off |
| User guide and training | — | go-live |

## 3. Release plan

| Version | Date | Repo | Scope |
|---|---|---|---|
| 0.1.0 | {…} | {…} | foundation on staging |
| 0.x.0 | {…} | {…} | modules for UAT |
| 1.0.0 | {…} | {…} | first production release |

Release freeze windows (`RELEASE_FREEZE`): {e.g. exam weeks, month-end closing}.

## 4. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Stakeholder feedback arrives late | Med | Med | items set to `HOLD` with `waiting_for`; follow up weekly |
| API contract mismatch (fullstack) | Med | High | freeze contract before frontend work |
| {risk} | {…} | {…} | {…} |
