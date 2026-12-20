# Product Requirements — {Product Name}

> **Type:** TEMPLATE → output: `planning/prd.md`
> Source: `planning/PROJECT_BRIEF.md` and `referensi-data/`. One source of truth for vision, user stories and feature scope. Scope changes need owner approval (record in `planning/decisions-log.md`).

## 1. Vision

**Elevator pitch:** {1–2 sentences.}

**Problem:** {what is broken or missing today.}

| Role | Description | Main need |
|---|---|---|
| {role} | {…} | {…} |

## 2. User stories

### Epic {E1}: {name}

| ID | Story | Priority | Acceptance criteria |
|---|---|---|---|
| US-001 | As a {role}, I want to {action} so that {benefit}. | P0 | {testable criteria; include the failure case — copied as AC-n into the feature spec} |

Priority: **P0** first release, **P1** important, **P2** nice to have.

## 3. Feature list

### First release

| # | Feature | Description | Epic | Source |
|---|---|---|---|---|
| 1 | {feature} | {…} | E1 | {e.g. `referensi-data/sop/...` or REQ-003} |

Every feature module is complete by default: list, detail, create, edit, delete (soft), search/filter, export, import with template where relevant (`coding-standards/14-feature-standards.md`).

### Later

| # | Feature | Description | Priority |
|---|---|---|---|
| 1 | {feature} | {…} | P2 |

## 4. Non-functional requirements

| Area | Requirement |
|---|---|
| Security | Baseline per `security/README.md` (always on) + {project-specific} |
| Performance | {e.g. list pages < 1 s at 100k rows; peak {N} concurrent users} |
| Availability | {e.g. office hours; release freeze during {events}} |
| Accessibility | {e.g. WCAG 2.1 AA contrast, mobile-first} |
| Languages | `UI_LANGUAGES`: {…} |
| Data retention | {…} |

## 5. Constraints and assumptions

- Constraint: {technical / business / time}
- Assumption: {…} — confirm with owner by {date}

## 6. Success metrics

| Metric | Target | How measured |
|---|---|---|
| {metric} | {target} | {method} |

## 7. Out of scope

- {item}

---

**Approved by owner on:** {YYYY-MM-DD}
