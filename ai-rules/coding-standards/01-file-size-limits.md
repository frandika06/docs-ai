# 01 — File and Function Size Limits

> **Type:** RULE (read-only)
> **Read when:** creating a file, adding code to an existing file, or before every commit.

Size is a smell detector, not a goal. A file that is short but mixes responsibilities still violates [04-separation-of-concerns.md](./04-separation-of-concerns.md). A file that crosses a hard limit MUST be split.

## 1. Limits per file type

| File type | Target | Hard limit | When the limit is hit |
|---|---|---|---|
| Controller / handler | <= 500 | 1000 | Split per resource or sub-resource; move logic to services |
| Service / use case / action | <= 400 | 800 | Split per use case (`CreateX`, `ApproveX`) or per sub-domain |
| Model / entity | <= 150 | 300 | Move business rules to services, scopes to query objects, casts to value objects |
| Repository / query object | <= 300 | 500 | Split read (queries/reports) from write |
| Form request / validator / DTO | <= 150 | 250 | Split per action (`Store`, `Update`) |
| Helper / utility | <= 200 | 400 | Group by topic; prefer a dedicated class over a "helpers" dump |
| Route file (one module) | <= 100 | 200 | Split into per-sub-module route files (see [02](./02-route-organization.md)) |
| Page / view | <= 300 | 500 | Extract sections into partials / components (see [03](./03-view-ui-organization.md)) |
| Partial / UI component | <= 150 | 300 | Split into smaller components |
| Test file | <= 500 | 800 | One test file per class or feature |
| Migration | — | one table change per file | Never combine unrelated tables |
| Config file | — | — | Split per concern when the framework allows |

Counts are physical lines, excluding license headers and generated code (lock files, generated clients, compiled assets).

## 2. Limits inside a file

| Unit | Hard limit |
|---|---|
| Function / method body | 50 lines (target 20) |
| Parameters per function | 4 (use a DTO / options object beyond that) |
| Nesting depth | 3 levels (use early returns / guard clauses) |
| Public methods per class | 10 (more usually means two responsibilities) |
| Constructor dependencies | 6 (more means the class does too much) |
| Cyclomatic complexity per function | 10 |

## 3. Rules

1. You MUST NOT create a new file that exceeds a hard limit.
2. You MUST NOT add code to a file that is already over its hard limit without first extracting at least the code you touch (see [07-quality-and-refactoring.md](./07-quality-and-refactoring.md)).
3. When a file passes its target, you SHOULD plan the split before it reaches the hard limit.
4. Splitting MUST follow responsibility boundaries, not arbitrary line ranges (`EmployeeService` → `EmployeeService` + `EmployeeContractService`, never `EmployeeService2`).
5. A justified exception (e.g. a generated schema, a single long state machine table) MUST be recorded in `dev-docs/ai/STANDING_RULES.md` or as an inline comment stating why.

## 4. Extraction strategies (in order of preference)

| Smell | Extract to |
|---|---|
| Validation in controller | Form request / validator / schema (Zod, Pydantic, struct tags) |
| Business rules in controller or model | Service / action / use case class |
| Queries scattered across services | Repository or query object |
| Repeated formatting of output | Resource / transformer / presenter / serializer |
| Side effects (mail, notification, file generation) | Event + listener, or queued job |
| Many `if (type === ...)` branches | Strategy classes or a lookup map |
| Long page template | Partials / child components |

Worked examples: [07-quality-and-refactoring.md](./07-quality-and-refactoring.md).

---

Back to [index](./CODING_STANDARDS.md)
