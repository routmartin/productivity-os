# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

`AGENTS.md` (imported above) holds the binding workflow rules: spec before implementation, human approval gate, source-of-truth order, completion report. This file covers commands and architecture only.

The role definitions and skills that `AGENTS.md` refers to live in `.agents/agents/*.md` and `.agents/skills/*/SKILL.md`. Claude Code does not load that directory automatically, so read the relevant file when taking on a role.

## Commands

Root `Makefile` targets wrap most flows; run from the repo root unless noted.

### API (`apps/api`: Kotlin, Spring Boot 3.3, JDK 21)

```bash
make run                 # Postgres (docker compose) + bootRun, opens Swagger at :8080/docs
make build               # compile main + test sources only
./gradlew :apps:api:test
./gradlew :apps:api:test --tests 'com.productivityos.task.TaskTest'   # one class
./gradlew :apps:api:test --tests '*ArchitectureTest'                  # module boundaries
```

Only `ApplicationContextTest` needs Docker: Testcontainers starts its own Postgres, and this is the only test that applies the Flyway migrations. The rest are plain unit tests. If Docker is down, an `ApplicationContextTest > initializationError` failure is environmental, but new migrations are then unverified.

There is no Kotlin linter configured.

### Web (`apps/web`: Vue 3, TypeScript, Pinia, Vite; pnpm)

```bash
pnpm dev                 # :5173, proxies /api to localhost:8080
pnpm typecheck && pnpm lint
pnpm test:unit
pnpm vitest run src/features/tasks/__tests__/TaskBoard.spec.ts   # one file
pnpm vitest run -t 'AC-010'                                      # by test name
```

From the root: `make preview` runs DB + API + web against the real backend; `make web-mock` runs the web app with mock data and no backend.

Vitest runs in the Node environment (no jsdom). Component tests render with `createSSRApp` + `renderToString`, so there is no DOM or event simulation; put interaction logic in stores or composables to test it.

### iOS and macOS (`apps/ios`: SwiftUI, iOS 17 / macOS 14)

```bash
swift test --package-path apps/ios
swift test --package-path apps/ios --filter TasksViewModelTests   # one class
cd apps/ios && make run [SIMULATOR="iPhone 16 Pro"]               # build, install, launch
cd apps/ios && make build                                         # xcodebuild for simulator
./scripts/build-mac.sh [release]                                  # menu-bar companion .app bundle
```

`swift test` excludes `App/ProductivityOSApp.swift` and does not build the widget extension, so also run `make build` after touching those.

### Release

`make deploy-check` validates the config; `make deploy-api` builds the **current working tree** and deploys it to production Cloud Run. Pushing to `main` deploys the web app through Vercel. There is no CI.

## Architecture

Three clients (Vue web, iOS app, macOS menu-bar companion) share one REST API under `/api/v1`, backed by a modular monolith and PostgreSQL. The API contract is maintained by hand on each side: a DTO change means updating the Kotlin `dto/`, the web feature's `api-types.ts`, and the iOS `Models/` or `APIDTOs.swift`.

ADRs in `docs/decisions/` explain the constraints below; code comments cite them, along with plan numbers and acceptance criteria (`AC-xxx`).

### API

Each feature package under `com.productivityos` (`user`, `auth`, `task`, `project`, `goal`, `focus`, `dailyplan`, `topthree`, `schedule`) is split into `controller/ service/ domain/ persistence/ dto/ exception/`. `api/` and `config/` are shared.

- **Module boundaries are tested.** `ArchitectureTest` lists the allowed cross-module dependencies. `domain/` may depend only on other domain code and the JDK; controllers may not touch `domain/` or `persistence/`. The `task` and `project` cycle is known and frozen.
- **Cross-module effects use Spring events.** Services publish events such as `TaskCompletedEvent` and `GoalDeletedEvent`; `@EventListener`s in `dailyplan`, `focus`, `topthree` and `project` react. They run synchronously in the publisher's transaction, so a listener that throws vetoes the operation (`GoalSyncService` blocks goal completion this way).
- **Lifecycle rules live in the domain classes.** A service loads the entity, calls the transition on `entity.toDomain()` to validate it, then copies the new state back to the entity. Transitions are exposed as `POST /{id}/completion`-style endpoints, not status updates.
- **Error mapping.** `require(...)` / `IllegalArgumentException` becomes **409 CONFLICT**, not 400. Request validation annotations produce `VALIDATION_ERROR`. New exception types need a handler in `GlobalExceptionHandler`, otherwise they return 500.
- **User isolation.** Identity comes from `CurrentUser` (the JWT), never from the request. Every repository query must filter by user id, and by `deletedAt IS NULL` for soft-deleted entities.
- **Time.** In services, inject `Clock` rather than calling `Instant.now()`. Use `UserTimezoneService.today(userId)` for calendar days. Timestamps are UTC `Instant`s; day concepts are `LocalDate` in the user's timezone.
- **Schema.** Flyway migrations in `src/main/resources/db/migration` are the schema of record and Hibernate only validates against them. Add a new `V<n>__*.sql`; never edit an applied one.
- `GET /schedule/{date}` writes: it seeds a default habit blueprint when the user has no habits.

`apps/api/bin/`, if present, is IDE build output containing stale copies of the sources. Ignore it in searches and edit only `src/`.

### Web

`src/features/<name>/` owns its `api.ts`, `api-types.ts` (wire types and mappers), `types.ts` (UI types), Pinia store, `mock.ts` and components. `src/pages/` holds the route-level views. Today and Schedule both live in `features/planning`, with separate stores.

- All HTTP goes through `lib/api/client.ts`, which attaches the bearer token and handles 401s with a single shared refresh and one retry. Token and session handlers are wired in `main.ts`.
- Features use the real API by default. Mocks are opt-in through `useMock('<FEATURE>')` (`VITE_USE_MOCK_DATA=true` for all, `VITE_USE_MOCK_TASKS=true` for one). The schedule store is the exception: it has no `useMock` flag and falls back to a mock graph when loading fails, so a populated Schedule page does not prove the API call worked.
- Compute "today" with `toISODateInZone` and the user's profile timezone, not the browser's date.

### iOS and macOS

Data flows one way: `APIClient` → `Core/Services` → `@Observable` view models → views. `apps/ios/ARCHITECTURE.md` has the full diagrams.

- **The app talks to production by default.** `APIConfiguration.shared` uses `.production`; switch it to `.development` for a local API, and do not commit that change.
- `APIClient` mirrors the web client's refresh behaviour; keep the two in step. Tests inject `MockAPIClient` through the `APIRequesting` protocol.
- `APICache` holds GET responses with per-resource TTLs. Any new mutation must evict the affected path prefixes, or screens show stale data.
- The same sources build two ways: `Package.swift` (tests, macOS companion) picks up files by folder, but `ProductivityOS.xcodeproj` lists files explicitly. A new Swift file must also be added to the Xcode project, or `swift test` passes while the app build fails.
- Widgets never call the API or hold tokens. The app writes a snapshot to the App Group through `FocusWidgetPublisher`, using the types in `Shared/FocusWidgetShared.swift` (ADR-009).

## Docs

Specs are in `docs/specs/`, plans in `docs/plans/` (numbered). Their READMEs contain the templates and the spec lifecycle. When code and an approved spec disagree, classify it as a defect (fix the code) or an intended change (amend the spec with human approval), and keep AC ids stable.
