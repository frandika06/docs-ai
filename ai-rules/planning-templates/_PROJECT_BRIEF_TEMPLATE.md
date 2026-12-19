# PROJECT BRIEF — {Product Name}

> **Type:** TEMPLATE → output: `planning/PROJECT_BRIEF.md`
> Three ways to use it:
> - **A. Manual** — the owner fills this file, then asks the agent to produce the planning docs.
> - **B. Interview** — no brief exists: the agent asks 2–3 questions per round (with a recommended answer each), writes this file, then produces the planning docs.
> - **C. Hybrid** — the owner fills what they know; the agent asks only about the gaps.
>
> Sections marked **(required)** are the minimum. Delete sections that do not apply. Unknown values: write `TBD` and list them in Section 17.

---

## 1. Vision (required)

**Elevator pitch:** {1–3 sentences: what it is, for whom, the main value.}

**Problem statement:**
- {pain point 1}
- {pain point 2}

**North star:** {one sentence that guides every design and priority decision.}

## 2. Users (required)

| Role | Description | Main need |
|---|---|---|
| {role} | {who they are} | {what they need from the system} |

## 3. Project type and stack (required)

| Item | Value |
|---|---|
| `PROJECT_TYPE` | `{monolith / fullstack / server-ops / docs-only}` |
| Code folders | `{apps/}` or `{backend/ + frontend/}`; extras: `{mobile/, sites/{site-name}/ or none}` |
| Backend | `{e.g. Laravel 12 / NestJS / Go Fiber / Django / FastAPI}` |
| Frontend | `{e.g. Blade + Livewire / Nuxt / Next.js / React SPA / none}` |
| Database | `{e.g. MariaDB 11 / PostgreSQL 16}` — local engine MUST match production |
| Cache / queue | `{e.g. Redis / none}` |
| File storage | `{local private disk / S3-compatible}` |
| Search | `{none / Meilisearch / database full-text}` |
| Deployment target | `{VPS + Docker Compose / VPS native / PaaS}` |
| Architecture style | `{modular monolith / layered / API + SPA}` |

## 4. UI template and design system (required if there is a UI)

| Item | Value |
|---|---|
| UI template provided? | `{yes / no}` |
| Template name and version | `{e.g. a licensed admin template v8 / N/A}` |
| Template location | `referensi-data/ui-template/{name}/` (read-only source; copy assets into the repo) |
| Template license | `{regular / extended / open source}` |
| UI framework (if no template) | `{e.g. Tailwind CSS 4 / Bootstrap 5}` — an established framework, never a hand-made CSS framework |
| Design system / style guide | `{referensi-data/branding/... or none}` |
| Brand assets | `{logo, colours, fonts, favicon, email header — location}` |
| Accessibility needs | `{e.g. high contrast, large text for older users}` |
| UI languages (`UI_LANGUAGES`) | `{e.g. [en] / [id] / [id, en]}` |
| Tone of UI copy | `{formal / friendly}`; no technical jargon in user-facing text |

Rules that follow from this section are in `coding-standards/15-ui-ux-standards.md` and the pre-development checklist.

## 5. Core features — first release (required)

Concrete features that become modules, not abstractions.

- {feature 1}
- {feature 2}

## 6. Out of scope (required)

What will NOT be built in the first release. This prevents scope creep.

- {item}

## 7. Roles and permissions (required)

| Role | Description | Access level | Module scope |
|---|---|---|---|
| {Super Admin} | {platform owner} | Full | All |
| {role} | | {Admin / Write / Read} | {modules} |

Note: multiple roles per user, active-role switcher, and impersonation — `{needed / not needed}`.

## 8. Business rules (required)

Write as "IF … THEN …". Business rules only; validation and auth are defaults.

- IF {condition} THEN {rule}

## 9. Key workflows

### {Workflow name}

```text
{step 1} → {step 2} → {step 3}
```
Sequential or skippable: {…}. Who approves: {…}.

## 10. Integrations

| Service | Type | Purpose | Auth method | Critical |
|---|---|---|---|---|
| {e.g. SSO (OIDC)} | {REST / OIDC / webhook / SMTP} | {purpose} | {OAuth2 / API key} | ✅ / ❌ |

Details later go to `dev-docs/integrations/` (template: `ai-rules/integrations/_template.md`). Never put secrets here.

## 11. Security and data parameters

Baseline controls are always on (`security/README.md`): OWASP Top 10, OWASP API Security Top 10, ASVS Level 2, ISO/IEC 27001:2022 Annex A; UUID primary keys, soft delete, audit trail, throttling and lockout.

Defaults live in `dev-docs/ai/PROJECT_CONFIG.md` Section 4 (template: `ai-rules/dev-docs-ai-templates/PROJECT_CONFIG-template.md`). List only what differs:

| Parameter | Default | This project | Reason |
|---|---|---|---|
| {e.g. `SESSION_IDLE_MINUTES`} | {30} | {15} | {shared computers} |

Personal data handled: `{e.g. national ID, phone, address}` → becomes `PII_FIELDS`. Data retention requirements: `{…}`.

## 12. Architecture principles (optional)

- {e.g. "Business values come from master data configured in the UI, not from `.env`."}
- {e.g. "New features default OFF behind a setting."}

## 13. Core engine (optional, for non-standard components)

**{Component}** — responsibilities: {…}; inputs: {…}; outputs: {…}.

## 14. Success criteria (required)

| Metric | Target | How measured |
|---|---|---|
| {metric} | {target} | {method} |

## 15. Source material

Files the owner placed in `referensi-data/` that drive requirements:

| File | What it defines |
|---|---|
| `referensi-data/{folder}/{file}` | {e.g. approval workflow, report format} |

## 16. Timeline and constraints

| Item | Value |
|---|---|
| Target first release | `{YYYY-MM-DD}` |
| Expected users | `{number}` |
| Usage windows (release freeze) | `{e.g. exam weeks, office hours}` → `RELEASE_FREEZE` |
| Team | `{e.g. one developer + agents}` |
| Infrastructure | `{e.g. one VPS, Docker Compose}` |
| Budget / other | `{…}` |

## 17. Open questions and brain dump

- {anything not covered above; the agent turns these into questions or assumptions}

---

**Approved by owner on:** {YYYY-MM-DD}
