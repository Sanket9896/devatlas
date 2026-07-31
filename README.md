<div align="center">

# 🗺️ DevAtlas

### Learn Software Engineering Visually.

An interactive learning platform that teaches backend engineering through
animation, visualization and real, runnable code — instead of walls of text.

![Java](https://img.shields.io/badge/Java-17-ED8B00?logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.1-6DB33F?logo=springboot&logoColor=white)
![Vue](https://img.shields.io/badge/Vue-3-4FC08D?logo=vuedotjs&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-5-3178C6?logo=typescript&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue)

</div>

---

## 📌 Project Status

> **Phase 1 — Project Foundation.** In progress.
>
> The repository is being scaffolded. Commands in [Getting Started](#-getting-started)
> become available as Phase 1 lands. See **[ROADMAP.md](ROADMAP.md)** for the full plan
> and what "done" means for each phase.

---

## 🎯 What is DevAtlas?

Most backend learning resources are prose. You read that a `HashMap` degrades to
O(n) on collision, that Spring resolves circular dependencies through a three-level
cache, that a database index is a B+ tree — and you nod, and you forget.

**DevAtlas shows you.**

Every concept is a visual, steppable, interactive model:

- 🎬 **Animated internals** — watch a `HashMap` bucket collide and rehash, step by step
- 🌱 **Spring, made visible** — bean lifecycle, DI graph, and the request pipeline as live diagrams
- 🗄️ **Database intuition** — index traversal, transaction isolation and locking, played out
- 🧩 **Design patterns** — a diagram, a Java implementation, and where it actually shows up
- 🏛️ **Architecture explorer** — trace a request through layered, hexagonal and microservice designs
- 🧠 **Quizzes with real feedback** — spaced, scored, and tracked across sessions

It is **not** a blog, **not** a CRUD demo, and **not** another interview-question dump.

### Why it exists

This is a deliberate deep-dive project: a place to practise Clean Architecture,
learn Vue 3 and Spring Boot properly, take UI/UX seriously, and end up with a
portfolio piece that is genuinely worth opening.

---

## 🏛️ Architecture at a Glance

The single most important decision in this project is **where content lives**.

Interactive visualizations *are code* — Vue components. They cannot be rows in a
database. So DevAtlas draws a hard boundary:

| Concern | Owner | Stored as |
|---|---|---|
| Lesson prose, diagrams, animations, playgrounds | **Frontend** | `.md` + `.vue` files, version-controlled |
| Catalog — modules, lessons, ordering, difficulty, tags | **Backend** | PostgreSQL (seeded via Flyway) |
| Quiz questions **and answer keys** | **Backend** | PostgreSQL — answers never ship to the browser |
| User progress, attempts, scores, bookmarks | **Backend** | PostgreSQL |

The backend owns the **domain** (assessment, progress, catalog integrity).
The frontend owns **delivery** (how a concept is taught and rendered).

```mermaid
flowchart LR
    subgraph FE["Frontend — Vue 3 + TypeScript"]
        C["Lesson content<br/>.md + .vue components"]
        V["Interactive visualizations"]
        S["Pinia stores"]
    end

    subgraph BE["Backend — Spring Boot 3"]
        API["REST API<br/>controllers + DTOs"]
        DOM["Domain services<br/>catalog · quiz · progress"]
        REPO["Repositories — Spring Data JPA"]
    end

    DB[("PostgreSQL<br/>schema owned by Flyway")]

    S -->|"Axios / JSON"| API
    C --- V
    API --> DOM --> REPO --> DB
```

### Interactive playgrounds: a deliberate constraint

DevAtlas playgrounds are **deterministic, pre-baked simulators** — they step through
a modelled execution, they do not compile or run user-submitted code. Executing
arbitrary Java server-side is remote code execution as a product feature, and doing
it safely is a project in its own right. The simulated approach is safer, faster,
and pedagogically better: it can pause, rewind and annotate in ways a real JVM cannot.

---

## 🧰 Tech Stack

**Backend**
Java 17 · Spring Boot 4.1 (Spring Framework 7) · Maven · Spring Web ·
Spring Data JPA / Hibernate 7 · Flyway 12 · PostgreSQL 16 · Bean Validation ·
Lombok · MapStruct · Actuator · SpringDoc OpenAPI 3 · JUnit 5 · Testcontainers 2

**Frontend**
Vue 3 (Composition API, `<script setup>`) · TypeScript · Vite · PrimeVue 4 ·
Tailwind CSS · Pinia · Vue Router · Axios · Vitest

**Infrastructure & tooling**
Docker · Docker Compose · GitHub Actions · VS Code

---

## 📁 Repository Structure

```
DevAtlas/
├── backend/                 # Spring Boot application (Maven)
│   └── src/main/java/...    # feature-based packages, not layer-based
├── frontend/                # Vue 3 + Vite application
│   └── src/
│       ├── features/        # one folder per Atlas module
│       ├── shared/          # reusable components, composables, types
│       └── content/         # lesson content (.md + .vue visualizations)
├── docs/                    # architecture decisions, diagrams, notes
├── docker-compose.yml       # local infrastructure (PostgreSQL, pgAdmin)
├── ROADMAP.md               # phased delivery plan + exit criteria
└── CLAUDE.md                # engineering conventions & working agreement
```

Both backend and frontend are organised **by feature, not by layer** — a change to
"quizzes" touches one folder, not five.

---

## 🚀 Getting Started

### Prerequisites

| Tool | Version | Check |
|---|---|---|
| JDK | 17+ | `java -version` |
| Node.js | 20+ | `node -v` |
| Docker Desktop | with Compose v2 | `docker compose version` |

Maven is not required — the project ships the Maven Wrapper (`./mvnw`).

### 1. Start infrastructure

```bash
docker compose up -d              # PostgreSQL
docker compose ps                 # wait for status: healthy
```

Optional database GUI at <http://localhost:5050>:

```bash
docker compose --profile tools up -d
```

### 2. Run the backend

```bash
cd backend
./mvnw spring-boot:run            # Windows: mvnw.cmd spring-boot:run
```

| Endpoint | URL |
|---|---|
| API base | <http://localhost:8080/api> |
| Swagger UI | <http://localhost:8080/swagger-ui.html> |
| OpenAPI spec | <http://localhost:8080/v3/api-docs> |
| Health | <http://localhost:8080/actuator/health> |

### 3. Run the frontend

```bash
cd frontend
npm install
npm run dev                       # http://localhost:5173
```

---

## ⚙️ Configuration

No secrets are committed. Copy the template and adjust as needed:

```bash
cp .env.example .env
```

Every variable has a working local default, so a fresh clone starts with zero edits.
Port collisions (a Postgres already on `5432`) are resolved by overriding
`POSTGRES_PORT` in `.env` rather than shutting down your local services.

**Spring profiles**

| Profile | Purpose |
|---|---|
| `local` | Default for development — verbose logging, SQL tracing, permissive CORS |
| `docker` | Running inside a container — service-name hostnames |
| `prod` | Production — minimal logging, strict CORS, no stack traces in responses |

---

## 🧪 Testing

```bash
cd backend  && ./mvnw verify      # unit + integration (Testcontainers)
cd frontend && npm run test        # Vitest
```

Integration tests spin up a real PostgreSQL via Testcontainers — the same engine and
version as production. Tests never run against an in-memory database that behaves
differently from the real thing.

---

## 🎨 Design Principles

**Engineering** — Clean Architecture · SOLID · DRY · KISS · feature-based structure ·
constructor injection · DTOs at every boundary · global exception handling ·
validation on all input · structured logging.

**Interface** — a premium SaaS feel: light and dark themes, responsive from phone to
ultrawide, deliberate typography and spacing, smooth purposeful motion, and
accessibility as a requirement rather than a retrofit. Animation always honours
`prefers-reduced-motion`.

---

## 🗺️ Roadmap

Ten phases from foundation to production release — full detail, deliverables and
exit criteria in **[ROADMAP.md](ROADMAP.md)**.

The MVP target is **Phase 1 + Phase 2 (Java Atlas)** finished to a genuinely premium
standard. One excellent module beats eight half-built ones.

---

## 📄 License

MIT — see [LICENSE](LICENSE).
