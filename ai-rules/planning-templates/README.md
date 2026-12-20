# planning-templates/ — Product and Technical Planning

> **Type:** GUIDE (read-only)
> **Read when:** starting a new project, a large feature, a revamp, or when scope changes.

`planning/` is the blueprint: **what** will be built and why. `dev-docs/` is the living record of **what exists**. Planning files change rarely; when they do, the change is approved by the owner and recorded.

## 1. Template → output

| Template | Output | Required |
|---|---|---|
| [_PROJECT_BRIEF_TEMPLATE.md](./_PROJECT_BRIEF_TEMPLATE.md) | `planning/PROJECT_BRIEF.md` | Yes (written by owner, or by agent from an interview) |
| [prd.md](./prd.md) | `planning/prd.md` | Yes |
| [architecture.md](./architecture.md) | `planning/architecture.md` | Yes |
| [database.md](./database.md) | `planning/database.md` | If the system stores data |
| [modules.md](./modules.md) | `planning/modules.md` | Yes |
| [api-contract.md](./api-contract.md) | `planning/api-contract.md` | Fullstack, mobile, or any public/partner API |
| [wireframe.md](./wireframe.md) | `planning/wireframe.md` | If there is a UI |
| [timeline.md](./timeline.md) | `planning/timeline.md` | Yes |
| [PRE_DEVELOPMENT_CHECKLIST_TEMPLATE.md](./PRE_DEVELOPMENT_CHECKLIST_TEMPLATE.md) | `planning/PRE_DEVELOPMENT_CHECKLIST.md` | Before the first feature batch |
| [requests-log.md](./requests-log.md) | `planning/requests-log.md` | As soon as a stakeholder asks for anything |
| [decisions-log.md](./decisions-log.md) | `planning/decisions-log.md` | As soon as a client/stakeholder decides anything |
| [meeting-notes.md](./meeting-notes.md) | `planning/meetings/YYYY-MM-DD-{topic}.md` | Per meeting the owner shares |
| [feature-spec.md](./feature-spec.md) | `planning/features/YYYY-MM-DD-{slug}.md` | Before coding any M/L change (`workflow/07-planning-gate.md`) |

Skip files that do not apply (e.g. no `api-contract.md` for a server-rendered monolith without an API). Do not create empty placeholders.

## 2. Rules

1. Agents MUST read the relevant planning files before building a module. Design decisions refer to planning, not improvisation. No code for a feature or module before its plan exists (`workflow/07-planning-gate.md`).
2. Agents MAY draft and elaborate planning files. Scope changes (features added/removed, roles, data model direction) MUST be confirmed by the owner; mark them `Approved by owner on YYYY-MM-DD`.
3. When code and planning disagree, the code is the truth about what exists; planning is the truth about what was agreed. Record the gap in `dev-docs/ai/CURRENT_STATE.md` and ask.
4. Every stakeholder request goes to `requests-log.md`; every stakeholder decision goes to `decisions-log.md` — in the same batch it was received.
5. Source material lives in `referensi-data/` (read-only). Extract what you need into planning files and cite the source file name (see [../referensi-data-template/README.md](../referensi-data-template/README.md)).
6. Planning files contain no secrets and no personal data beyond names/roles needed for accountability.

## 3. Flow for a new project

```
PROJECT_BRIEF.md ──▶ prd.md ──▶ architecture.md + database.md + modules.md (+ api-contract.md, wireframe.md)
        │                                       │
        └──── owner approves summary ◀──────────┘──▶ timeline.md ──▶ PRE_DEVELOPMENT_CHECKLIST.md ──▶ first batch
```

No brief yet: interview the owner (2–3 questions per round, recommended answer for each), write `PROJECT_BRIEF.md`, then continue. See `dev-docs-ai-templates/START_HERE-template.md` for onboarding modes.
