# Health Checks — {App Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/health-check.md` + `{apps}/deploy/scripts/healthcheck.sh`
> Every deployable app MUST have a health endpoint. It is used by the post-deploy smoke test ([workflow/03-release-sop.md](../../workflow/03-release-sop.md)), the external uptime monitor and container healthchecks.

## 1. Endpoints

| Endpoint | Purpose | Auth | Checks | Response |
|---|---|---|---|---|
| `GET /health` | liveness + version | none | process is up; does **not** touch DB | `200 {"status":"ok","version":"v{X.Y.Z}"}` |
| `GET /health/ready` | readiness | none, or localhost / IP allow-list / token header | DB query (`SELECT 1`), cache ping, queue connection, storage writable | `200` all ok; `503 {"status":"degraded","checks":{"db":"ok","cache":"fail"}}` |

Rules:
- No secrets, hostnames, connection strings, stack traces or library versions in the response (version tag of the app only).
- Fast: < 1 s; timeouts on each dependency check.
- Excluded from rate limiting for the monitor's IP, but not for the world; excluded from session creation and audit logging noise.
- `version` comes from the deployed tag (build-time env such as `APP_VERSION`, or `git describe` written at build), so the smoke test can confirm the right version is live.

## 2. Container healthcheck

```yaml
services:
  app:
    healthcheck:
      test: ["CMD-SHELL", "curl -fsS http://127.0.0.1:{port}/health || exit 1"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 30s
```

## 3. `{apps}/deploy/scripts/healthcheck.sh`

```bash
#!/usr/bin/env bash
# usage: healthcheck.sh https://{domain} v{X.Y.Z}
set -euo pipefail
BASE="${1:?base url}"; EXPECTED="${2:-}"
BODY="$(curl -fsS --max-time 5 "$BASE/health")"
echo "$BODY"
if [ -n "$EXPECTED" ] && ! grep -q "\"version\":\"$EXPECTED\"" <<<"$BODY"; then
  echo "version mismatch: expected $EXPECTED" >&2; exit 1
fi
curl -fsS --max-time 5 -o /dev/null -w "ready: %{http_code}\n" "$BASE/health/ready" || true
```

## 4. Verify

```bash
{APP_DIR}/current/deploy/scripts/healthcheck.sh https://{domain} v{X.Y.Z}
```

Record the endpoint URLs and who monitors them in `prod-docs/docs/operations/health-check.md`.
