# CLAUDE.md — Engineering Conventions & Working Agreement

Guidance for Claude Code (and any engineer, human or otherwise) working in this
repository. Read this before writing code.

---

## 1. What this project is

**DevAtlas** — an interactive platform that teaches backend engineering through
visualization and animation. Not a blog, not a CRUD demo, not an interview-question dump.

Built for real learning outcomes: Clean Architecture in practice, Vue 3 in depth,
Spring Boot in depth, serious UI/UX, and a portfolio piece worth opening.

Delivery plan and phase status: **[ROADMAP.md](ROADMAP.md)**.

---

## 2. Non-negotiable architectural decisions

These are settled. Do not re-litigate them mid-task; if one genuinely needs to change,
raise it explicitly and write an ADR.

### 2.1 The content boundary

Interactive visualizations **are code**. They live in the frontend as components, never
as rows in a database.

| Concern | Owner | Stored as |
|---|---|---|
| Lesson prose, diagrams, animations, playgrounds | Frontend | `.md` + `.vue`, in git |
| Catalog — modules, lessons, ordering, difficulty, tags | Backend | PostgreSQL, seeded by Flyway |
| Quiz questions **and answer keys** | Backend | PostgreSQL — keys never leave the server before submission |
| User progress, attempts, scores, bookmarks | Backend | PostgreSQL |

The backend owns the **domain**. The frontend owns **delivery**.

### 2.2 Flyway owns the schema

`spring.jpa.hibernate.ddl-auto` is **`validate`**. Never `update`, never `create`.
Schema changes are new, forward-only, never-edited migration files. A migration that
has run on any machine is immutable.

### 2.3 Playgrounds simulate, they do not execute

No user-supplied code is ever compiled or run server-side. Playgrounds are
deterministic, pre-baked step-through simulators. This is a security boundary,
not a convenience.

### 2.4 Auth is deferred, but identity is modelled

No authentication until it is genuinely needed. Progress-owning entities carry an
`owner_key` from day one, backed by an anonymous device key. When auth arrives it
populates that column — no rewrite.

### 2.5 Docker runs infrastructure, not the app (in development)

Postgres in a container; backend and frontend run natively so DevTools restart and
Vite HMR keep the feedback loop at seconds. Full containerisation ships in Phase 10
behind a `full` profile.

---

## 3. Tech stack

**Backend** — Java 17 · Spring Boot 4.1 · Maven (wrapper) · Spring Web · Spring Data JPA ·
Flyway · PostgreSQL 16 · Bean Validation · Lombok · MapStruct 1.6.3 · Actuator ·
SpringDoc OpenAPI 3.x · JUnit 5 · Testcontainers 2.x

**Version traps confirmed against Maven Central — do not "correct" these from memory:**

| Trap | Reality |
|---|---|
| Spring Boot 4 needs Java 21 | **False.** Boot 4 kept the Java 17 baseline. |
| `springdoc-openapi-starter-webmvc-ui` 2.x | 2.x targets Boot 3.x. **Boot 4 needs 3.x.** |
| `org.testcontainers:postgresql` | Renamed in TC 2.x to **`testcontainers-postgresql`** (same for `testcontainers-junit-jupiter`). |
| MapStruct "latest" = 1.7.0.Beta2 | It is a **beta**. Pin **1.6.3**, the newest stable. |
| `flyway-core` alone | Flyway 10+ needs **`flyway-database-postgresql`** too, or it fails at runtime. |

**Frontend** — Vue 3 (`<script setup>`) · TypeScript (strict) · Vite · PrimeVue 4 ·
Tailwind CSS · Pinia · Vue Router · Axios · Vitest

Pin versions deliberately. Verify current versions against official docs before
adding a dependency — do not guess from memory.

---

## 4. Backend conventions

### Structure — by feature, not by layer

```
com.devatlas
├── catalog/          # modules, lessons, ordering
│   ├── api/          # controllers + DTOs (request/response records)
│   ├── domain/       # entities, domain services, business rules
│   ├── repository/   # Spring Data interfaces
│   └── mapper/       # MapStruct mappers
├── quiz/
├── progress/
└── common/           # exception handling, config, cross-cutting concerns
```

A change to "quizzes" touches one folder, not five.

### Rules

- **Constructor injection only.** No `@Autowired` on fields — it hides dependencies and blocks testing. Prefer `@RequiredArgsConstructor` with `final` fields.
- **DTOs at every boundary.** Entities never cross a controller. Requests and responses are Java `record`s.
- **MapStruct for mapping.** No hand-written mappers, no `BeanUtils.copyProperties`.
- **Validate all input.** `@Valid` on request bodies; Bean Validation annotations on DTOs; custom validators when the rule is a domain rule.
- **Global exception handling.** One `@RestControllerAdvice` producing RFC 7807 Problem Details. No `try/catch` swallowing in controllers.
- **Transactions on services, not controllers.** `@Transactional(readOnly = true)` for queries.
- **Logging** — SLF4J via Lombok's `@Slf4j`. Parameterised messages (`log.info("Loaded {} lessons", n)`), never string concatenation. Correlation ID in MDC. Never log secrets or full request bodies.
- **No `Optional` as a parameter or field.** Return type only.
- **Package-private by default.** Public is a deliberate decision.
- **Lombok** — `@Getter`, `@Setter`, `@Builder`, `@RequiredArgsConstructor`, `@Slf4j`. Never `@Data` on JPA entities (its `equals`/`hashCode`/`toString` break lazy loading and identity).

### The Lombok + MapStruct trap

They fight during annotation processing. `maven-compiler-plugin` must declare
`annotationProcessorPaths` explicitly with **Lombok first**, then
`lombok-mapstruct-binding`, then `mapstruct-processor`. Get this right once; when
mappers mysteriously generate empty methods, this is why.

### API design

- Base path `/api`, versioned when a breaking change actually arrives — not pre-emptively
- Plural nouns: `/api/modules`, `/api/modules/{slug}/lessons`
- Correct status codes: `201` + `Location` on create, `204` on delete, `422` for semantic validation failures
- Every endpoint documented via SpringDoc annotations — Swagger is a deliverable, not an afterthought

---

## 5. Frontend conventions

### Structure

```
src/
├── features/            # one folder per Atlas module
│   └── java-atlas/
│       ├── components/
│       ├── composables/
│       ├── stores/
│       └── views/
├── shared/
│   ├── components/      # design-system primitives
│   ├── composables/
│   ├── api/             # Axios client + typed endpoint modules
│   └── types/
├── content/             # lesson content: .md + .vue visualizations
├── layouts/
└── router/
```

### Rules

- **Composition API with `<script setup>`.** No Options API.
- **TypeScript strict.** `any` requires a comment justifying it. API responses are typed at the client boundary.
- **Pinia setup stores** (`defineStore('x', () => {...})`), not option stores.
- **Props down, events up.** No prop mutation. `defineProps<T>()` / `defineEmits<T>()` with types, never runtime declarations.
- **Composables for logic reuse**, components for rendering. If a component exceeds ~200 lines, extract a composable.
- **No business logic in components.** Especially not scoring or answer checking — that is server-side by design.
- **Axios only through the shared client.** No bare `axios.get` in a component.

### Styling

- **Tailwind for layout, spacing, typography.** **PrimeVue for interactive components.** Do not rebuild a component PrimeVue already provides.
- PrimeVue 4 uses design tokens (styled mode), not theme CSS files. CSS layer ordering between Tailwind and PrimeVue must be configured explicitly — this is the most common integration bug.
- **Dark mode has one source of truth** — a root class driving both Tailwind's `dark:` variant and PrimeVue's dark token set. Persisted, defaulting to OS preference.
- No magic numbers. Use the spacing/colour scale.

### Motion & accessibility

- Every animation honours `prefers-reduced-motion` — this is a requirement, not a nicety.
- Every animation is skippable; nothing gates comprehension behind waiting.
- Semantic HTML first, ARIA second. Keyboard reachable, visible focus, contrast checked.
- Interactive visualizations need a non-visual equivalent (text summary or table).

---

## 6. Testing

| Layer | Tool | What it covers |
|---|---|---|
| Backend unit | JUnit 5 + Mockito | Domain logic, in isolation |
| Backend slice | `@WebMvcTest` | Controllers, validation, error mapping |
| Backend integration | Testcontainers + real Postgres | Repositories, migrations, wiring |
| Frontend unit | Vitest | Composables, stores, pure logic |
| Frontend component | Vitest + Testing Library | Rendering and interaction |

Never test against an in-memory database that behaves differently from production.
Test behaviour, not implementation. Coverage is a diagnostic, not a target.

---

## 7. Commands

```bash
# Infrastructure
docker compose up -d                 # Postgres
docker compose --profile tools up -d # + pgAdmin :5050
docker compose down -v               # stop and DESTROY data

# Backend  (from ./backend)
./mvnw spring-boot:run               # Windows: mvnw.cmd
./mvnw verify                        # unit + integration tests
./mvnw flyway:info                   # migration status

# Frontend (from ./frontend)
npm run dev                          # Vite dev server :5173
npm run build                        # type-check + production build
npm run test                         # Vitest
npm run lint
```

---

## 8. How to work in this repository

### Phase discipline
Work only on the current phase in [ROADMAP.md](ROADMAP.md). Do not implement future-phase
features early, however tempting. When a phase's exit criteria are met, verify them
before declaring it done.

### Per-task loop
1. State what is being built, and **why** before **how**
2. Build it — complete, working code
3. Explain the code and the decisions inside it
4. Review your own work; name the trade-offs honestly
5. Suggest improvements and a git commit message
6. **Stop and wait for confirmation** before starting the next task

### Standards
- **No placeholder code.** No `// TODO: implement`, no stub returns, no fake data pretending to be real.
- **No speculative abstraction.** Build for today's requirement. Two occurrences are a coincidence; three are a pattern.
- **Readability over cleverness.** The next reader is the user, learning.
- **If a better approach exists, say so before implementing** — explain the trade-off and let the user decide.
- **Verify before claiming.** "It works" means it was run. If something was not tested, say so plainly.
- Match the surrounding code's style, naming and comment density.

### Commits
Conventional Commits: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, `build:`, `ci:`

Subject in imperative mood, ≤ 72 characters. Body explains **why**, not what — the diff
already shows what. One logical change per commit.

---

## 9. Security baseline

- No secrets in git, ever. `.env` is ignored; `.env.example` carries safe defaults.
- Quiz answer keys never appear in any response before submission — verify this in tests.
- All input validated server-side. Client-side validation is UX, never a control.
- Production profile: no stack traces in responses, strict CORS, actuator locked down.
- Parameterised queries only. No string-concatenated SQL or JPQL.
- Dependencies pinned; no unpinned `latest` tags in production images.
