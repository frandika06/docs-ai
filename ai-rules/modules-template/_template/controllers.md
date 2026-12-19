# Controllers — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/controllers.md`
> Controllers/handlers stay thin: HTTP in, service call, response out. Update when a controller, action or request class changes.

## Registry

| Controller / handler | Path | Responsibility |
|---|---|---|
| `{Controller}` | `{app/Modules/{Module}/Http/Controllers/…}` | {…} |

## Actions

### `{Controller}`

| Action | Request class | Service call | Response |
|---|---|---|---|
| `index` | — | `{Service}::list()` | view / JSON |
| `store` | `{StoreRequest}` | `{Service}::create()` | redirect + toast / 201 |
| `update` | `{UpdateRequest}` | `{Service}::update()` | redirect / 200 |
| `destroy` | — | `{Service}::delete()` | redirect / 204 |

## Request classes

| Class | Path | Key rules | Authorisation |
|---|---|---|---|
| `{StoreRequest}` | `{…}` | {summary of rules} | {policy / permission} |

## Injected dependencies

| Dependency | Via | Purpose |
|---|---|---|
| `{Service}` | constructor | {…} |
