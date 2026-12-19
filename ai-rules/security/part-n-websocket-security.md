# Part N — WebSocket and Realtime Security

> **Type:** RULE (read-only)
> **Read when:** building realtime features (WebSocket, Server-Sent Events, Laravel Reverb/Echo, Socket.IO, Pusher-compatible servers).

## 1. Rules

| Area | Rule |
|---|---|
| Transport | `wss://` only outside local development |
| Origin | Validate the `Origin` header against an allow-list on the handshake (prevents cross-site WebSocket hijacking) |
| Authentication | Authenticate on the handshake (session cookie or short-lived ticket). Avoid long-lived tokens in query strings (they end up in logs); if a query token is unavoidable, make it single-use and expiring within seconds. |
| Channel authorisation | Private/presence channels authorised server-side per channel and per user (same permission model as Part G) |
| Message authorisation | Every client → server action is checked against permissions, not just the connection |
| Validation | Every message parsed and validated against a schema; unknown types rejected |
| Limits | Max message size, messages per second per connection, connections per user/IP; idle timeout and ping/pong |
| Output | Broadcast payloads contain only data each subscriber may see; no PII beyond need (Part K); clients render with escaping (Part D) |
| Revocation | On logout, role change or account disable, close or re-authorise the user's connections |
| Logging | Connection rejects, authorisation failures and rate-limit hits go to security logs (Part Q) |

## 2. Example (Node `ws`)

```javascript
const wss = new WebSocketServer({ noServer: true, maxPayload: 64 * 1024 });

server.on('upgrade', async (req, socket, head) => {
  if (!ALLOWED_ORIGINS.includes(req.headers.origin)) return socket.destroy();
  const user = await authenticateFromCookie(req);          // session, not query token
  if (!user) return socket.destroy();
  wss.handleUpgrade(req, socket, head, (ws) => wss.emit('connection', ws, user));
});

wss.on('connection', (ws, user) => {
  const limiter = perConnectionLimiter(20);                // 20 msg/s
  ws.on('message', (raw) => {
    if (!limiter.allow()) return ws.close(1008, 'rate limit');
    const msg = schema.safeParse(JSON.parse(raw));          // e.g. zod
    if (!msg.success) return ws.send(JSON.stringify({ error: 'invalid' }));
    if (!can(user, msg.data.action, msg.data.resourceId)) return ws.send(JSON.stringify({ error: 'forbidden' }));
    handle(user, msg.data);
  });
});
```

| Stack | Channel authorisation |
|---|---|
| Laravel Reverb / Echo | `routes/channels.php` callbacks using policies |
| Socket.IO | Middleware on namespace + per-event permission check |
| Go (`gorilla`/`nhooyr`) | Check origin in `Upgrader.CheckOrigin`; auth before upgrade |
| Django Channels | `AuthMiddlewareStack` + consumer-level permission checks |

---
Back to [Security Baseline](./README.md)
