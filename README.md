# Educational Management System (EMS)

[![CI Pipeline](https://github.com/usman2-tech/education-management-system/actions/workflows/ci.yml/badge.svg)](https://github.com/usman2-tech/education-management-system/actions/workflows/ci.yml)
[![Node Version](https://img.shields.io/badge/Node.js-v20.18.0_LTS-green.svg)](https://nodejs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.5-blue.svg)](https://www.typescriptlang.org/)
[![Next.js](https://img.shields.io/badge/Next.js-14.2-black.svg)](https://nextjs.org/)
[![NestJS](https://img.shields.io/badge/NestJS-10.3-red.svg)](https://nestjs.com/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.111-teal.svg)](https://fastapi.tiangolo.com/)
[![Prisma](https://img.shields.io/badge/Prisma-5.18-indigo.svg)](https://www.prisma.io/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16%2F18_pgvector-blue.svg)](https://www.postgresql.org/)

An enterprise-grade, multi-tenant institutional management platform built with a modular monorepo architecture. Features comprehensive academic operations, automated fee billing, fleet GPS simulation, NFC-based attendance tracking, and agentic AI copilots for teachers, students, and parents powered by Google Gemini.

Designed for reproducible local execution on Windows, Linux, and macOS workstations.

---

## Application Showcase

### Featured: Campus Academic Overview & Operational Control Center
Centralized administrative dashboard displaying real-time campus enrollment, faculty metrics, daily attendance rates, academic performance trends, and department grade distribution.

<p align="center">
  <img src="docs/screenshots/01-admin-academic-dashboard.png" alt="Campus Academic Overview & Administrator Dashboard" width="100%" />
</p>

### Key Modules & Role-Based Workspaces

<table>
  <tr>
    <td width="50%" valign="top">
      <h4>AI Teacher Copilot (Pedagogical Planning)</h4>
      <img src="docs/screenshots/02-ai-teacher-copilot.png" alt="AI Teacher Copilot" width="100%" />
      <p><em>Curriculum-aligned lesson plan generation, assignment rubrics, and automated grading assistance powered by Google Gemini.</em></p>
    </td>
    <td width="50%" valign="top">
      <h4>AI Student Copilot (Socratic Study Companion)</h4>
      <img src="docs/screenshots/03-ai-student-copilot.jpg" alt="AI Student Copilot" width="100%" />
      <p><em>Interactive concept breakdown, practice quiz generation, revision planner, and guided homework hints for students.</em></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h4>Daily Attendance & NFC Gate Management</h4>
      <img src="docs/screenshots/04-attendance-management.png" alt="Attendance Management" width="100%" />
      <p><em>Classroom session roll calls, NFC contactless card gate logs, conflict auditing, and institutional presence analytics.</em></p>
    </td>
    <td width="50%" valign="top">
      <h4>Student Academic Standing & Report Card</h4>
      <img src="docs/screenshots/05-student-grades-report-card.png" alt="Student Report Card" width="100%" />
      <p><em>Cumulative GPA tracking, subject-level grades, continuous assessment trends, and downloadable official report cards.</em></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h4>Student Self-Service: Fees & Invoices</h4>
      <img src="docs/screenshots/06-student-fees-tuition.png" alt="Student Fees and Tuition" width="100%" />
      <p><em>Institutional tuition billing, breakdown of paid vs. outstanding balances, payment receipts, and fee transaction logs.</em></p>
    </td>
    <td width="50%" valign="top">
      <h4>Child School Bus & Live GPS Radar</h4>
      <img src="docs/screenshots/07-child-bus-live-gps.jpg" alt="Live Bus GPS Tracker" width="100%" />
      <p><em>Real-time satellite vehicle tracking, transit stops, arrival ETA, and passenger boarding logs for parents.</em></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h4>Multi-Channel Direct Messaging</h4>
      <img src="docs/screenshots/08-direct-messaging-inbox.png" alt="Direct Messaging Inbox" width="100%" />
      <p><em>Unified communications hub connecting teachers, parents, students, and administration with thread history and unread badges.</em></p>
    </td>
    <td width="50%" valign="top">
      <h4>Interactive Swagger OpenAPI Documentation</h4>
      <img src="docs/assets/screenshots/02-swagger-api-docs.png" alt="Swagger OpenAPI Documentation" width="100%" />
      <p><em>Full REST API contract specifications covering 24+ domain controllers, authentication schemas, and microservice endpoints.</em></p>
    </td>
  </tr>
</table>

---

## System Architecture

```mermaid
flowchart TD
    Client["Modern Web Client (Next.js 14 App Router)<br/>Port 3000"]
    
    subgraph Monorepo["Enterprise Monorepo"]
        Gateway["NestJS API Gateway & Core Domain Services<br/>Port 4000"]
        Contracts["@ems/contracts<br/>Shared DTOs & Schemas"]
        AI["FastAPI AI Microservice<br/>Port 8000"]
        
        Gateway --> Contracts
        Client --> Contracts
        Gateway -->|Internal HTTP + Shared Secret| AI
    end
    
    subgraph DataTier["Data & Cache Tier"]
        DB[("PostgreSQL 16/18 + pgvector<br/>Port 5432/5433/5434")]
        Redis[("Redis 7 (Pub/Sub & Cache)<br/>Port 6379")]
    end
    
    subgraph ExternalServices["External Integrations"]
        Gemini["Google Gemini 3.8 Flash<br/>(With Offline Mock Fallback)"]
    end
    
    Client -->|REST & WebSockets| Gateway
    Gateway -->|Prisma ORM| DB
    Gateway -->|IORedis & BullMQ| Redis
    AI -->|Google GenAI SDK| Gemini
```

---

## Core Capabilities & Modules

1. **Multi-Tenant Governance:** Complete school-level data isolation (`schoolId` enforced across all relational tables), academic year transitions, terms, and departments.
2. **Role-Based Access Control (RBAC):** Seven discrete user roles with granular permission guards: Platform Admin, School Admin, Teacher, Student, Parent, Transport Driver, and Librarian.
3. **Academic Structure & Timetables:** Class sections, course catalogs, weekly timetable schedules, and room assignment clash prevention.
4. **Attendance & NFC Gate Simulation:** Daily homeroom sessions, subject-level roll calls, and simulated contactless card gate swipes.
5. **Continuous Assessment & Gradebook:** Weighted grade components, report cards, class rankings, and academic performance distribution graphs.
6. **Student Fee Billing & Invoicing:** Flexible tuition structures, installment plans, partial payments, receipts, and parent financial ledgers.
7. **Fleet Transport & Live GPS Tracking:** Vehicle tracking, bus routes, passenger rosters, and simulated driver telemetry.
8. **Circulation Library Management:** Book catalog indexing, barcode tracking, borrowing rules, and overdue fine tracking.
9. **Direct Messaging & Automated Notifications:** In-app conversation threads, institutional broadcasts, and automated parental attendance alerts.
10. **Agentic AI Copilots:**
    - **Teacher Copilot:** Lesson planning, assessment generator, rubrics, and parent advisory drafts.
    - **Student Tutor:** Socratic homework assistance grounded in class syllabi.
    - **Parent Assistant:** Explains academic performance, attendance records, and institutional policies.
    - *Offline Mode:* Operates out-of-the-box with deterministic mock responses when no Gemini API key is configured.

---

## Technology Stack

- **Frontend:** Next.js 14 (App Router), React 18, Tailwind CSS, Lucide Icons.
- **Backend:** NestJS 10, TypeScript 5.5, Passport JWT, Class Validator, Swagger OpenAPI.
- **AI Microservice:** Python 3.11/3.14, FastAPI, Pydantic v2, Google GenAI SDK, Uvicorn.
- **Database & Cache:** PostgreSQL 16/18 with `pgvector`, Prisma ORM 5.18, Redis 7.
- **Tooling & Orchestration:** Docker Compose, GitHub Actions, PowerShell & POSIX Bash scripts.

---

## Local Installation Guide

### Method A: Docker Compose (Recommended)

Requires only **Docker** and **Docker Compose** installed.

```bash
# 1. Clone repository
git clone https://github.com/usman2-tech/education-management-system.git
cd education-management-system

# 2. Configure environment template
cp .env.example .env

# 3. Build and launch all containerized services
docker compose up --build

# 4. Access the web application: http://localhost:3000
# 5. Access Swagger API docs:     http://localhost:4000/api/docs
```
*(To stop the application while preserving database records in Docker volumes, run `docker compose down`.)*

> [!NOTE]
> *Docker Runtime Verification Status:* Statically validated. On the developer workstation, runtime verification is pending Docker Desktop installation due to local disk space constraints.

---

### Method B: Manual Bare-Metal Installation (Fully Verified on Windows 11)

#### 1. Prerequisites
- **Node.js:** `>= 20.18.0 LTS`
- **npm:** `>= 10.8.2`
- **Python:** `3.10` - `3.14`
- **PostgreSQL:** Version 16 or 18 (listening on port 5433 or 5432)
- **Redis:** Version 7.x (optional for basic UI evaluation, recommended for websockets)

#### 2. Installation Steps
```bash
# 1. Clone the repository
git clone https://github.com/usman2-tech/education-management-system.git
cd education-management-system

# 2. Install monorepo dependencies
npm install

# 3. Setup Python virtual environment for AI microservice
# On Windows (PowerShell):
cd apps/ai-service
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
cd ../..

# On Linux / macOS (Bash):
cd apps/ai-service
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cd ../..

# 4. Copy environment templates
cp .env.example .env
cp apps/web/.env.example apps/web/.env.local
cp apps/api/.env.example apps/api/.env
cp apps/ai-service/.env.example apps/ai-service/.env

# 5. Build packages, deploy migrations & seed database
npm run build:packages
npm run prisma:generate --workspace=apps/api
npm run prisma:deploy
npm run prisma:seed --workspace=apps/api
```

#### 3. Start Application Services
**Using Windows Automation Scripts:**
```powershell
# Start all services in the background:
.\scripts\start-local.ps1

# Verify runtime health across all tiers:
.\scripts\check-health.ps1

# Stop services safely when finished:
.\scripts\stop-local.ps1
```

**Using Linux / macOS Scripts:**
```bash
chmod +x scripts/*.sh
./scripts/start-local.sh
./scripts/check-health.sh
./scripts/stop-local.sh
```

---

## Demonstration Login Accounts

All demonstration fixtures use the common password: `Password123!`

| Role | Email Address | Primary Capabilities |
|---|---|---|
| **Platform Administrator** | `platform.admin@ems.local` | Multi-school governance, tenant creation, billing |
| **School Administrator** | `admin@stjude.ems.local` | School administration, staff records, admissions |
| **Teacher** | `teacher@stjude.ems.local` | Gradebook, attendance, lesson plans, AI Copilot |
| **Student** | `student@stjude.ems.local` | Timetables, assignments, homework, AI Tutor |
| **Parent / Guardian** | `parent@stjude.ems.local` | Children progress tracking, fee payments, AI Assistant |
| **Transport Driver** | `driver@stjude.ems.local` | Vehicle tracking, passenger list, GPS simulator |
| **Librarian** | `librarian@stjude.ems.local` | Book cataloging, circulation, returns |

---

## Testing & Quality Assurance

```bash
# 1. Run all NestJS backend unit and integration tests (245 tests)
npm run test --prefix apps/api

# 2. Run FastAPI AI microservice tests (22 tests)
cd apps/ai-service && pytest tests

# 3. Run monorepo TypeScript typechecking
npm run lint

# 4. Run production builds
npm run build
```

---

## Known Limitations

1. **Docker Execution on Host:** Docker configurations (`docker-compose.yml`, multi-stage `Dockerfile`s, `.dockerignore`) are statically validated; runtime execution on the author's primary workstation was constrained by available disk space.
2. **AI Provider:** Defaults to offline deterministic mock mode. A valid Google AI Studio API key (`GEMINI_API_KEY`) is required for live generative responses.
3. **SMS / Email Gateways:** Communication alerts are delivered in-app; external Twilio SMS and SendGrid SMTP integration require user-provided credentials.

---

## License

This project is released under the [MIT License](LICENSE).
