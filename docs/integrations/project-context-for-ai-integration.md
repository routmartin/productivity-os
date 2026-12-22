# Productivity OS — Project Context for AI Integration (GenKit + A2UI)

> Purpose of this document: give an AI assistant (e.g. ChatGPT) everything it
> needs to understand the product, its architecture, and its existing
> boundaries, so it can propose a concrete plan for integrating **Google GenKit**
> and **A2UI** (agent-to-user-interface) into a usable mobile experience.
>
> This document describes the project as-is. It does not prescribe the GenKit /
> A2UI solution — that is the analysis you are asking for.

---

## 1. What the product is

**Productivity OS** is a *Personal Productivity OS* — a server-persisted,
multi-device app that helps a user:

1. Know what matters.
2. Plan ahead.
3. Decide what to do next.
4. Focus on meaningful work.
5. Measure real progress.
6. Learn from their behavior.
7. Improve their planning over time.

It is explicitly **not** a generic project-management tool, a social network, a
gamified system, or a calendar replacement.

### The product promise (what the app answers on open)

1. What am I trying to achieve?
2. What matters today?
3. What should I do next?
4. Am I making progress?
5. What should I change?

### Product principles (these constrain every AI feature)

1. Outcomes over activity.
2. Focus over task volume.
3. Planning over reacting.
4. Reality over optimism.
5. Progress over completion.
6. Reflection over guilt.
7. Automation over administration.
8. **AI assists judgment** — AI should help the user think and decide, **not**
   silently make important decisions.

---

## 2. Technology stack (current, deployed)

| Layer | Technology |
|-------|-----------|
| Backend | Spring Boot 3 + Kotlin, **modular monolith** |
| Web frontend | Vue 3 + TypeScript + Pinia + Vite (SPA) |
| Mobile | SwiftUI (native iOS), plus a Mac companion and Live Activities |
| Database | PostgreSQL (hosted on **Neon**), schema managed by **Flyway** |
| Auth | Spring Security: password auth, short-lived JWT access tokens, rotating refresh tokens, plus QR-based device auth for iOS |
| API style | REST over HTTP, JSON, under `/api/v1` (no GraphQL/tRPC) |
| Build | Gradle (backend), pnpm + Vite (web), Swift Package Manager (iOS) |

**Deployment (currently live):**
- Frontend → Vercel
- Backend → Google Cloud Run
- Database → Neon PostgreSQL

---

## 3. High-level system architecture

```text
Vue 3 SPA (TypeScript)  +  SwiftUI iOS app
    |  HTTPS, JSON, /api/v1, Bearer JWT
    v
Spring Boot Modular Monolith
    |
    |-- API layer: thin controllers, boundary validation, error mapping
    |-- Application services: use cases, orchestration, transactions
    |-- Domain modules: business rules and invariants
    |-- Persistence: Spring Data JPA repositories
    |
    v
PostgreSQL (single system of record; Flyway-managed schema)

AI Service (external)
    ^-- domain read models flow OUT; recommendations flow IN;
        the user decides. AI never silently modifies user data.
```

The backend is **one deployable unit** with explicit internal module boundaries
(enforced mechanically, e.g. ArchUnit-style package rules). Each feature is a
small vertical slice respecting those boundaries.

---

## 4. Domain model

The core domain (from `docs/architecture/domain.md`):

- **User** — identity, credentials, profile (including configured IANA
  timezone). Owns everything.
- **Goal** — a meaningful outcome ("Become proficient in Spring Boot").
  Contains Projects.
- **Project** — a body of work; belongs to zero-or-one Goal; contains Tasks.
- **Task** — an actionable unit of work; controlled lifecycle state machine
  (draft → active → completed → soft-deleted → restored); belongs to zero-or-one
  Project; a Task with no Project is an **Inbox** task.
- **Daily Plan** — intended work for a specific calendar day.
- **Daily Top 3** — the day's three highest-priority tasks, as an ordered
  relationship `(user, date, task, position)`. Not a separate Task type.
- **Focus Session** — a timed period working on a Task (start/pause/resume/end).
- **Weekly Review** — reflection over Goals/Projects/Tasks/Plans/Focus.
- **Progress** — a *derived* concept, not stored as arbitrary percentages.

**Relationship summary:**

```text
User
 ├── Goals ──> Projects ──> Tasks
 ├── Inbox Tasks
 ├── Daily Plans ──> Daily Top 3 ──> Tasks
 ├── Focus Sessions ──> Tasks
 └── Weekly Reviews (analyzes the above)
```

---

## 5. REST API surface (what the AI would call or sit behind)

Base path `/api/v1`, Bearer JWT on every request. Modules and their main
operations:

- `auth` — register, login, logout, refresh, password change, QR challenge/exchange
- `users` — profile, timezone
- `goals` — CRUD
- `projects` — CRUD, assign task to project
- `tasks` — CRUD + lifecycle actions (complete, reopen, activate, archive,
  restore, return-to-draft)
- `daily-plan` — per-date plan, capacity, steps (planned work items), habits
- `daily-top-three` — per-date selection, reorder by position
- `focus` — start, pause, resume, end, cancel, active/completed sessions
- `schedule` — daily schedule blueprint, steps, habits toggle, reset

**Important invariants that affect any AI integration:**

- Every query is scoped to the authenticated user; cross-user access is
  rejected without disclosing resource existence. **AI must never leak or mix
  data across users.**
- All timestamps are UTC instants (`timestamptz`); date-only concepts are
  interpreted in the **user's configured IANA timezone**. Calendar days are
  00:00:00–23:59:59 local. There is no ad-hoc timezone arithmetic anywhere.
- Each use case commits as a single transaction. Optimistic versioning on
  multi-device aggregates (last-write-wins by server receipt time).
- UUID identifiers. Soft delete where specified.

---

## 6. The AI boundary — the single most important constraint

AI is **not a domain module**. It is an *external intelligence service* behind
an explicit boundary. The product works entirely without it. This is the
current, approved state (`docs/specs/ai/ai-management.md`, **Status: Draft**;
Phase 5 of the roadmap has not started).

```text
Domain Data  -->  AI Service  -->  Recommendation  -->  User Decision
```

**Hard constraints on any AI/GenKit feature:**

1. AI recommendations **never silently modify user data**. Every AI-suggested
   change requires explicit user confirmation.
2. Deterministic product behavior is **fully testable without an LLM**.
3. AI operates on **read models flowing out** of the domain; recommendations
   **flow back in**.
4. Domain data passed to AI must be **user-scoped** and never cross user
   boundaries.

**Planned AI capabilities (Phase 5 roadmap, not yet built):**

- Task breakdown (goal/project → smaller tasks)
- Planning recommendations (which tasks to plan for a day)
- Next-action recommendations (what to do next)
- Weekly review analysis
- Progress analysis

**Open questions the project has already identified (your ChatGPT analysis
should answer these):**

1. Which AI provider/model to use?
2. How to structure the AI service boundary (REST endpoint, separate service,
   in-process)?
3. What prompt templates and context windows are needed per capability?
4. Should the AI service access historical data or only current state?
5. How to measure AI recommendation quality?

---

## 7. Frontend (web) structure

`apps/web` — Vue 3 SPA. Pages: Login, Today, Tasks, Projects, Goals, Schedule,
Focus, Settings, ComingSoon. Features live under `src/features/*`, shared code
under `src/lib`, styling under `src/styles`. State via Pinia stores.

---

## 8. Mobile (iOS) structure

`apps/ios` is a Swift Package Manager workspace with three targets:

- **ProductivityOS** — the main SwiftUI app.
  - `Features/` — Authentication, Focus (with Live Activity), Goals, Projects,
    Tasks, Today, Schedule (multiple layout modes), Profile.
  - `Core/Networking/` — a hand-rolled `APIClient` + `APICache` (HTTP cache
    layer), `APIConfiguration`, DTOs, error model, request logging.
  - `Core/Services/` — one service per domain (Auth, Focus, Goal, Project,
    Schedule, Task, TopThree, QR auth).
  - `Core/DesignSystem/` — custom theme, colors, typography, components.
- **MacCompanion** — a macOS companion app for focus state.
- **FocusLiveActivity** — WidgetKit Live Activity for the focus timer.

---

## 9. Roadmap (for context on where AI/mobile sit)

- Phase 0 — SDD foundation (done)
- Phase 1 — Productivity Core: Goals, Projects, Tasks (done)
- Phase 2 — Planning: weekly/daily planning, capacity, priorities, Next Action
- Phase 3 — Execution: focus mode, timer, distraction capture, focus sessions
- Phase 4 — Measurement: goal progress, planned vs actual, focus hours, weekly review
- Phase 5 — **AI** (task breakdown, planning/next-action recommendations,
  weekly review, progress analysis) ← *GenKit lands here*
- Phase 6 — AI Engineering Experiments (agent workflow quality measurement)

---

## 10. Why GenKit + A2UI matters here (framing for the analysis)

Please analyze against these specifics of this repo:

- **Language mismatch:** the backend is **Kotlin/Spring Boot**, but GenKit is
  primarily a **TypeScript** (and Go) framework. Recommend where GenKit should
  live — e.g. a small standalone TypeScript/Go GenKit service behind the
  existing AI boundary, GenKit running in the Vue frontend, or an alternative —
  and the pros/cons for this modular-monolith + REST setup.
- **A2UI is an agent-to-UI protocol** (the agent emits a JSON schema of
  interactive UI components instead of static screens). This repo has a
  **native SwiftUI** iOS app and a **Vue 3** web app — neither is Flutter.
  Analyze how A2UI should be rendered on mobile: add a Flutter surface with the
  A2UI renderer, render A2UI JSON in a web view, or bridge A2UI JSON to native
  SwiftUI components — and which is most realistic for a "product I can use."
- **The AI boundary is sacred:** the design must keep deterministic core
  behavior LLM-free and require explicit user confirmation before any
  AI-suggested mutation (per product principle 8 and `ai-management.md`).
- **Auth + user isolation:** GenKit flows/tools must propagate the authenticated
  user identity and never cross user boundaries.
- **Timezone correctness:** any GenKit reasoning about "today", "this week", or
  deadlines must respect the user's configured IANA timezone.
- **This is also a learning project** (SDD + AI agents). The plan should double
  as a step-by-step GenKit + A2UI learning path, with small vertical slices
  rather than one giant change.

---

## 11. Key architectural decision records (one-line summaries)

- **ADR-001** — Specification-first SDD workflow.
- **ADR-002** — Stack: Spring Boot/Kotlin + Vue 3/TS + PostgreSQL + modular
  monolith + REST.
- **ADR-003** — Persistence: PostgreSQL single source of truth, Flyway, soft
  delete, one transaction per use case, optimistic versioning.
- **ADR-004** — Auth & user isolation: JWT access + rotating refresh tokens,
  identity from security context only.
- **ADR-005** — API architecture: REST conventions, structured error model,
  versioning.
- **ADR-006** — Time & timezone: centralized, no ad-hoc arithmetic.
- **ADR-007** — Package/module layout (module boundaries enforced mechanically).
- **ADR-008** — Focus pause and active-duration semantics.
- **ADR-009** — Widget data sharing (iOS/Mac).
