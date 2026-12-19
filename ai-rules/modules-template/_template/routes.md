# Routes — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/routes.md`
> Update when a route, its middleware or its permission changes.

**Route file:** `{routes/modules/{module}.php}` ({repo})

## Groups

| Group | Prefix | Middleware | Name prefix |
|---|---|---|---|
| web | `/{prefix}` | `auth`, `{permission}` | `{module}.` |
| api | `/api/v1/{prefix}` | `auth:{guard}`, `throttle:api` | `api.{module}.` |

## Endpoints

| Method | URI | Name | Handler | Permission | Notes |
|---|---|---|---|---|---|
| GET | `/{prefix}` | `{module}.index` | `{Controller}@index` | `{module}.view` | list, server-side paging |
| GET | `/{prefix}/create` | `{module}.create` | `{Controller}@create` | `{module}.create` | |
| POST | `/{prefix}` | `{module}.store` | `{Controller}@store` | `{module}.create` | |
| GET | `/{prefix}/{uuid}` | `{module}.show` | `{Controller}@show` | `{module}.view` | object-level check |
| GET | `/{prefix}/{uuid}/edit` | `{module}.edit` | `{Controller}@edit` | `{module}.update` | |
| PUT | `/{prefix}/{uuid}` | `{module}.update` | `{Controller}@update` | `{module}.update` | |
| DELETE | `/{prefix}/{uuid}` | `{module}.destroy` | `{Controller}@destroy` | `{module}.delete` | soft delete, confirmation |

## Special routes

| Method | URI | Name | Handler | Purpose |
|---|---|---|---|---|
| GET | `/{prefix}/data` | `{module}.data` | `{Controller}@data` | data table source |
| POST | `/{prefix}/import` | `{module}.import` | `{Controller}@import` | import (throttled) |
| GET | `/{prefix}/import/template` | `{module}.import.template` | `{Controller}@template` | import template + example |
| GET | `/{prefix}/export` | `{module}.export` | `{Controller}@export` | export (audited) |
| GET | `/{prefix}/{uuid}/files/{file}` | `{module}.file` | `{Controller}@file` | authorised file preview |
