# 🗺️ DevAtlas — Roadmap

This document is the delivery plan. Each phase has **deliverables** (what gets built)
and **exit criteria** (how we know it is done). A phase is not "done" because the code
compiles — it is done when its exit criteria are demonstrably met.

### Rules of engagement

1. **Phases run in order.** No jumping ahead.
2. **No future features early.** If it belongs to Phase 5, it is not written in Phase 2.
3. **One completed feature beats ten half-built ones.** Depth over breadth, always.
4. **Every phase ends green** — builds pass, tests pass, the app runs.

### MVP definition

> **MVP = Phase 1 + Phase 2**, finished to a genuinely premium standard.

Phases 3–10 are the honest long-term plan, not an MVP commitment. A recruiter who
opens one deep, beautiful, working module is impressed. One who opens eight
half-finished ones closes the tab.

---

## Status Board

| # | Phase | Status |
|---|---|---|
| 1 | Project Foundation | 🟡 In progress |
| 2 | Java Atlas | ⚪ Not started |
| 3 | Spring Atlas | ⚪ Not started |
| 4 | Database Atlas | ⚪ Not started |
| 5 | Kafka + Docker Atlas | ⚪ Not started |
| 6 | Design Patterns | ⚪ Not started |
| 7 | Architecture Explorer | ⚪ Not started |
| 8 | Interview Atlas | ⚪ Not started |
| 9 | Project Polish | ⚪ Not started |
| 10 | Production Release | ⚪ Not started |

Legend: ⚪ Not started · 🟡 In progress · 🟢 Complete

---

## Phase 1 — Project Foundation

**Goal:** a running, empty-but-correct full stack. Nothing to learn from yet, but every
future feature slots straight in.

### Deliverables

**Infrastructure**
- `docker-compose.yml` — PostgreSQL 16 with healthcheck and named volume; pgAdmin behind a `tools` profile
- `.env.example` with working local defaults for every variable

**Backend**
- Spring Boot 3 project via Maven Wrapper — Web, JPA, Validation, Flyway, Actuator, Lombok, MapStruct, SpringDoc
- Feature-based package structure (`catalog/`, `progress/`, `quiz/`, `common/`)
- Profile-based configuration: `local`, `docker`, `prod`
- Flyway baseline migration (`V1__baseline.sql`), `ddl-auto: validate`
- `GlobalExceptionHandler` returning **RFC 7807 Problem Details**
- Structured logging with correlation IDs (SLF4J + MDC)
- OpenAPI 3 via SpringDoc, Swagger UI enabled outside `prod`
- Actuator health, info and metrics
- One smoke integration test using Testcontainers

**Frontend**
- Vue 3 + TypeScript + Vite scaffold with path aliases (`@/`)
- PrimeVue 4 (styled mode, design tokens) + Tailwind CSS, layers configured so neither library wins arbitrary specificity fights
- Dark/light theme toggle with a **single** source of truth, persisted, respecting OS preference
- Vue Router with layout-based routing; Pinia store setup
- Axios client: base URL from env, interceptors for errors and correlation IDs
- Shared app shell — header, sidebar, footer, responsive at every breakpoint
- Global `prefers-reduced-motion` handling
- ESLint + Prettier + `vue-tsc` type checking; one Vitest smoke test

**Tooling**
- GitHub Actions CI: build + test both halves on every push
- `docs/adr/` seeded with the content-boundary decision record

### Exit criteria

- [ ] `docker compose up -d` → Postgres reports **healthy**
- [ ] Backend starts clean; Flyway applies the baseline; **zero** startup warnings
- [ ] Swagger UI loads and lists endpoints
- [ ] `/actuator/health` returns `UP` including the DB component
- [ ] Frontend builds and runs; theme toggle works and survives reload
- [ ] Frontend reaches the backend through the Axios client with no CORS errors
- [ ] `./mvnw verify` and `npm run test` both pass
- [ ] CI is green on `main`

### Explicitly out of scope
Authentication · learning content · any Atlas module · production Dockerfiles

---

## Phase 2 — Java Atlas

**Goal:** the flagship module. This is what people are shown first, so it sets the
quality bar for everything after it.

### Deliverables

- **Content architecture proven end-to-end:** catalog metadata in Postgres, lesson bodies as `.md`, visualizations as `.vue` — one lesson working through the entire pipeline before scaling out
- **Collections deep-dive** — animated internals of `ArrayList` growth, `HashMap` hashing → bucketing → collision → treeify, `LinkedList` traversal cost
- **Memory & JVM** — heap vs stack, object lifecycle, generational GC phases as an animation
- **Concurrency** — thread lifecycle, `synchronized` vs `Lock`, a visualized deadlock, the executor model
- **Streams** — a pipeline visualizer showing lazy evaluation and short-circuiting operation by operation
- **Quiz engine v1** — questions and answer keys server-side, scoring server-side, anonymous progress via a device key (auth-ready, no auth yet)
- Reusable `<CodeBlock>`, `<StepPlayer>`, `<ConceptCard>`, `<DiagramCanvas>` primitives that Phases 3–8 build on

### Exit criteria

- [ ] A visitor can complete a full lesson: read → visualize → quiz → see score
- [ ] Progress persists across reloads and browser restarts
- [ ] Every visualization is responsive and keyboard-navigable
- [ ] Every animation is skippable and honours `prefers-reduced-motion`
- [ ] Quiz answer keys are **never** present in any network response before submission
- [ ] Lighthouse: Performance ≥ 90, Accessibility ≥ 95

---

## Phase 3 — Spring Atlas

**Goal:** make the framework's magic visible.

### Deliverables
- IoC container and bean lifecycle, phase by phase
- Dependency injection graph, rendered from a real example — including circular-dependency resolution
- Request pipeline: filter chain → `DispatcherServlet` → handler mapping → interceptors → controller → view/response
- Transaction propagation and isolation, visualized
- AOP: proxy creation and advice ordering
- Spring Boot auto-configuration: how a starter decides what to configure

### Exit criteria
- [ ] Every diagram maps to real, inspectable code in this repository
- [ ] Reuses Phase 2 primitives — no forked component variants

---

## Phase 4 — Database Atlas

**Goal:** replace database folklore with mental models.

### Deliverables
- Index internals — B+ tree traversal, and why a leading-column mismatch skips the index
- Query planning — the same query with and without an index, side by side
- Transaction isolation levels, with dirty read / non-repeatable read / phantom read demonstrated
- Locking and deadlock visualization
- N+1 query problem: reproduced, then fixed with fetch joins and `@EntityGraph`
- Connection pooling (HikariCP) under simulated load

### Exit criteria
- [ ] Every claim is backed by a real `EXPLAIN ANALYZE` output captured from the project's own Postgres

---

## Phase 5 — Kafka + Docker Atlas

**Goal:** distributed-systems intuition without distributed-systems pain.

### Deliverables
- Kafka: topics, partitions, offsets, consumer groups and rebalancing — animated
- Delivery semantics: at-most-once vs at-least-once vs exactly-once, shown failing and succeeding
- Docker: image layers, build cache, container lifecycle, networking, volumes
- Compose orchestration walkthrough using this repository's own file
- Kafka broker added to `docker-compose.yml` behind a **`kafka` profile** so daily startup stays light

### Exit criteria
- [ ] `docker compose up -d` remains lightweight — no broker unless the profile is requested
- [ ] Concepts are demonstrable against the real broker, not only simulated

---

## Phase 6 — Design Patterns

**Goal:** patterns as tools with trade-offs, not as a vocabulary quiz.

### Deliverables
- Creational, structural and behavioural patterns, each with: an animated diagram, a real Java implementation, a real Spring/JDK sighting, and an honest "when NOT to use this"
- Anti-patterns and over-engineering, called out explicitly
- Side-by-side comparison of patterns that solve overlapping problems

### Exit criteria
- [ ] Every pattern cites at least one genuine occurrence in the JDK or Spring source
- [ ] Every pattern has a documented cost, not only a benefit

---

## Phase 7 — Architecture Explorer

**Goal:** the interactive centrepiece.

### Deliverables
- Trace a single request through layered, hexagonal, clean and microservice architectures — the same request, four designs
- Interactive comparison across coupling, testability, deployment and operational cost
- Scaling scenarios: what breaks first, and at what load
- Trade-off matrix driven by real constraints (team size, latency budget, consistency needs)

### Exit criteria
- [ ] A visitor can articulate *why* they would choose one architecture over another after using it

---

## Phase 8 — Interview Atlas

**Goal:** interview preparation that teaches understanding rather than answers.

### Deliverables
- Concept-linked question bank — every question deep-links to the lesson that explains it
- Spaced-repetition review queue driven by the Phase 2 quiz engine
- System design scenarios with progressive-reveal solutions
- Personal weak-area dashboard derived from real attempt history

### Exit criteria
- [ ] No question exists without a linked concept — this is not an answer dump

---

## Phase 9 — Project Polish

**Goal:** the difference between "a project" and "a product".

### Deliverables
- Full accessibility audit — keyboard navigation, screen reader, colour contrast, focus management
- Performance: code splitting, lazy-loaded routes, asset optimisation, bundle-size budget
- Error states, empty states, loading skeletons, offline handling
- Motion and interaction polish pass
- SEO and social preview metadata
- Screenshots and a demo GIF added to the README

### Exit criteria
- [ ] Lighthouse ≥ 95 across all four categories
- [ ] Zero critical or serious axe-core violations
- [ ] Fully usable via keyboard alone, start to finish

---

## Phase 10 — Production Release

**Goal:** deployed, observable, and honestly documented.

### Deliverables
- Multi-stage production Dockerfiles for backend and frontend
- `full` profile in `docker-compose.yml` — the entire stack in containers
- Production Spring profile hardening: strict CORS, no stack traces in responses, actuator endpoints locked down
- CI/CD: automated build, test and deploy on `main`
- Structured JSON logging and metrics wired for a real environment
- Live deployment with a public URL
- Architecture Decision Records completed in `docs/adr/`
- `CONTRIBUTING.md` and `LICENSE`

### Exit criteria
- [ ] A stranger can clone the repo and run the full stack with one command
- [ ] The live URL works and stays up
- [ ] No secrets in git history

---

## Deferred — decided against, or awaiting a decision

Recorded so they are not silently forgotten:

| Item | Status | Reasoning |
|---|---|---|
| Authentication (JWT / OAuth2) | **Deferred** | Nothing needs it before progress becomes cross-device. `owner_key` is modelled from Phase 2 so adding it is not a rewrite. |
| Real Java code execution | **Rejected** | Server-side execution of user code is RCE as a feature. Pre-baked simulators teach better and carry no attack surface. |
| Admin CMS for content | **Rejected** | Content is code — `.md` and `.vue` in git. Version control, code review and hot reload beat any CRUD editor. |
| Multi-user social features | **Out of scope** | Not aligned with the learning goals of this project. |
| Java 21 upgrade | **Open** | Straightforward later. No benefit now; JDK 17 is installed and is the Spring Boot 3 baseline. |
| Mobile app | **Out of scope** | The responsive web app covers the need. |
