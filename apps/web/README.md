# Productivity OS — Web (`apps/web`)

Vue 3 + TypeScript + Vite frontend (ADR-002). Dark-first "Calm Command
Center" design.

## Run

```bash
pnpm install
pnpm dev        # http://localhost:5173
```

Every feature calls the real API by default, so the backend must be running
on `localhost:8080`. `make preview` from the repo root starts the database,
API, and web app together. Register an account to sign in.

To run without a backend, use `make web-mock` from the repo root (or
`VITE_USE_MOCK_DATA=true pnpm dev` here). In mock mode, sign in with any
email and a password of 8+ characters.

## Scripts

- `pnpm dev` — Vite dev server (proxies `/api` to `localhost:8080`)
- `pnpm build` — typecheck + production build
- `pnpm typecheck` — vue-tsc
- `pnpm lint` — ESLint (flat config)
- `pnpm preview` — serve the production build

## Structure

```
src/
  app/        router, layouts (shell, sidebar, context panel), panel store
  features/   auth, tasks, planning, focus, ai — each owns its
              types / mock / store / components
  components/ ui (primitives), shared (states: empty, error, skeleton)
  lib/        api client (ADR-005), auth session, utils (date, duration)
  pages/      route-level pages (Login, Today, ComingSoon)
  styles/     design tokens + base styles
```

## Notes

- Mock data is opt-in (`src/lib/mock.ts`): `VITE_USE_MOCK_DATA=true` mocks
  every feature, and `VITE_USE_MOCK_{FEATURE}=true` mocks one, e.g.
  `VITE_USE_MOCK_AUTH=true`.
- Today states can be previewed via `?preview=loading|error|empty`.
