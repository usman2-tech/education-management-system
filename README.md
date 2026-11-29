# Educational Management System (EMS)

[![CI Pipeline](https://github.com/usman2-tech/education-management-system/actions/workflows/ci.yml/badge.svg)](https://github.com/usman2-tech/education-management-system/actions/workflows/ci.yml)
[![Node Version](https://img.shields.io/badge/Node.js-v20.18.0_LTS-green.svg)](https://nodejs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.5-blue.svg)](https://www.typescriptlang.org/)
[![Next.js](https://img.shields.io/badge/Next.js-14.2-black.svg)](https://nextjs.org/)
[![NestJS](https://img.shields.io/badge/NestJS-10.3-red.svg)](https://nestjs.com/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.111-teal.svg)](https://fastapi.tiangolo.com/)
[![Prisma](https://img.shields.io/badge/Prisma-5.18-indigo.svg)](https://www.prisma.io/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16%2F18_pgvector-blue.svg)](https://www.postgresql.org/)
[![Docker](https://img.shields.io/badge/Docker-Compose_Ready-2496ED.svg)](https://www.docker.com/)

An enterprise-grade, multi-tenant institutional management platform and AI orchestration microservice built within a modular TypeScript/Python monorepo. The system unifies academic administration, student enrollment, daily homeroom attendance with contactless NFC card simulation, continuous assessment gradebooks, automated fee billing, school bus GPS fleet tracking, multi-channel direct messaging, and agentic AI educational copilots powered by Google Gemini (with an offline mock fallback mode).

Designed and verified as a fully portable, reproducible local software engineering portfolio project. Evaluators and recruiters can clone the repository, run automated setup scripts, and test the entire stack locally without requiring cloud infrastructure, proprietary databases, or paid API keys.

---

## Table of Contents

- [1. Application Showcase](#1-application-showcase)
- [2. Project Overview](#2-project-overview)
  - [2.1 The Problem Space & Purpose](#21-the-problem-space--purpose)
  - [2.2 Intended Users & Personas](#22-intended-users--personas)
  - [2.3 Multi-Tenant Institutional Model](#23-multi-tenant-institutional-model)
  - [2.4 Scope of the Proof of Concept (POC)](#24-scope-of-the-proof-of-concept-poc)
- [3. Architecture](#3-architecture)
  - [3.1 High-Level Component Topology](#31-high-level-component-topology)
  - [3.2 Architecture Diagram](#32-architecture-diagram)
  - [3.3 End-to-End Request Lifecycle Trace](#33-end-to-end-request-lifecycle-trace)
  - [3.4 Inter-Service Security & Data Boundaries](#34-inter-service-security--data-boundaries)
- [4. Technology Choices & Technical Rationale](#4-technology-choices--technical-rationale)
- [5. Setup & Installation](#5-setup--installation)
  - [5.1 Prerequisites & Versions](#51-prerequisites--versions)
  - [5.2 Method A: Bare-Metal Installation (Primary / Verified on Windows 11)](#52-method-a-bare-metal-installation-primary--verified-on-windows-11)
  - [5.3 Method B: Docker Compose (Alternative Local Setup)](#53-method-b-docker-compose-alternative-local-setup)
  - [5.4 Method C: Linux / macOS Bash Scripts](#54-method-c-linux--macos-bash-scripts)
- [6. Environment Variables](#6-environment-variables)
  - [6.1 Configuration Variable Reference](#61-configuration-variable-reference)
  - [6.2 Secret Generation](#62-secret-generation)
  - [6.3 AI Mock Mode vs. Live Gemini AI](#63-ai-mock-mode-vs-live-gemini-ai)
- [7. Database Architecture & Migrations](#7-database-architecture--migrations)
  - [7.1 Relational Data Modeling & Extensions](#71-relational-data-modeling--extensions)
  - [7.2 Fresh Database Initialization](#72-fresh-database-initialization)
  - [7.3 Migrations & Idempotent Seeding](#73-migrations--idempotent-seeding)
  - [7.4 Persistence, Backup & Recovery](#74-persistence-backup--recovery)
- [8. Running the Application](#8-running-the-application)
  - [8.1 Quick-Start Automation Scripts](#81-quick-start-automation-scripts)
  - [8.2 Manual Service Startup](#82-manual-service-startup)
  - [8.3 Service Endpoints & Health Verification](#83-service-endpoints--health-verification)
  - [8.4 Application Shutdown & Restart](#84-application-shutdown--restart)
- [9. API Documentation & OpenAPI Explorer](#9-api-documentation--openapi-explorer)
  - [9.1 Interactive Swagger UI](#91-interactive-swagger-ui)
  - [9.2 Implemented API Controllers](#92-implemented-api-controllers)
  - [9.3 Representative API Requests (cURL)](#93-representative-api-requests-curl)
- [10. Demonstration Test Accounts](#10-demonstration-test-accounts)
  - [10.1 Verified Role-Based Credentials](#101-verified-role-based-credentials)
  - [10.2 Multi-School Tenant Isolation Verification](#102-multi-school-tenant-isolation-verification)
- [11. Deployment Architecture (Conceptual)](#11-deployment-architecture-conceptual)
  - [11.1 Local POC vs. Production Deployment](#111-local-poc-vs-production-deployment)
  - [11.2 Ingress, SSL Termination & Containers](#112-ingress-ssl-termination--containers)
  - [11.3 Production CI/CD Pipeline](#113-production-cicd-pipeline)
- [12. Scalability & Performance Strategy](#12-scalability--performance-strategy)
  - [12.1 POC Implementation vs. Proposed Production Scaling](#121-poc-implementation-vs-proposed-production-scaling)
  - [12.2 Database Indexing & Connection Pooling](#122-database-indexing--connection-pooling)
  - [12.3 Caching & Asynchronous Queue Workers](#123-caching--asynchronous-queue-workers)
- [13. Security & Data Governance](#13-security--data-governance)
  - [13.1 Implemented Security Controls](#131-implemented-security-controls)
  - [13.2 Student & AI Data Privacy](#132-student--ai-data-privacy)
  - [13.3 Recommended Production Enhancements](#133-recommended-production-enhancements)
- [14. Testing & Quality Assurance](#14-testing--quality-assurance)
  - [14.1 Verified Automated Test Suites](#141-verified-automated-test-suites)
  - [14.2 Test Execution Commands](#142-test-execution-commands)
  - [14.3 Scope of Testing & Verification Gaps](#143-scope-of-testing--verification-gaps)
- [15. Known Limitations](#15-known-limitations)
- [16. Future Roadmap](#16-future-roadmap)
- [17. License & Credits](#17-license--credits)

---

## 1. Application Showcase

The following views represent authentic interfaces captured directly from the live running application using synthetic demonstration records.

### Featured: Campus Academic Overview & Operational Control Center
Centralized administrative dashboard displaying real-time campus enrollment, faculty metrics, daily attendance rates, historical attendance trends, and department grade distribution.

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

## 2. Project Overview

### 2.1 The Problem Space & Purpose
Modern educational institutions frequently suffer from fragmented operational software: student records live in isolated databases, fee tracking is managed through manual spreadsheets, attendance is recorded on paper registers, parents lack visibility into student transport transit, and educators spend hours on lesson preparation and grading administration.

The **Educational Management System (EMS)** solves this fragmentation by providing an integrated, enterprise-ready platform that consolidates academic administration, financial operations, campus security, student welfare, and pedagogical AI assistance into a single unified architecture.

### 2.2 Intended Users & Personas
The system serves seven distinct institutional personas, each with tailored UI portals, granular permission boundaries, and role-authorized API access:

1. **Platform Administrator:** Global system governance, multi-school tenant provisioning, subscription lifecycle management, and system-wide diagnostic monitoring.
2. **School Administrator:** Single-tenant academic governance, faculty directories, student admissions, timetable scheduling, room clash prevention, and term transitions.
3. **Teacher / Faculty Member:** Daily attendance roll calls, weighted gradebooks, curriculum task assignment, homework evaluation, and the **AI Teacher Copilot**.
4. **Student:** Academic course schedules, homework submissions, exam taking, cumulative GPA inspection, official report card downloads, and the **AI Student Socratic Copilot**.
5. **Parent / Guardian:** Multi-child academic progress overviews, attendance alerts, tuition invoice payment ledgers, real-time school bus GPS tracking, and the **AI Parent Advisory Assistant**.
6. **Transport Driver:** Vehicle assignment schedules, passenger manifest rosters, route stop sequences, and automated GPS radar telemetry simulation.
7. **Librarian:** Book catalog management, barcode tracking, checkout and return circulation desk, and overdue fine assessment.

### 2.3 Multi-Tenant Institutional Model
The system is built upon a **Shared Database, Multi-Tenant Isolation Model**:
- Every institutional data model in the relational schema includes a mandatory `schoolId` foreign key.
- NestJS middleware and Prisma query filters strictly enforce tenant scoping on every database read and write.
- A School Administrator or Teacher belonging to School A cannot read, query, or modify records belonging to School B, even if direct entity IDs are manipulated in HTTP parameters.
- Platform Administrators maintain elevated cross-tenant governance rights without polluting tenant-level operational namespaces.

### 2.4 Scope of the Proof of Concept (POC)
This repository represents a complete, functional engineering Proof of Concept designed to demonstrate full-stack software architecture, domain modeling, clean code principles, and autonomous AI integration.

#### Implemented Functionality:
- Modular monorepo with 76 frontend routes, 24 NestJS domain controllers, and 21 application modules.
- End-to-end multi-tenant schema with PostgreSQL and Prisma ORM.
- Role-based access control (RBAC) with Passport JWT authentication and refresh token rotation.
- Real-time NFC attendance simulation, weighted continuous assessment gradebooks, and fee invoicing.
- Dedicated Python FastAPI microservice providing AI Copilots with Google Gemini integration.
- Deterministic offline mock mode for instant evaluation without external API keys.
- Comprehensive automated test suites (245 backend unit/integration tests + 22 FastAPI tests).
- Idempotent database seed orchestrator populating two complete institutional schools with realistic academic fixtures.

#### Planned / Out-of-Scope for POC:
- Production cloud deployment (AWS/Azure/GCP).
- Third-party payment gateway integration (Stripe/PayPal live processing).
- External SMS/Email delivery providers (Twilio/SendGrid live transmission).
- Physical NFC card reader hardware drivers (simulated through software UI and API endpoints).
- Managed object storage (AWS S3/Google Cloud Storage; currently uses sandboxed local disk storage).

---

## 3. Architecture

### 3.1 High-Level Component Topology
The platform operates as a modular monorepo dividing concerns between client presentation, core institutional business logic, data persistence, and specialized AI processing:

1. **Presentation Layer (`apps/web`):** Next.js 14 App Router, React 18, Tailwind CSS, Lucide icons. Implements role-segmented layouts, client-side session management, dynamic data fetching, and optimistic UI updates.
2. **Core Domain Gateway (`apps/api`):** NestJS 10 REST API server. Handles authentication, authorization guards, request validation, business logic, multi-tenant query scoping, and database access via Prisma ORM.
3. **AI Intelligence Microservice (`apps/ai-service`):** Python 3.11+ FastAPI service. Houses agentic prompt workflows, educational RAG abstractions, and Google Gemini integration. Isolated from direct public web access and orchestrated exclusively by the NestJS backend.
4. **Shared Contracts (`packages/contracts`):** TypeScript package containing shared DTOs, request/response interfaces, enums, and validation schemas, ensuring complete end-to-end type safety between frontend and backend.
5. **Persistence & Caching Tier:** PostgreSQL 16/18 with `pgvector` for relational data and semantic embeddings; Redis 7 for caching and real-time message brokering.

### 3.2 Architecture Diagram

```mermaid
flowchart TD
    subgraph ClientTier["Client Tier (Browser)"]
        Browser["User Web Browser<br/>(Desktop / Tablet)"]
    end

    subgraph PresentationTier["Presentation Tier (Port 3000)"]
        NextWeb["Next.js 14 App Router<br/>(React 18 + Tailwind CSS)"]
    end

    subgraph GatewayTier["Core Business & API Gateway Tier (Port 4000)"]
        NestAPI["NestJS 10 Core Application<br/>(24 Domain Controllers)"]
        AuthGuard["JWT Auth & RolesGuard"]
        TenantFilter["School Tenancy Scoping Engine"]
        ValidationPipe["Global ValidationPipe (class-validator)"]
        ExceptionFilter["Standardized HttpExceptionFilter"]
        
        NestAPI --> ValidationPipe
        ValidationPipe --> AuthGuard
        AuthGuard --> TenantFilter
        TenantFilter --> ExceptionFilter
    end

    subgraph SharedPackages["Monorepo Shared Contracts"]
        Contracts["@ems/contracts<br/>(Shared DTOs, Enums, Schemas)"]
    end

    subgraph IntelligenceTier["AI Microservice Tier (Port 8000)"]
        FastAPI["FastAPI AI Microservice<br/>(Python 3.11+ / Pydantic v2)"]
        Copilot["Teacher Lesson & Rubric Agent"]
        Tutor["Student Socratic Tutor Agent"]
        ParentAI["Parent Advisory Agent"]
        MockEngine["Deterministic Mock Engine"]
        
        FastAPI --> Copilot
        FastAPI --> Tutor
        FastAPI --> ParentAI
        FastAPI --> MockEngine
    end

    subgraph DataTier["Data & Cache Tier"]
        DB[("PostgreSQL 16/18 + pgvector<br/>(Port 5433 / 5432)")]
        PrismaORM["Prisma ORM 5.18<br/>(Type-safe Query Engine)"]
        RedisCache[("Redis 7<br/>(Port 6379)")]
        FileStorage[("Local Upload Storage<br/>(apps/api/uploads)")]
    end

    subgraph ExternalProviders["External Cloud Services"]
        GeminiAPI["Google Gemini 3.8 Flash<br/>(Google AI Studio)"]
    end

    %% Communication Flows
    Browser -->|HTTPS / REST API Requests| NextWeb
    NextWeb -->|Internal HTTP / Client JWT| NestAPI
    NextWeb -.->|Type Definitions| Contracts
    NestAPI -.->|Type Definitions| Contracts

    NestAPI -->|Type-safe Queries| PrismaORM
    PrismaORM -->|SQL| DB
    NestAPI -->|Cache & Pub/Sub| RedisCache
    NestAPI -->|Static File Reads / Writes| FileStorage

    NestAPI -->|HTTP POST + x-internal-secret| FastAPI
    FastAPI -->|Google GenAI SDK| GeminiAPI
    FastAPI -.->|Fallback if no API Key| MockEngine
```

### 3.3 End-to-End Request Lifecycle Trace

To illustrate how data and authorization flow through the architecture, consider a Teacher submitting an **AI Lesson Plan Generation Request**:

```
[1. Next.js Client]
  │  Teacher fills out form: Subject, Grade Level, Topic, Difficulty.
  │  Form is validated client-side with Zod.
  ▼
[2. HTTP Request Dispatch]
  │  POST http://localhost:4000/api/v1/ai-copilot/lesson-plan
  │  Headers: Authorization: Bearer <jwt_access_token>
  │  Body: { classSectionId, subjectId, topic, durationMinutes, ... }
  ▼
[3. NestJS Gateway & Global Validation]
  │  Global ValidationPipe parses JSON and validates DTO against class-validator rules.
  │  Rejects malformed fields immediately with standardized 400 Bad Request.
  ▼
[4. Authentication & RBAC Guards]
  │  JwtAuthGuard decodes and verifies JWT signature and expiry.
  │  RolesGuard verifies user has role TEACHER or SCHOOL_ADMIN.
  ▼
[5. Tenancy & Assignment Verification]
  │  Service queries Prisma to ensure classSectionId belongs to user's schoolId.
  │  Verifies teacher is actively assigned to teach this section.
  ▼
[6. Internal Service Dispatch]
  │  NestJS constructs prompt context and issues HTTP POST to AI Microservice:
  │  URL: http://localhost:8000/api/v1/copilot/lesson-plan
  │  Header: x-internal-secret: <INTERNAL_SERVICE_SECRET>
  ▼
[7. FastAPI AI Microservice]
  │  Verifies x-internal-secret header; rejects unauthenticated calls.
  │  Pydantic parses payload and checks if GEMINI_API_KEY is configured:
  │    - If valid: Calls Google GenAI SDK (gemini-3.8-flash) with structured schema.
  │    - If missing or mock mode: Invokes deterministic pedagogical mock generator.
  ▼
[8. Response Envelope & Database Auditing]
  │  FastAPI returns structured JSON lesson plan to NestJS.
  │  NestJS optionally logs the AI interaction in PostgreSQL audit table.
  │  Returns standardized JSON response envelope { success: true, data: { ... } } to Next.js.
  ▼
[9. Client UI Presentation]
     Next.js receives payload and renders interactive Lesson Plan editor for the teacher.
```

### 3.4 Inter-Service Security & Data Boundaries
- **No Direct AI Access:** The FastAPI AI microservice does not expose public endpoints. It rejects requests lacking a valid `x-internal-secret` header, ensuring all calls are authenticated and authorized by the NestJS core.
- **Data Scoping:** The AI microservice does not have direct database connection credentials; NestJS retrieves the required tenant context, sanitizes it, and passes only necessary parameters to the AI service.

---

## 4. Technology Choices & Technical Rationale

The table below outlines why each core technology was selected, highlighting architectural trade-offs, developer productivity, maintainability, and scalability:

| Technology | Purpose in EMS | Architectural Rationale & Trade-offs |
|---|---|---|
| **Next.js 14 (App Router)** | Frontend Web Framework | Server-side rendering (SSR) for initial loads, React Server Components for performance, and nested file-based routing for role-segmented layouts (Admin, Teacher, Student, Parent). *Trade-off: Steeper learning curve than Vite/CRA, but provides production-grade routing and SEO.* |
| **React 18** | UI Component Architecture | Declarative component model, rich ecosystem of accessible components, hooks for local state isolation, and concurrent rendering features. |
| **TypeScript 5.5** | End-to-End Type Safety | Eliminates runtime type errors across frontend and backend. Enables shared contracts (`@ems/contracts`) where API schemas are compiled once and shared across client forms and server controllers. |
| **Tailwind CSS** | Styling & Visual System | Utility-first CSS eliminates stylesheet bloat, supports clean dark/light theme switching, maintains design consistency, and delivers optimal CSS bundle sizes via PurgeCSS. |
| **NestJS 10** | Backend API Gateway & Core Engine | Modular, opinionated enterprise framework providing dependency injection, unified middleware, declarative route guards, validation pipes, and automated OpenAPI (Swagger) generation. *Trade-off: More boilerplate than Express, but provides maintainable architecture for 24+ domain controllers.* |
| **PostgreSQL 16/18** | Primary Relational Database | ACID-compliant relational data integrity, robust foreign key constraints essential for institutional tenancy, support for complex relational queries, and compatibility with the `pgvector` extension for semantic AI embeddings. |
| **Prisma ORM 5.18** | Database Modeling & Type-Safe Queries | Auto-generated, fully type-safe TypeScript client derived directly from `schema.prisma`. Eliminates raw SQL injection vulnerabilities, provides declarative schema migrations, and guarantees deterministic query types. |
| **Redis 7** | Cache & Asynchronous Broker | In-memory key-value store for session caching, rate-limiting counters, and WebSocket real-time pub/sub distribution. Configured with a graceful fallback if Redis is offline during local evaluation. |
| **Python 3.11+ / FastAPI** | AI Microservice Engine | Native ecosystem for AI/LLM integration (Google GenAI SDK, LangGraph, PyTorch). FastAPI offers asynchronous high-throughput execution, automatic OpenAPI generation, and Pydantic v2 data validation with near-C speed. |
| **Google Gemini 3.8 Flash** | Generative AI Foundation Model | Low latency, generous context windows, cost-effective multimodal capabilities, and superior structured JSON output compliance for pedagogical lesson generation and Socratic tutoring. |
| **Docker & Docker Compose** | Containerized Local Execution | Provides reproducible, multi-container orchestration encapsulating PostgreSQL, Redis, NestJS, Next.js, and FastAPI without requiring manual local runtime installations. |
| **Jest & Supertest** | Backend Automated Testing | Industry-standard test runner with built-in mocking, code coverage analysis, and HTTP integration testing for NestJS controllers and services. |
| **Pytest & pytest-asyncio** | AI Microservice Testing | High-performance Python testing framework supporting asynchronous test fixtures, mocking of external API calls, and schema validation. |
| **GitHub Actions** | Continuous Integration (CI) | Automated linting, typechecking, and unit test execution across branches to prevent regressions and enforce software engineering standards prior to merges. |

---

## 5. Setup & Installation

The repository is built to be cloned and run on any modern development machine. Follow **Method A** for the primary, fully verified Windows 11 installation, or **Method B** for Docker Compose.

### 5.1 Prerequisites & Versions

Ensure the following tools are installed on your workstation:

| Tool | Required Version | Verification Command |
|---|---|---|
| **Node.js** | `>= 20.18.0 LTS` | `node -v` |
| **npm** | `>= 10.8.2` | `npm -v` |
| **Python** | `3.10.x` - `3.14.x` | `python --version` |
| **PostgreSQL** | `16.x` or `18.x` | `psql --version` |
| **Git** | `>= 2.30.0` | `git --version` |
| **Redis** *(Optional)* | `7.x` (or native / Docker) | `redis-cli --version` |

---

### 5.2 Method A: Bare-Metal Installation (Primary / Verified on Windows 11)

This method has been independently verified on Windows 11 with native PostgreSQL and Python virtual environments.

#### Step 1: Clone the Repository
```bash
git clone https://github.com/usman2-tech/education-management-system.git
cd education-management-system
```

#### Step 2: Install Monorepo Node Dependencies
```bash
npm install
```

#### Step 3: Set Up Python Virtual Environment for AI Microservice
```powershell
# Navigate to AI microservice directory:
cd apps\ai-service

# Create virtual environment:
python -m venv .venv

# Activate virtual environment (PowerShell):
.\.venv\Scripts\Activate.ps1

# Install required Python packages:
pip install -r requirements.txt

# Return to repository root:
cd ..\..
```

#### Step 4: Configure Environment Files
Copy the provided environment templates:
```powershell
# Root configuration:
Copy-Item .env.example .env

# Web frontend configuration:
Copy-Item apps\web\.env.example apps\web\.env.local

# NestJS API backend configuration:
Copy-Item apps\api\.env.example apps\api\.env

# FastAPI AI microservice configuration:
Copy-Item apps\ai-service\.env.example apps\ai-service\.env
```

*(Note: In `apps/api/.env`, ensure `DATABASE_URL` points to your local PostgreSQL port, e.g., `postgresql://postgres:postgres@localhost:5433/ems_database?schema=public` or port `5432`.)*

#### Step 5: Build Shared Packages, Deploy Migrations & Seed Database
```powershell
# 1. Compile shared contracts package:
npm run build:packages

# 2. Generate Prisma Client:
npm run prisma:generate --workspace=apps/api

# 3. Apply database migrations to PostgreSQL:
npm run prisma:deploy

# 4. Populate idempotent demonstration data:
npm run prisma:seed --workspace=apps/api
```

---

### 5.3 Method B: Docker Compose (Alternative Local Setup)

Docker Compose encapsulates all five services into isolated containers.

> [!NOTE]
> *Docker Runtime Verification Status:* Statically validated (`docker-compose.yml`, multi-stage Dockerfiles, `.dockerignore` files). Runtime execution on the author's primary workstation was deferred due to local disk space constraints.

```bash
# 1. Clone repository & configure root environment:
git clone https://github.com/usman2-tech/education-management-system.git
cd education-management-system
cp .env.example .env

# 2. Build and launch all containerized services:
docker compose up --build

# 3. Access web application: http://localhost:3000
# 4. Stop containers when finished: docker compose down
```

---

### 5.4 Method C: Linux / macOS Bash Scripts

For POSIX-compliant environments (Ubuntu, Debian, macOS):

```bash
# Grant execution permissions:
chmod +x scripts/*.sh

# Start all application services:
./scripts/start-local.sh

# Verify health status across all ports:
./scripts/check-health.sh

# Stop all background services:
./scripts/stop-local.sh
```

---

## 6. Environment Variables

### 6.1 Configuration Variable Reference

All configuration parameters are managed via environment variables. The table below lists the essential variables across the monorepo:

| Variable | Scope | Required | Default / Example | Purpose |
|---|---|:---:|---|---|
| `NODE_ENV` | Global | No | `development` | Runtime environment mode (`development`, `production`, `test`) |
| `PORT` / `API_PORT` | Backend | Yes | `4000` | HTTP listening port for NestJS Core API |
| `API_PREFIX` | Backend | Yes | `api/v1` | Global URI routing prefix for REST endpoints |
| `CORS_ORIGIN` | Backend | Yes | `http://localhost:3000` | Allowed browser origin for cross-origin requests |
| `JWT_SECRET` | Backend | Yes | *(32+ char secret)* | Secret key for signing short-lived JWT access tokens |
| `JWT_EXPIRES_IN` | Backend | Yes | `1h` | Expiration lifetime for JWT access tokens |
| `JWT_REFRESH_SECRET` | Backend | Yes | *(32+ char secret)* | Secret key for signing long-lived refresh tokens |
| `JWT_REFRESH_EXPIRES_IN` | Backend | Yes | `7d` | Expiration lifetime for refresh tokens |
| `INTERNAL_SERVICE_SECRET` | API & AI | Yes | *(32+ char secret)* | Shared secret for inter-service HTTP header authentication |
| `DATABASE_URL` | API & DB | Yes | `postgresql://user:pass@localhost:5433/ems_database?schema=public` | Connection URI for PostgreSQL database instance |
| `UPLOAD_DIR` | Backend | Yes | `apps/api/uploads` | Persistent directory path for student photos and documents |
| `MAX_FILE_SIZE_BYTES` | Backend | No | `10485760` (10 MB) | Maximum permitted file upload size in bytes |
| `ALLOW_DEMO_SEED` | Backend | No | `true` | Safeguard allowing demo fixtures to seed in non-prod environments |
| `REDIS_HOST` | Backend | No | `localhost` / `redis` | Hostname for Redis cache and WebSocket pub/sub broker |
| `REDIS_PORT` | Backend | No | `6379` | Port for Redis cache instance |
| `AI_SERVICE_URL` | Backend | Yes | `http://localhost:8000` | Internal URL used by NestJS to contact FastAPI |
| `AI_SERVICE_PORT` | AI Service| Yes | `8000` | HTTP listening port for FastAPI AI microservice |
| `GEMINI_API_KEY` | AI Service| No | `mock` | Google AI Studio API key (`mock` enables offline mode) |
| `GEMINI_MODEL` | AI Service| No | `gemini-3.8-flash` | Gemini foundation model designation |
| `AI_MOCK_FALLBACK` | AI Service| No | `true` | Automatically fall back to mock engine if API quota exceeded |
| `NEXT_PUBLIC_API_URL` | Frontend | Yes | `http://localhost:4000/api/v1` | Public API endpoint accessible from user's web browser |
| `NEXT_PUBLIC_AI_SERVICE_URL`| Frontend | No | `/ai` | Relative reverse-proxy path for AI endpoints |

### 6.2 Secret Generation
For production or isolated local testing, generate cryptographically random 32-byte strings:

```bash
# Using OpenSSL:
openssl rand -hex 32

# Using Node.js:
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

### 6.3 AI Mock Mode vs. Live Gemini AI
The system operates **completely offline** by default:
- **Offline Mock Mode (`GEMINI_API_KEY=mock`):** Returns deterministic, pedagogically sound lesson plans, Socratic prompts, and quiz questions instantly without external network calls or costs.
- **Live Gemini Integration:** To test live generative responses, obtain a free API key from [Google AI Studio](https://aistudio.google.com), set `GEMINI_API_KEY=your_actual_key` in `apps/ai-service/.env`, and restart the AI microservice.

---

## 7. Database Architecture & Migrations

### 7.1 Relational Data Modeling & Extensions
The database is structured around strict relational integrity and multi-tenant isolation:
- **Prisma Schema (`apps/api/prisma/schema.prisma`):** Contains 40+ relational models covering schools, users, academic years, grade scales, classes, courses, timetables, attendance registers, assessments, grades, fees, library books, transport routes, and AI conversation histories.
- **Extensions:**
  - `gen_random_uuid()` / `uuid-ossp`: Native UUID generation for distributed primary keys.
  - `pgvector`: Enabled for semantic embeddings and document RAG indexing.

### 7.2 Fresh Database Initialization
To create a fresh PostgreSQL database manually:

```bash
# Using PostgreSQL command-line utility:
createdb -U postgres -p 5433 ems_database

# Or via psql interactive console:
psql -U postgres -p 5433 -c "CREATE DATABASE ems_database;"
```

### 7.3 Migrations & Idempotent Seeding
Database setup does not require pre-existing backups or manual SQL dumps:

```powershell
# Deploy all migrations to synchronize PostgreSQL schema:
npm run prisma:deploy

# Run the idempotent seed orchestrator:
npm run prisma:seed --workspace=apps/api
```

> [!IMPORTANT]
> The seed orchestrator uses Prisma `upsert` queries. Running the seed multiple times is completely idempotent: it updates existing demonstration records without duplicating IDs or corrupting relational keys. Never run destructive reset commands (`prisma migrate reset`) during normal evaluation.

### 7.4 Persistence, Backup & Recovery
- **Local Persistence:** Data is persisted directly to the host PostgreSQL data directory (or the `postgres_data` Docker volume in containerized mode).
- **Manual Backup:** To take a snapshot of the database:
  ```bash
  pg_dump -U ems_user -p 5433 -F c -b -v -f ems_backup.dump ems_database
  ```
- **Manual Restoration:**
  ```bash
  pg_restore -U ems_user -p 5433 -d ems_database -v ems_backup.dump
  ```

---

## 8. Running the Application

### 8.1 Quick-Start Automation Scripts (Windows PowerShell)

The repository provides automated, ASCII-safe PowerShell scripts designed for Windows 10/11 and Windows PowerShell 5.1+:

```powershell
# 1. Start all application services in the background:
.\scripts\start-local.ps1

# 2. Check health status across all running services:
.\scripts\check-health.ps1

# 3. Stop all background services cleanly when finished:
.\scripts\stop-local.ps1
```

### 8.2 Manual Service Startup

If you prefer running services in separate terminal tabs for real-time log inspection:

```bash
# Terminal 1: FastAPI AI Microservice (Port 8000)
cd apps/ai-service
.\.venv\Scripts\Activate.ps1   # (On Linux: source .venv/bin/activate)
uvicorn src.main:app --host 127.0.0.1 --port 8000 --reload

# Terminal 2: NestJS Core Backend API (Port 4000)
cd apps/api
npm run start:dev

# Terminal 3: Next.js Frontend Web Application (Port 3000)
cd apps/web
npm run dev
```

### 8.3 Service Endpoints & Health Verification

Once launched, access the following URLs in your web browser:

| Service / Interface | Local URL | Health Check / Documentation |
|---|---|---|
| **Next.js Web Portal** | `http://localhost:3000` | UI Dashboard & Authentication |
| **NestJS Backend REST API** | `http://localhost:4000/api/v1` | `http://localhost:4000/api/v1/health` |
| **Swagger OpenAPI Documentation** | `http://localhost:4000/api/docs` | Interactive API explorer & schemas |
| **FastAPI AI Microservice** | `http://localhost:8000` | `http://localhost:8000/health` |
| **FastAPI Swagger Docs** | `http://localhost:8000/docs` | Internal AI endpoint documentation |

### 8.4 Application Shutdown & Restart
To stop background processes, execute:
```powershell
.\scripts\stop-local.ps1
```
To restart the application, run `.\scripts\stop-local.ps1` followed by `.\scripts\start-local.ps1`.

---

## 9. API Documentation & OpenAPI Explorer

### 9.1 Interactive Swagger UI
The backend automatically compiles and serves an interactive OpenAPI 3.0 specification at:
**`http://localhost:4000/api/docs`**

#### How to Authenticate in Swagger:
1. Navigate to `http://localhost:4000/api/docs`.
2. Expand the `POST /api/v1/auth/login` endpoint.
3. Click **Try it out**, enter credentials (e.g. `admin@stjude.ems.local` / `Password123!`), and click **Execute**.
4. Copy the `accessToken` value from the JSON response.
5. Scroll to the top of the page, click the green **Authorize** button, paste the token into the `JWT-Auth` field, and click **Authorize**.
6. All protected endpoints can now be executed directly within the browser interface.

### 9.2 Implemented API Controllers

The NestJS backend implements 24 domain controllers categorized into the following resource tags:

1. **System Health:** Observability, diagnostic checks, and uptime reporting (`/api/v1/health`).
2. **Authentication:** User login, refresh token rotation, password management, and session context (`/api/v1/auth`).
3. **School Management:** Multi-school provisioning, tenant configuration, and academic calendar settings (`/api/v1/schools`).
4. **Teacher Management:** Faculty directories, department assignments, and specializations (`/api/v1/teachers`).
5. **Parent & Guardian Management:** Guardian linkages, parent-student relationships, and verification (`/api/v1/parents`).
6. **Classes & Academic Structure:** Grade levels, class sections, and timetable schedules (`/api/v1/classes`).
7. **Attendance:** Daily roll calls, period registers, NFC card gate simulation, and presence analytics (`/api/v1/attendance`).
8. **Grades & Academic Performance:** Assessments, grading scales, GPA calculation, and report cards (`/api/v1/grades`).
9. **Homework:** Curriculum tasks, student submissions, file attachments, and teacher grading (`/api/v1/homework`).
10. **Courses & Syllabus:** Course catalog, syllabus modules, lessons, and progress tracking (`/api/v1/courses`).
11. **Exams:** Question banks, exam scheduling, student attempt logs, and auto-scoring (`/api/v1/exams`).
12. **Student Fees & Billing:** Tuition fee structures, invoices, payment receipts, and balance ledgers (`/api/v1/fees`).
13. **Transport & Fleet GPS:** Bus routes, transit stops, vehicle assignments, and real-time GPS telemetry (`/api/v1/transport`).
14. **Library Circulation:** Book cataloging, barcode indexing, checkouts, and overdue fines (`/api/v1/library`).
15. **Communications:** Multi-channel direct messaging, announcements, and notification center (`/api/v1/communications`).
16. **AI Copilot & Assistants:** Pedagogical lesson planning, Socratic tutoring, and parent advisory (`/api/v1/ai-copilot`, `/api/v1/ai-tutor`, `/api/v1/ai-parent`).
17. **Dashboards:** Real-time role-authorized statistical analytics (`/api/v1/dashboards`).

### 9.3 Representative API Requests (cURL)

#### 1. System Health Check
```bash
curl -X GET http://localhost:4000/api/v1/health
```

#### 2. User Authentication (Login)
```bash
curl -X POST http://localhost:4000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@stjude.ems.local","password":"Password123!"}'
```

#### 3. Retrieve Campus Dashboard Metrics (Authenticated)
```bash
curl -X GET http://localhost:4000/api/v1/dashboards/school-admin \
  -H "Authorization: Bearer <YOUR_ACCESS_TOKEN>"
```

---

## 10. Demonstration Test Accounts

### 10.1 Verified Role-Based Credentials

The database seed orchestrator configures pre-seeded accounts across all institutional roles. All accounts use the standard password: **`Password123!`**

| Role | Email Address | Assigned School Tenant | Primary Capabilities & Scope |
|---|---|---|---|
| **Platform Administrator** | `platform.admin@ems.local` | *Global (All Tenants)* | Multi-school tenant creation, subscription licensing, global audit logs |
| **School Administrator** | `admin@stjude.ems.local` | St. Jude Institutional Academy | Campus operations, faculty assignments, student admissions, timetable scheduling |
| **School Administrator** | `admin@apex.ems.local` | Apex STEM Academy | Dedicated campus operations for second school tenant |
| **Teacher / Faculty** | `teacher@stjude.ems.local` | St. Jude (Marcus Holloway) | Gradebook management, daily attendance registers, AI Teacher Copilot |
| **Student** | `student@stjude.ems.local` | St. Jude (Liam Chen) | Class timetables, homework submissions, exam portal, AI Student Copilot |
| **Parent / Guardian** | `parent@stjude.ems.local` | St. Jude (Sarah Chen) | Multi-child progress, fee invoice payments, live school bus GPS tracking |
| **Transport Driver** | `driver@stjude.ems.local` | St. Jude (Tariq Al-Mansoor) | Vehicle passenger rosters, route stops, simulated GPS radar transmitter |
| **Librarian** | `librarian@stjude.ems.local` | St. Jude (Eleanor Vance) | Book cataloging, barcode tracking, borrowing desk, overdue fines |

### 10.2 Multi-School Tenant Isolation Verification

To verify tenant isolation between schools:
1. Log in as `admin@stjude.ems.local` and inspect the student directory (contains St. Jude students such as *Liam Chen*).
2. Log in as `admin@apex.ems.local` and inspect the student directory.
3. Observe that Apex STEM Academy displays only its own faculty, sections, and students. Data from St. Jude is completely invisible and inaccessible.

> [!CAUTION]
> These credentials and passwords are strictly intended for local demonstration and evaluation. In a production environment, all default fixtures must be disabled (`ALLOW_DEMO_SEED=false`).

---

## 11. Deployment Architecture (Conceptual)

### 11.1 Local POC vs. Production Deployment
This repository is configured specifically as a **locally hosted portfolio project**. It is not currently deployed to AWS, Azure, or public cloud servers. However, the system's modular design directly supports cloud-native deployment.

### 11.2 Ingress, SSL Termination & Containers
In a production deployment, the architecture would evolve as follows:

```
[Public Internet] ──► [Cloudflare / Route 53 DNS]
                             │
                             ▼
               [Reverse Proxy / Ingress Controller]
               (Nginx / Traefik / AWS ALB with TLS 1.3)
                             │
            ┌────────────────┴────────────────┐
            ▼                                 ▼
   [Next.js Web Service]             [NestJS API Cluster]
   (Containerized SSR / CDN)         (Stateless Node.js Instances)
                                              │
                     ┌────────────────────────┼────────────────────────┐
                     ▼                        ▼                        ▼
           [Managed PostgreSQL]         [Managed Redis]         [FastAPI AI Pods]
           (Multi-AZ / Read Replicas)  (ElastiCache Cluster)    (Autoscaling Workers)
```

- **Reverse Proxy / Ingress:** An Nginx or Traefik gateway handles SSL/TLS termination, rate limiting, and gzip/brotli compression, routing traffic to `/` (Next.js) or `/api` (NestJS).
- **Container Orchestration:** Services packaged into Docker images and orchestrated via Kubernetes (EKS/GKE) or AWS ECS with automated horizontal pod autoscaling.
- **Persistent Object Storage:** Migration from local `UPLOAD_DIR` to S3-compatible cloud object storage (AWS S3, Google Cloud Storage, or Cloudflare R2) backed by pre-signed URLs.

### 11.3 Production CI/CD Pipeline
GitHub Actions pipelines would automate:
1. Linting and TypeScript typechecking across all monorepo packages.
2. Execution of unit and integration test suites.
3. Building multi-stage Docker container images.
4. Scanning container images for vulnerabilities (Trivy / Snyk).
5. Running automated database migrations (`prisma migrate deploy`) during blue/green rollout.

---

## 12. Scalability & Performance Strategy

### 12.1 POC Implementation vs. Proposed Production Scaling

The table below contrasts the current local POC implementation with the proposed production scaling strategy:

| Architectural Component | Current POC Implementation | Proposed Production Scaling Strategy |
|---|---|---|
| **Application Layer** | Single local Node.js process per tier | Horizontally scaled stateless containers behind an Application Load Balancer (ALB). |
| **Database Tier** | Single local PostgreSQL instance | Managed PostgreSQL (AWS Aurora / GCP Cloud SQL) with read replicas and automated failover. |
| **Connection Pooling** | Prisma Client connection pool | PgBouncer or AWS RDS Proxy connection pooling to handle thousands of concurrent queries. |
| **Caching Layer** | Direct database queries with optional local Redis | Multi-layer caching: Redis for hot session data, query cache for timetables, HTTP CDN caching for static assets. |
| **Real-time Comms** | In-process WebSockets / local polling | Socket.IO clustered with Redis Streams / Pub-Sub adapter for multi-node message distribution. |
| **Background Processing** | Synchronous HTTP calls | BullMQ / Celery message queues for asynchronous report generation, email blasts, and fee recalculations. |
| **AI Microservice** | Single Uvicorn process | Independent container cluster scaling horizontally based on request queues, with Redis token bucket rate limiting. |
| **File Storage** | Local sandboxed disk directory (`apps/api/uploads`) | AWS S3 / Cloud Storage with pre-signed upload URLs and CloudFront CDN distribution. |

### 12.2 Database Indexing & Connection Pooling
- **Relational Indexing:** The Prisma schema defines composite indexes on frequently filtered foreign keys, including `@@index([schoolId])`, `@@index([classSectionId])`, and `@@index([academicYearId])`.
- **PgBouncer Integration:** In high-concurrency production environments, placing PgBouncer ahead of PostgreSQL prevents connection pool exhaustion when scaling stateless NestJS instances.

### 12.3 Caching & Asynchronous Queue Workers
- **Read-Heavy Caching:** Static academic structures (courses, subjects, grade scales, school profiles) change infrequently and can be cached in Redis with time-to-live (TTL) invalidation on mutation.
- **Queue Workers:** Long-running operations (bulk report card PDF generation, term-end GPA recalculations) are dispatched to BullMQ background workers, preserving low API response latency.

---

## 13. Security & Data Governance

### 13.1 Implemented Security Controls

1. **Authentication & Token Rotation:**
   - Passwords hashed using `bcryptjs` with 10 salt rounds.
   - Dual-token architecture: Short-lived signed JWT access tokens (1 hour) paired with long-lived refresh tokens (7 days).
   - Refresh token rotation prevents replay attacks.
2. **Role-Based Access Control (RBAC):**
   - Implemented via `@Roles()` custom decorators and NestJS `RolesGuard`.
   - Granular permissions restrict operational endpoints to authorized roles.
3. **Multi-Tenant Data Isolation:**
   - Every tenant database operation is scoped by `schoolId`.
   - Cross-school data modification via URL tampering is rejected by tenancy verification guards.
4. **Relational Authorization:**
   - Teachers can only record attendance or enter grades for class sections they are actively assigned to teach.
   - Parents can only inspect records and fee ledgers for students with verified `ParentStudent` relationship links.
5. **Strict Input Validation:**
   - NestJS applies global `ValidationPipe` with `whitelist: true` and `forbidNonWhitelisted: true`, discarding unexpected input payloads.
   - FastAPI enforces schema constraints via Pydantic v2 models.
6. **Inter-Service Authentication:**
   - NestJS and FastAPI communicate over a private network protected by `x-internal-secret` header validation.
7. **Secure File Uploads:**
   - File uploads are validated for permitted MIME types (JPEG, PNG, PDF) and size limits (10 MB).
   - Filenames are randomized with UUIDs to prevent directory traversal attacks.

### 13.2 Student & AI Data Privacy
- **Tenancy Boundary:** Student personally identifiable information (PII) is isolated within the institution's database scope.
- **AI Anonymization:** AI Copilot prompts pass curriculum topics and objective learning criteria rather than sensitive student biographical details.
- **Offline Mock Safe:** In mock mode, zero data is transmitted over the internet; all processing occurs locally within the developer environment.

### 13.3 Recommended Production Enhancements
- Enforcement of HTTPS/TLS 1.3 across all public endpoints with HSTS headers.
- Multi-Factor Authentication (MFA / TOTP) for administrative and faculty accounts.
- Automated static security analysis (SAST) and dependency vulnerability monitoring (Dependabot).
- Formal compliance auditing for FERPA, COPPA, and GDPR educational privacy regulations.

---

## 14. Testing & Quality Assurance

### 14.1 Verified Automated Test Suites

The codebase includes comprehensive unit, integration, and type safety test suites verified prior to publication:

- **NestJS Backend (`apps/api`):** **245 passing tests** across 24 domain modules, verifying controllers, services, authentication guards, and tenant isolation logic.
- **FastAPI AI Microservice (`apps/ai-service`):** **22 passing pytest suites**, verifying agent routing, Pydantic validation, mock fallbacks, and internal secret authentication.
- **TypeScript Typechecking:** Zero compiler errors across all monorepo workspaces (`apps/web`, `apps/api`, `packages/contracts`).

### 14.2 Test Execution Commands

Run the test suites locally using the following commands:

```bash
# 1. Run all NestJS backend unit and integration tests (245 tests):
npm run test --prefix apps/api

# 2. Run FastAPI AI microservice test suites (22 tests):
cd apps/ai-service
.\.venv\Scripts\Activate.ps1   # (On Linux: source .venv/bin/activate)
pytest tests
cd ../..

# 3. Run monorepo-wide TypeScript typechecking and linting:
npm run lint

# 4. Run production builds across all workspaces:
npm run build
```

### 14.3 Scope of Testing & Verification Gaps
- **Verified:** Unit tests, integration tests for API controllers, authentication flow tests, AI fallback tests, and static TypeScript builds.
- **Verification Gaps:** Automated end-to-end browser tests (Playwright/Cypress) and formal high-concurrency load testing (k6/JMeter) are planned for future engineering phases.

---

## 15. Known Limitations

To maintain full engineering transparency, the following technical boundaries of the current POC are documented:

1. **Docker Runtime Verification Pending:** Docker Compose configurations (`docker-compose.yml`, multi-stage Dockerfiles) are statically validated; runtime execution on the author's primary workstation was deferred due to host disk space constraints.
2. **Redis Runtime Optionality:** Redis is configured with an automated in-memory fallback. Full WebSocket clustering and distributed caching require an active Redis instance.
3. **AI Provider Key:** Defaults to offline deterministic mock mode. A valid Google AI Studio API key (`GEMINI_API_KEY`) is required for live generative responses.
4. **Production Cloud Hosting:** The system is intentionally configured for local evaluation; no cloud deployment (AWS/Azure) has been performed.
5. **Simulated External Gateways:** SMS alerts (Twilio), email delivery (SendGrid), and payment processing (Stripe) are recorded in the local database but do not transmit external third-party network calls.
6. **Hardware Drivers:** NFC card reader interactions are simulated via software endpoints and UI triggers rather than physical USB hardware readers.

---

## 16. Future Roadmap

The following five-stage roadmap outlines the proposed evolution of the system from a functional Proof of Concept into a production-grade enterprise platform:

### Stage 1 — Production Hardening
- Complete Docker Desktop runtime verification across varied host operating systems.
- Implement automated end-to-end (E2E) browser test suites using Playwright.
- Integrate comprehensive audit logging for administrative actions.
- Conduct third-party dependency security reviews and automated vulnerability remediation.

### Stage 2 — Scalability & Infrastructure
- Deploy managed PostgreSQL with PgBouncer connection pooling.
- Migrate local file storage (`apps/api/uploads`) to AWS S3 / Cloud Storage with signed URLs.
- Implement BullMQ background job queues for bulk asynchronous report generation.
- Establish centralized observability using Prometheus and Grafana dashboards.

### Stage 3 — Enterprise Institutional Capabilities
- Build advanced visual timetable scheduling with automated room and teacher clash resolution.
- Implement multi-currency and regional tax calculation support for international tuition fees.
- Create customizable institutional policy engines for grading thresholds and attendance rules.
- Add support for parent-teacher conference scheduling and academic calendars.

### Stage 4 — AI Enhancements
- Implement Retrieval-Augmented Generation (RAG) over uploaded course syllabi using `pgvector`.
- Introduce automated homework grading assistance with teacher review and override workflows.
- Integrate student early-warning predictive analytics to identify at-risk academic patterns.
- Deploy rate-limiting and token usage quotas per school tenant.

### Stage 5 — Cloud Platform & Compliance
- Package Helm charts for multi-region Kubernetes (EKS/GKE) cluster deployment.
- Implement automated zero-downtime blue/green deployment pipelines via GitHub Actions.
- Conduct formal security auditing for FERPA, COPPA, and SOC 2 Type II compliance.
- Establish automated disaster recovery with cross-region automated database backups.

---

## 17. License & Credits

This project is released under the **[MIT License](LICENSE)**.

### Architectural Attribution
- **Architecture & Development:** Engineered by Usman Mehmood as a full-stack educational management system portfolio demonstration.
- **Frameworks & Libraries:** Built using Next.js, NestJS, FastAPI, Prisma ORM, PostgreSQL, Tailwind CSS, and the Google GenAI SDK.
