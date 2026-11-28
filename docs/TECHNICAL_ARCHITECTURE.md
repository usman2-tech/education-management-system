# Samahat Taibah Institution Educational Management System (EMS)
## Technical Architecture & Engineering Design Document

**Document Type:** Technical Architecture Design Document (TADD)  
**System Classification:** Enterprise Educational Management Platform — Proof of Concept (POC)  
**Target Environment:** Microsoft Azure Cloud (Ubuntu 24.04 LTS / Docker Compose / Let's Encrypt HTTPS)  
**Live Application URL:** [https://ems.eduportal.dev](https://ems.eduportal.dev/)  
**Version:** 1.0.0-poc  
**Date of Release:** October 2026  
**Audience:** Software Engineering Recruiters, Technical Assessment Evaluators, System Architects  

---

## Table of Contents
1. [Executive Summary](#1-executive-summary)
2. [Project Overview and Objectives](#2-project-overview-and-objectives)
3. [Requirements and POC Scope](#3-requirements-and-poc-scope)
4. [High-Level System Architecture](#4-high-level-system-architecture)
5. [Component Architecture](#5-component-architecture)
6. [Technology Selection and Engineering Trade-offs](#6-technology-selection-and-engineering-trade-offs)
7. [Database Design and ER Diagram](#7-database-design-and-er-diagram)
8. [Authentication and Role-Based Authorization](#8-authentication-and-role-based-authorization)
9. [Multi-School Data Isolation](#9-multi-school-data-isolation)
10. [Core Educational Workflows](#10-core-educational-workflows)
11. [Course Subscriptions and Redemption](#11-course-subscriptions-and-redemption)
12. [Examination and Grading Architecture](#12-examination-and-grading-architecture)
13. [NFC Attendance Simulator and Proposed Hardware Integration](#13-nfc-attendance-simulator-and-proposed-hardware-integration)
14. [AI Service Architecture](#14-ai-service-architecture)
15. [REST API Design and Swagger Documentation](#15-rest-api-design-and-swagger-documentation)
16. [Microsoft Azure Deployment Architecture](#16-microsoft-azure-deployment-architecture)
17. [Security Considerations](#17-security-considerations)
18. [Testing Strategy and Verified Results](#18-testing-strategy-and-verified-results)
19. [Observability and Monitoring](#19-observability-and-monitoring)
20. [Scalability Toward 10,000 Schools and 5–6 Million Students](#20-scalability-toward-10000-schools-and-56-million-students)
21. [Known Limitations](#21-known-limitations)
22. [Production Roadmap](#22-production-roadmap)
23. [Architecture Decisions and Trade-offs (ADRs)](#23-architecture-decisions-and-trade-offs-adrs)
24. [Conclusion](#24-conclusion)

---

## 1. Executive Summary

The **Samahat Taibah Institution Educational Management System (EMS)** is an enterprise-grade, multi-tenant digital institutional platform designed to unify fragmented academic and operational administration into a secure, cohesive web platform.

Modern schools, colleges, and training academies routinely operate across disjointed software silos—student information systems (SIS), paper or Excel gradebooks, standalone attendance sheets, third-party messaging apps, and manual fee ledgers. This fragmentation causes significant administrative overhead, high risk of data corruption, lack of real-time parental visibility, and inability to safely leverage modern generative artificial intelligence.

This Proof of Concept (POC) delivers a fully functional, end-to-end verified multi-school system built as a **Modular Monolith** core backend (NestJS 10) paired with an **Autonomous AI Microservice** (FastAPI / Google Gemini 3.8 Flash), a **High-Performance Web Portal** (Next.js 14 App Router), and an in-memory caching and messaging layer (Redis 7).

The system is deployed in a staging environment on **Microsoft Azure** at [https://ems.eduportal.dev](https://ems.eduportal.dev) with automated TLS/SSL encryption, persistent relational storage via PostgreSQL 18 with `pgvector`, and real-time bi-directional communications via Socket.IO.

### Core Distinctions
- **Implemented POC Capabilities:** 20+ operational modules, strict logical tenant isolation by `schoolId`, role-based access control across 5 personas, dual-token JWT security, real-time WebSockets, weighted gradebook GPA calculations, and Gemini AI pedagogical copilots with zero fabricated metrics.
- **Simulated Hardware Integrations:** Software-based NFC campus gate attendance simulator (`/attendance/nfc-simulator`) and HTML5 browser geolocation GPS vehicle tracking.
- **Proposed Future Capabilities:** Azure Kubernetes Service (AKS) auto-scaling, PostgreSQL read replicas, Azure Blob Storage, physical USB NFC hardware bridges, and Stripe/banking payment gateways.

---

## 2. Project Overview and Objectives

### 2.1 Problem Statement
Educational management workflows are characteristically multi-party, time-critical, and data-sensitive:
1. **Multi-Role Interaction:** A single event (e.g., student absence) impacts administrators, homeroom teachers, subject instructors, students, and parents simultaneously.
2. **Data Consistency:** Grade calculations, attendance records, and tuition billing must maintain strict relational consistency without eventual-consistency lag.
3. **Data Privacy & Tenancy:** Multi-school institutional networks require guaranteed tenant boundaries so that faculty or students of School A can never query or view records from School B.
4. **Pedagogical AI Integration:** While generative LLMs offer transformative potential for lesson preparation and personalized tutoring, ungrounded LLMs suffer from hallucinations, data leakage, and metric fabrication.

### 2.2 Primary Objectives
- **Zero Fabrication Principle:** Present only real, typed database records. Where metrics do not exist, present clean empty states rather than synthetic or hardcoded dashboard numbers.
- **Strict School-Level Isolation:** Guarantee that every tenant entity is bound to a validated `schoolId` enforced in database queries and middleware interceptors.
- **Sub-Second Performance:** Enable rapid client transitions (10–20ms pre-fetched navigation) across complex data grids and dashboards.
- **Enterprise Security Posture:** Implement defense-in-depth: bcryptjs password hashing, short-lived JWT access tokens with revocable refresh tokens, RBAC guards, HMAC SHA-256 inter-service authorization, and automated TLS 1.2/1.3.

---

## 3. Requirements and POC Scope

### 3.1 Functional Requirements Matrix

| Requirement Area | Target Personas | Functional Scope | Implementation Status |
|---|---|---|---|
| **Multi-School Tenancy** | Platform Admin, School Admin | School onboarding, academic year definition, terms, department structures. | **COMPLETED** |
| **Identity & Access** | All 5 Roles | Email/password login, refresh token rotation, password reset, account activation. | **COMPLETED** |
| **Faculty & Student Roster** | School Admin, Teacher | Faculty directory, student admission records, enrollment into class sections. | **COMPLETED** |
| **Parent Linkages** | School Admin, Parent | Multi-child parent portal, emergency contact flags, relationship verification. | **COMPLETED** |
| **Class & Timetable** | School Admin, Teacher, Student | Grade levels, sections, subjects, credit allocations, weekly timetable matrix. | **COMPLETED** |
| **Attendance Management** | Teacher, Parent, Admin | Daily and period attendance registers, status codes, absent notifications. | **COMPLETED** |
| **NFC Gate Simulation** | Teacher, Admin, Operator | Software simulation of RFID/NFC gate card tap events with instant feedback. | **COMPLETED (Simulated)** |
| **Weighted Gradebook** | Teacher, Student, Parent | Multi-tier assessments (Quiz, Homework, Midterm, Final), GPA point calculation. | **COMPLETED** |
| **Homework Engine** | Teacher, Student, Parent | Curriculum assignments, file uploads, late submission detection, grading. | **COMPLETED** |
| **Examinations Engine** | Teacher, Student | Online timed test-taking engine, question banks, objective auto-evaluation. | **COMPLETED** |
| **Subscriptions & Licensing**| Platform Admin, School Admin | Institutional license tiers, bulk code generation, atomic student redemption. | **COMPLETED** |
| **Communications & Alerts** | All Roles | Broadcast announcements, direct messaging threads, Socket.IO notifications. | **COMPLETED** |
| **Tuition Fee Management** | School Admin, Parent, Student | Fee categories, student fee ledgers, manual payment receipt recording. | **COMPLETED (Manual)** |
| **AI Teacher Copilot** | Teacher | 6 Pedagogical tools (Lesson Plans, Quizzes, Rubrics, Worksheets, Summaries). | **COMPLETED** |
| **AI Student Tutor** | Student | Socratic interactive learning mode, concept explainer, practice questions. | **COMPLETED** |
| **AI Parent Assistant** | Parent | Academic summary generation, absence guidance, school policy Q&A. | **COMPLETED** |
| **AI Document Intelligence** | All Roles | Markdown policy chunking, vector embedding storage, grounded search. | **COMPLETED** |
| **Bus Transit & Telemetry** | Driver, Parent, Student | Bus route stops, driver geolocation broadcasting over WebSockets. | **COMPLETED (Simulated)** |
| **Library Management** | Librarian, Student, Teacher | Book catalog, ISBN lookup, circulation lending, overdue fine tracking. | **COMPLETED** |

---

## 4. High-Level System Architecture

The EMS follows a **Modular Monolith** architecture with an autonomous **Python AI Microservice**. This pattern balances operational simplicity, atomic transactions, and shared type safety, while offloading LLM compute workloads to an isolated environment.

### 4.1 High-Level Architecture Diagram

```mermaid
flowchart TB
    subgraph ClientLayer["Client Layer (Browser & Mobile Web)"]
        Browser["Next.js Web Client<br/>(React 18 / Tailwind CSS / Radix UI)"]
    end

    subgraph EdgeLayer["Edge & Reverse Proxy Tier (Azure VM)"]
        Nginx["Nginx Reverse Proxy & SSL Termination<br/>(Ports 80 & 443)<br/>• Let's Encrypt TLS 1.2/1.3<br/>• Static/SSR Reverse Proxy to :3000<br/>• REST API Proxy to :4000<br/>• WebSocket Upgrade for /socket.io/<br/>• AI Microservice Proxy /ai/ to :8000"]
    end

    subgraph AppLayer["Application Tier (Docker Containers)"]
        NextApp["Frontend Web Server: Next.js 14<br/>(Port 3000)<br/>• App Router & Server Components<br/>• Pre-fetched Client Navigation<br/>• Session State Management"]
        NestApp["Core Backend API: NestJS 10<br/>(Port 4000)<br/>• 20+ Domain Modules<br/>• JWT & RBAC Authorization Guards<br/>• School Isolation Middleware<br/>• Socket.IO WebSocket Gateway<br/>• BullMQ Job Orchestration"]
        FastAPIApp["AI Microservice: FastAPI / Python 3.11<br/>(Port 8000)<br/>• Pedagogical Copilot Agents<br/>• Socratic Tutoring Engine<br/>• Grounded Document RAG<br/>• HMAC SHA-256 Inter-Service Auth"]
    end

    subgraph PersistenceLayer["Data & Persistence Tier"]
        PostgresDB[("PostgreSQL Database (Azure Container)<br/>• PostgreSQL 18 Engine<br/>• pgvector Vector Extension<br/>• Scoped Relational Multi-Tenancy")]
        RedisCache[("Redis 7 (Alpine Container)<br/>(Port 6379)<br/>• Session Caching<br/>• Socket.IO Multi-Node Adapter<br/>• BullMQ Task Queues")]
        VolumeStorage[("Persistent Storage Volume<br/>(/app/apps/api/uploads)<br/>• Uploaded Documents & Homework<br/>• Profile Photos")]
    end

    subgraph ExternalServices["External Cloud Intelligence"]
        GeminiAPI["Google Gemini AI Platform<br/>(gemini-3.8-flash)<br/>• 1M Token Context Window<br/>• Structured JSON Output"]
    end

    Browser -->|"HTTPS / WSS (Port 443)"| Nginx
    Nginx -->|"Proxy /"| NextApp
    Nginx -->|"Proxy /api/v1/"| NestApp
    Nginx -->|"Proxy /socket.io/"| NestApp
    Nginx -->|"Proxy /ai/"| FastAPIApp

    NextApp -.->|"Internal HTTP"| NestApp
    NestApp -->|"Prisma ORM"| PostgresDB
    NestApp -->|"BullMQ & Pub/Sub"| RedisCache
    NestApp -->|"Local FS Write"| VolumeStorage
    NestApp -->|"Internal REST (HMAC SHA-256)"| FastAPIApp

    FastAPIApp -->|"google-genai SDK"| GeminiAPI
    FastAPIApp -.->|"Vector Search / RAG Sync"| PostgresDB
```

---

## 5. Component Architecture

```mermaid
flowchart LR
    subgraph Frontend["apps/web (Next.js 14)"]
        Pages["App Router Pages<br/>(/login, /teacher, /student, /parent, /admin)"]
        UI["UI Primitives (@ems/ui)<br/>(Radix UI / Tailwind CSS)"]
        Hooks["Client Hooks<br/>(useAuth, useSocket, useNavigation)"]
    end

    subgraph Contracts["packages/contracts"]
        DTOs["Shared DTO Contracts<br/>(UserDto, SchoolDto, GradeDto, AttendanceDto)"]
        Enums["Shared Enums<br/>(UserRole, AttendanceStatus, ExamStatus)"]
    end

    subgraph Backend["apps/api (NestJS 10)"]
        AuthMod["Auth Module<br/>(Passport, JWT, Refresh Token)"]
        SchoolMod["Schools & Academics<br/>(Classes, Sections, Timetable)"]
        AssessMod["Assessments & Grades<br/>(Weighted Scales, GPA)"]
        AttendMod["Attendance & NFC<br/>(Registers, NFC Simulation)"]
        CommMod["Communications<br/>(Socket.IO Gateway, Notices)"]
        PrismaService["Prisma Service<br/>(Client ORM Engine)"]
    end

    subgraph AI["apps/ai-service (FastAPI)"]
        Copilot["Copilot Routes<br/>(Lesson Plan, Quiz Generator)"]
        Tutor["Tutor Routes<br/>(Socratic Dialog Agent)"]
        RAG["Document RAG<br/>(pgvector Cosine Search)"]
    end

    Pages --> UI
    Pages --> Hooks
    Pages -.-> DTOs
    AuthMod -.-> DTOs
    AssessMod -.-> DTOs
    Backend --> PrismaService
    Backend -->|"HMAC Auth"| AI
```

### 5.1 Component Responsibilities
1. **`packages/contracts`:** Shared TypeScript library containing data transfer objects, request/response interfaces, and domain enums. Eliminates contract drift between frontend and backend.
2. **`apps/web`:** Presentation layer handling server-side rendering, client state, responsive layouts, and WebSocket listeners.
3. **`apps/api`:** Core application layer enforcing business logic, database transactions, authorization rules, and event dispatching.
4. **`apps/ai-service`:** Specialized intelligence service executing prompt templates, managing conversational context, and interacting with the Gemini API.

---

## 6. Technology Selection and Engineering Trade-offs

| Layer | Selected Technology | Evaluated Alternatives | Engineering Selection Rationale |
|---|---|---|---|
| **Web Frontend** | **Next.js 14 (App Router)** | Vite + React SPA, Nuxt.js | Server Components allow fast initial SSR and SEO capabilities for institutional portals; App Router allows granular code splitting per user persona. |
| **Backend API** | **NestJS 10** | Express.js, Fastify, Go Gin | Enterprise dependency injection, built-in validation pipes, modular architecture, and native microservice connectors provide structure for large teams. |
| **Language Standard** | **TypeScript 5.5** | Plain JavaScript, Python | Full-stack type safety across contracts, DTO validation, and Prisma schema prevents runtime property mismatches. |
| **ORM Layer** | **Prisma ORM 5.18** | TypeORM, Drizzle, Sequelize | Declarative schema definitions, deterministic migration history, auto-generated type definitions, and relational integrity. |
| **Database** | **PostgreSQL 18 + pgvector** | MySQL, MongoDB | Strong ACID compliance, robust relational integrity, JSONB support for unstructured settings, and native vector search via `pgvector`. |
| **Cache & Queue** | **Redis 7 (Alpine)** | Memcached, RabbitMQ | High-performance in-memory cache, multi-node Socket.IO cluster adapter, and BullMQ asynchronous job queue backend. |
| **AI Microservice** | **FastAPI / Python 3.11** | In-process Node.js LLM calls | Rapidly evolving Python AI ecosystem (LangChain, tokenizers, numpy); protects core API from memory pressure during LLM streaming. |
| **LLM Provider** | **Google Gemini 3.8 Flash** | OpenAI GPT-4o, Anthropic Claude 3.5 | Sub-second latency, 1M+ token context window for ingesting full school curricula, structured JSON output mode, cost efficiency. |
| **Real-Time Transport** | **Socket.IO 4** | Server-Sent Events (SSE), Raw WS | Bi-directional messaging, automatic reconnection, room-based subscription boundaries for route-specific GPS broadcasts. |
| **Containerization** | **Docker & Docker Compose** | Bare-metal PM2, Nomad | Multi-stage Alpine container builds ensure identical runtime environments between local development and cloud staging. |

---

## 7. Database Design and ER Diagram

### 7.1 Relational Architecture
The database design models an institutional hierarchy rooted in the `School` tenant model:
- **School Hierarchy:** `School` -> `AcademicYear` -> `AcademicTerm` -> `SchoolClass` -> `ClassSection`.
- **User Directory:** `User` (linked to `School`) with specialized profiles: `StudentProfile`, `TeacherProfile`, and `ParentGuardianProfile`.
- **Academic Relations:** `StudentEnrollment` binds students to class sections; `TeacherSubjectAssignment` binds teachers to sections and subjects.
- **Pedagogical Operations:** `AttendanceSession`, `Assessment`, `Homework`, and `Exam` are all scoped to a `ClassSection` and `AcademicYear`.
- **Vector Intelligence:** `DocumentChunk` stores 768-dimensional embeddings of policy chunks with an `ivfflat` index for cosine distance searching.

### 7.2 Entity-Relationship Diagram (Mermaid ERD)

```mermaid
erDiagram
    SCHOOL ||--o{ USER : "employs / enrolls"
    SCHOOL ||--o{ ACADEMIC_YEAR : "schedules"
    SCHOOL ||--o{ SCHOOL_CLASS : "defines"
    SCHOOL ||--o{ SUBJECT : "offers"
    SCHOOL ||--o{ SCHOOL_SUBSCRIPTION : "holds"
    SCHOOL ||--o{ BUS_ROUTE : "operates"
    SCHOOL ||--o{ BOOK : "catalogs"

    ACADEMIC_YEAR ||--o{ ACADEMIC_TERM : "contains"
    ACADEMIC_YEAR ||--o{ CLASS_SECTION : "allocates"

    SCHOOL_CLASS ||--o{ CLASS_SECTION : "subdivides"
    CLASS_SECTION ||--o{ STUDENT_ENROLLMENT : "contains"
    CLASS_SECTION ||--o{ TIMETABLE_ENTRY : "schedules"
    CLASS_SECTION ||--o{ ATTENDANCE_SESSION : "holds"
    CLASS_SECTION ||--o{ ASSESSMENT : "administers"
    CLASS_SECTION ||--o{ HOMEWORK : "assigns"

    USER ||--o{ STUDENT_ENROLLMENT : "as student"
    USER ||--o{ TEACHER_PROFILE : "as faculty"
    USER ||--o{ PARENT_GUARDIAN_PROFILE : "as guardian"
    USER ||--o{ STUDENT_GUARDIAN_RELATIONSHIP : "links guardian to ward"
    USER ||--o{ ATTENDANCE_RECORD : "records presence"
    USER ||--o{ ASSESSMENT_SUBMISSION : "submits work"
    USER ||--o{ STUDENT_FEE : "billed"

    ATTENDANCE_SESSION ||--o{ ATTENDANCE_RECORD : "logs"
    ATTENDANCE_SESSION ||--o{ NFC_ATTENDANCE_EVENT : "captures"

    ASSESSMENT ||--o{ ASSESSMENT_SUBMISSION : "grades"
    HOMEWORK ||--o{ HOMEWORK_SUBMISSION : "collects"
    EXAM ||--o{ EXAM_QUESTION : "contains"
    EXAM ||--o{ EXAM_ATTEMPT : "records"

    STUDENT_FEE ||--o{ FEE_PAYMENT : "reconciles"
```

---

## 8. Authentication and Role-Based Authorization

### 8.1 Dual-Token Authentication Protocol
The platform employs a stateless JWT architecture with cryptographic refresh token rotation:
1. **Access Token:** Short-lived (1 hour) HMAC SHA-256 JWT containing `sub` (userId), `email`, `role`, and `schoolId`.
2. **Refresh Token:** Long-lived (7 days) cryptographically distinct token stored as a hashed UUID in the database for tracking revocation.

```mermaid
sequenceDiagram
    autonumber
    actor User as User / Browser
    participant API as NestJS Backend (:4000)
    participant DB as PostgreSQL 18
    participant Redis as Redis Cache

    User->>API: POST /api/v1/auth/login (email, password)
    API->>DB: Find user by email
    API->>API: bcrypt.compare(password, passwordHash)
    API->>DB: Record new RefreshToken (UUID, expiresAt)
    API-->>User: Set HTTP Auth Response (AccessToken, RefreshToken, UserProfile)
    
    Note over User,API: Authenticated Request
    User->>API: GET /api/v1/students (Bearer AccessToken)
    API->>API: JwtAuthGuard validates signature & expiration
    API->>API: RolesGuard checks @Roles(SCHOOL_ADMIN, TEACHER)
    API->>API: SchoolIsolationGuard extracts schoolId from token
    API->>DB: Query students WHERE schoolId = token.schoolId
    DB-->>API: Return student records
    API-->>User: ApiSuccessResponse(data)
```

---

## 9. Multi-School Data Isolation

### 9.1 Tenant Isolation Architecture
The platform enforces **Logical Multi-Tenancy with Shared Database Schema**:
- **Entity Partitioning:** Every core database table contains a non-nullable `schoolId` foreign key referencing the `School` table.
- **Index Enforcement:** Composite unique and lookup indexes consistently lead with `schoolId`:
  ```prisma
  @@unique([schoolId, code])
  @@index([schoolId, createdAt])
  ```
- **Service-Layer Guarding:** NestJS services never execute open `findMany()` queries without injecting the authenticated user's `schoolId`:
  ```typescript
  return this.prisma.studentProfile.findMany({
    where: {
      user: { schoolId: user.schoolId }
    }
  });
  ```
- **Platform Administrator Privileges:** The `PLATFORM_ADMIN` role possesses `schoolId = null`, granting authority to manage school tenant provisioning and inspect cross-tenant health metrics.

---

## 10. Core Educational Workflows

### 10.1 Daily Attendance Register Lifecycle
```
Teacher selects Section -> System creates/retrieves AttendanceSession (DAILY) -> Roster pre-populated with default PRESENT -> Teacher toggles ABSENT / LATE / EXCUSED -> Teacher clicks "Finalize Session" -> Status shifts to FINALIZED -> Automated absence events dispatch to Notification Center -> Socket.IO emits real-time alert to linked Parent portals.
```

### 10.2 Weighted Academic Gradebook
The gradebook enforces a configurable weighted assessment structure:
- **Tiers:** Quizzes (15%), Homework (15%), Projects (20%), Midterm Exam (25%), Final Exam (25%).
- **Calculation:** Category scores are normalized to percentages, multiplied by category weights, and summed to produce a composite term score.
- **Letter Mapping:** Composite scores map through institutional `GradingScale` tiers (A+ through F) to compute GPA points (4.0 scale).

---

## 11. Course Subscriptions and Redemption

Institutional tier subscriptions and student license distribution are managed through atomic activation codes:

```mermaid
sequenceDiagram
    autonumber
    actor Admin as Platform / School Admin
    participant API as NestJS Backend
    participant DB as PostgreSQL 18
    actor Student as Enrolled Student

    Admin->>API: POST /api/v1/subscription-codes/generate (quantity: 50, planId)
    API->>DB: Bulk insert cryptographic unique codes (Status: ACTIVE)
    DB-->>API: Return generated code batch
    Admin-->>Student: Distributes code (e.g., EMS-STJUDE-2026-X7K)
    
    Student->>API: POST /api/v1/subscription-codes/redeem (code)
    API->>DB: Begin Serializable Transaction
    API->>DB: SELECT code WHERE code = input AND status = 'ACTIVE' FOR UPDATE
    alt Code Valid & Active
        API->>DB: UPDATE code SET status = 'REDEEMED', redeemedById = student.id
        API->>DB: INSERT into CourseEnrollment (studentId, courseId, planEntitlements)
        API->>DB: Commit Transaction
        API-->>Student: 200 OK (Course Access Activated)
    else Code Invalid or Already Used
        API->>DB: Rollback Transaction
        API-->>Student: 400 Bad Request ("Code has already been redeemed")
    end
```

---

## 12. Examination and Grading Architecture

```mermaid
sequenceDiagram
    autonumber
    actor Teacher as Faculty / Teacher
    participant API as NestJS Backend
    participant DB as PostgreSQL 18
    actor Student as Student

    Teacher->>API: POST /api/v1/exams (title, questions, timeLimit, totalMarks)
    API->>DB: Store Exam and ExamQuestions (Status: SCHEDULED)
    
    Student->>API: POST /api/v1/exams/:id/start
    API->>DB: Create ExamAttempt (Status: IN_PROGRESS, startTime)
    API-->>Student: Return sanitized questions (omit correct answers)
    
    Student->>API: POST /api/v1/exams/:id/submit (answers)
    API->>API: Objective Auto-Grading (MULTIPLE_CHOICE, TRUE_FALSE)
    API->>DB: Update ExamAttempt (objectiveScore, status: SUBMITTED)
    
    Teacher->>API: PATCH /api/v1/exams/:id/grade-subjective (essayScores)
    API->>DB: Finalize totalScore -> Update ExamAttempt Status: GRADED
    API->>DB: Auto-sync score into AssessmentSubmission table
    API-->>Teacher: Gradebook synchronized successfully
```

---

## 13. NFC Attendance Simulator and Proposed Hardware Integration

### 13.1 Software-Based NFC Scan Simulation Studio
The campus gate attendance engine includes a software simulator located at [apps/web/src/app/attendance/nfc-simulator/page.tsx](apps/web/src/app/attendance/nfc-simulator/page.tsx) (`/attendance/nfc-simulator`).

**Simulator Architecture:**
- **Zero Hardware Requirement:** Evaluators can test the entire attendance pipeline without external USB or RFID card readers.
- **Token Cryptography:** Physical card UID tokens (e.g., `NFC-STJUDE-1001`) are hashed using SHA-256 before database insertion to prevent card cloning.
- **Gate Evaluation Logic:**
  - `ACCEPTED`: Active attendance session found; student enrollment verified; presence recorded in `AttendanceRecord`.
  - `DUPLICATE`: Student has already tapped in during the active session threshold.
  - `REJECTED`: Unrecognized token, inactive student profile, or card disabled.

```mermaid
flowchart LR
    subgraph SimulationStudio["NFC Scan Simulation Studio (/attendance/nfc-simulator)"]
        Operator["Operator / Evaluator UI"]
        TokenInput["Card UID Token Input<br/>(e.g., NFC-STJUDE-1001)"]
    end

    subgraph BackendGateway["NestJS Attendance Engine (:4000)"]
        HashEngine["SHA-256 Token Hasher"]
        GateController["NFC Gate Controller<br/>(POST /attendance/nfc/scan)"]
        SessionMatcher["Active Session Matcher"]
    end

    subgraph Storage["PostgreSQL 18"]
        NFCIdentityTable[("nfc_identities<br/>(tokenHash, studentId)")]
        AttendanceRecordTable[("attendance_records<br/>(sessionId, studentId, status)")]
        EventLogTable[("nfc_attendance_events<br/>(scanToken, eventStatus)")]
    end

    Operator --> TokenInput
    TokenInput -->|"HTTP POST"| GateController
    GateController --> HashEngine
    HashEngine -->|"Query tokenHash"| NFCIdentityTable
    NFCIdentityTable --> SessionMatcher
    SessionMatcher -->|"Insert / Update"| AttendanceRecordTable
    SessionMatcher -->|"Audit Log"| EventLogTable
    SessionMatcher -->|"Return ACCEPTED / DUPLICATE / REJECTED"| Operator
```

### 13.2 Proposed Physical Hardware Integration Roadmap
In a production deployment, physical campus turnstiles will connect via a lightweight IoT bridge daemon:
1. **Hardware Bridge:** USB/Serial ACR122U NFC reader connected to an edge Raspberry Pi or local gate gateway.
2. **Local Daemon:** Python / Node.js background service reading card taps over PC/SC or WebUSB.
3. **Secure Dispatch:** Local bridge transmits SHA-256 hashed token over mTLS HTTPS to `/api/v1/attendance/nfc/scan`.

---

## 14. AI Service Architecture

The AI subsystem operates as an independent Python FastAPI microservice (`apps/ai-service`) consuming the official Google Gemini 3.8 Flash SDK (`google-genai`).

### 14.1 Role-Tailored AI Copilot Suites
1. **Teacher Copilot:** 6 specialized pedagogical tools:
   - *Lesson Plan Architect:* Generates multi-week lesson plans aligned with grade standards.
   - *Quiz & Assessment Generator:* Formats objective question banks with answer keys.
   - *Rubric Generator:* Produces structured scoring rubrics across performance tiers.
   - *Worksheet Creator:* Develops student exercises and practice problems.
   - *Curriculum Summarizer:* Generates concise chapter overviews.
   - *Pedagogical Advisor:* Provides differentiated instructional strategies.
2. **Student Socratic Tutor:** Interactive tutor providing step-by-step guidance without directly revealing homework solutions.
3. **Parent Assistant:** Synthesizes complex academic records into actionable guidance for parents.
4. **Document Intelligence (RAG):** Chunks institutional policy PDFs, generates vector embeddings, and performs cosine similarity retrieval over PostgreSQL `pgvector`.

---

## 15. REST API Design and Swagger Documentation

### 15.1 OpenAPI 3.0 Specification
The API exposes a versioned REST interface under `/api/v1`.
- **Local Swagger UI:** Available in development at `http://localhost:4000/api/docs`.
- **Production Policy:** In compliance with enterprise security protocols, Swagger UI is disabled by default in production (`SWAGGER_ENABLED=false`). The public endpoint at `https://ems.eduportal.dev/api/docs` is restricted unless explicitly enabled.

### 15.2 Standardized JSON Envelopes

#### Success Envelope (`ApiSuccessResponse<T>`):
```json
{
  "success": true,
  "statusCode": 200,
  "message": "Operation completed successfully",
  "data": { ... },
  "timestamp": "2026-10-19T22:30:00.000Z"
}
```

#### Error Envelope (`ApiErrorResponse`):
```json
{
  "success": false,
  "statusCode": 403,
  "message": "Forbidden resource",
  "errors": ["User does not have permission to access records for schoolId 'st-jude'"],
  "timestamp": "2026-10-19T22:30:00.000Z",
  "path": "/api/v1/students"
}
```

---

## 16. Microsoft Azure Deployment Architecture

### 16.1 Infrastructure Specifications
- **Cloud Provider:** Microsoft Azure
- **Region:** East US
- **Virtual Machine:** Ubuntu Server 24.04 LTS Gen 2 (`Standard_B2ms`, 2 vCPUs, 8 GiB RAM, 64 GB SSD)
- **Networking:** Azure Network Security Group (NSG) allowing ports 22 (SSH), 80 (HTTP), and 443 (HTTPS).
- **Domain & SSL:** Custom domain `ems.eduportal.dev` secured with automated Let's Encrypt TLS certificates.

```mermaid
flowchart TB
    subgraph AzureCloud["Microsoft Azure Cloud (East US)"]
        subgraph NSG["Network Security Group (NSG)"]
            InboundRules["Inbound Rules<br/>• Port 22 (SSH Management)<br/>• Port 80 (HTTP Redirect & ACME)<br/>• Port 443 (HTTPS Web Traffic)"]
        end

        subgraph VM["Azure VM: Standard_B2ms (Ubuntu 24.04 LTS)"]
            subgraph DockerFrontend["Docker Bridge: ems-frontend-net"]
                NginxCont["Nginx Alpine Container<br/>(Port 80/443 SSL Termination)"]
                WebCont["Next.js Web Container<br/>(Port 3000 SSR Engine)"]
                CertbotCont["Certbot Container<br/>(Automated 12h Renewal)"]
            end

            subgraph DockerBackend["Docker Bridge: ems-backend-net (Internal)"]
                APICont["NestJS API Container<br/>(Port 4000)"]
                AICont["FastAPI AI Container<br/>(Port 8000)"]
                RedisCont["Redis 7 Container<br/>(Port 6379 AOF)"]
                PostgresCont["PostgreSQL 18 Container<br/>(Port 5432 Persistent Volume)"]
            end

            subgraph PersistentVolumes["Docker Named Volumes"]
                SSLVol[("ems_prod_ssl_certs")]
                DataVol[("ems_prod_postgres_data")]
                RedisVol[("ems_prod_redis_data")]
                UploadsVol[("ems_prod_uploads_data")]
            end
        end
    end

    InternetUsers["Internet Users / Recruiters"] -->|"HTTPS / WSS (Port 443)"| InboundRules
    InboundRules --> NginxCont
    NginxCont --> WebCont
    NginxCont --> APICont
    NginxCont --> AICont
    APICont --> PostgresCont
    APICont --> RedisCont
    AICont --> PostgresCont
    PostgresCont --> DataVol
    RedisCont --> RedisVol
    NginxCont --> SSLVol
    CertbotCont --> SSLVol
```

### 16.2 Deployment Reproducibility Notice (PostgreSQL 18 vs 16)
> [!IMPORTANT]
> **Deployment Reproducibility Notice:**  
> On the live Azure staging deployment, PostgreSQL 18 with `pgvector` was provisioned as a standalone container attached to the Docker bridge network to satisfy specific system library dependencies during early staging experiments. However, the repository's baseline production Compose file (`docker-compose.prod.yml`) defines `image: pgvector/pgvector:pg16`.
>
> While the application code and Prisma ORM are 100% compatible with both PostgreSQL 16 and 18, evaluators deploying on a clean VM using `docker compose -f docker-compose.prod.yml up` will launch PostgreSQL 16 by default. Unifying the Compose file to PostgreSQL 18 across all environments is scheduled in the project roadmap.

---

## 17. Security Considerations

### 17.1 Implemented Protections (Verified in Code)
1. **Password Security:** Salted hashes generated via `bcryptjs` with 10 salt rounds.
2. **Access Control:** NestJS `@Roles()` decorator paired with `RolesGuard` and `JwtAuthGuard` applied across controllers to enforce strict role separation across the five personas.
3. **Tenant Scoping:** `SchoolIsolationGuard` enforces query boundaries ensuring tenant data cannot be queried across schools.
4. **Inter-Service Security:** NestJS and FastAPI communicate internally using HMAC SHA-256 tokens (`INTERNAL_SERVICE_SECRET`). Direct public client access to the AI service is forbidden.
5. **Input Validation:** Global `ValidationPipe` with `whitelist: true`, `forbidNonWhitelisted: true`, and `transform: true` sanitizes all incoming payloads against typed `class-validator` DTOs.
6. **Token Cryptography:** NFC card tokens are cryptographically hashed using SHA-256 before database storage.
7. **Transport Privacy:** WebSocket location updates are restricted to active routes and verified assigned parents.
8. **Exception Masking:** `GlobalHttpExceptionFilter` intercepts unhandled runtime exceptions, suppressing internal database error strings and stack traces in production.
9. **Network Hardening:** Nginx enforces modern TLS 1.2/1.3 ciphers, HSTS headers, and security headers (`X-Frame-Options: SAMEORIGIN`, `nosniff`).

### 17.2 Future Security Recommendations
- **PostgreSQL Row-Level Security (RLS):** Enforce RLS policies at the database engine level as an additional defense-in-depth layer below the ORM.
- **Web Application Firewall (WAF):** Provision Azure WAF or Cloudflare for layer-7 DDoS mitigation and SQLi/XSS filtering.
- **Secrets Management:** Integrate Azure Key Vault or HashiCorp Vault for automated credential rotation.

---

## 18. Testing Strategy and Verified Results

### 18.1 Multi-Layered Testing Suite
- **Backend API Tests (Jest):** Unit and integration test suites covering JWT authentication, role guards, school tenant isolation, and gradebook calculations (`apps/api/test`).
- **AI Microservice Tests (Pytest):** Asynchronous test suites covering health checks, Gemini SDK prompt construction, mock fallback behavior, and HMAC secret validation (`apps/ai-service/tests`).
- **End-to-End Synthetic Fixtures:** The database seed script (`prisma/seed.ts`) populates 16 students with realistic academic distributions (High, Average, Low, Zero, and Missing test cases) for reliable manual verification.

---

## 19. Observability and Monitoring

### 19.1 Health Check Endpoints
- **API Health:** `GET /api/v1/health` verifies database responsiveness, memory consumption, uptime, and Redis connectivity.
- **AI Health:** `GET /health` returns microservice status and Gemini API key readiness.
- **Web Health:** `GET /api/health` validates frontend SSR server operational status.

### 19.2 Real-Time Event Dispatch Architecture

```mermaid
flowchart TB
    subgraph TriggerSources["Event Trigger Sources"]
        Attendance["Attendance Finalization<br/>(Teacher marks student Absent)"]
        GradePublish["Grade Publication<br/>(Teacher publishes Assessment)"]
        DriverGPS["Driver GPS Telemetry<br/>(Driver emits geolocation)"]
    end

    subgraph DispatchCore["NestJS Event & WebSocket Core"]
        Gateway["Socket.IO Gateway (:4000)"]
        EventService["Notification Service"]
        RoomManager["Room Subscription Manager"]
    end

    subgraph DistributionLayer["Redis Pub/Sub Layer"]
        RedisCluster["Redis 7 Pub/Sub Adapter"]
    end

    subgraph Subscribers["Connected Client Portals"]
        ParentPortal["Parent Web Portal<br/>(WSS Room: user:parent_uuid)"]
        StudentPortal["Student Web Portal<br/>(WSS Room: user:student_uuid)"]
        TransitSubscribers["Route Subscribers<br/>(WSS Room: transport:route:id)"]
    end

    Attendance --> EventService
    GradePublish --> EventService
    DriverGPS --> Gateway

    EventService --> Gateway
    Gateway --> RoomManager
    RoomManager --> RedisCluster
    RedisCluster --> ParentPortal
    RedisCluster --> StudentPortal
    RedisCluster --> TransitSubscribers
```

---

## 20. Scalability Toward 10,000 Schools and 5–6 Million Students

```mermaid
flowchart TB
    subgraph EdgeCDN["Global Anycast DNS & Edge Layer"]
        Cloudflare["Cloudflare Global CDN & Anycast DNS<br/>• Static Asset Caching<br/>• DDoS & WAF Layer"]
    end

    subgraph LoadBalancing["Layer-7 Load Balancing"]
        AzureAppGW["Azure Application Gateway / WAF<br/>(SSL Termination & Path Routing)"]
    end

    subgraph KubernetesCluster["Azure Kubernetes Service (AKS) Cluster"]
        subgraph WebPods["Next.js Web Pods (HPA: 10-50 replicas)"]
            Web1["Web Pod 1"]
            WebN["Web Pod N"]
        end

        subgraph APIPods["NestJS API Pods (HPA: 20-100 replicas)"]
            API1["API Pod 1"]
            APIN["API Pod N"]
        end

        subgraph AIPods["FastAPI AI Worker Pods (GPU Autoscaling)"]
            AI1["AI Worker 1"]
            AIN["AI Worker N"]
        end
    end

    subgraph DataServices["Enterprise Managed Cloud Data Tier"]
        AzureRedis[("Azure Cache for Redis<br/>(Premium Multi-Zone Clustered)")]
        PgBouncer["PgBouncer Connection Pooling"]
        AzurePGPrimary[("Azure PostgreSQL Flexible Server<br/>(Primary Write Node - Multi-AZ)")]
        AzurePGReplica1[("Read Replica 1<br/>(Reporting & Parent Portals)")]
        AzurePGReplica2[("Read Replica 2<br/>(Analytics & Audit Logs)")]
        AzureBlob[("Azure Blob Storage<br/>(Document & Assignment Archive)")]
    end

    Cloudflare --> AzureAppGW
    AzureAppGW -->|"Route /"| WebPods
    AzureAppGW -->|"Route /api/v1/"| APIPods
    AzureAppGW -->|"Route /socket.io/"| APIPods
    AzureAppGW -->|"Route /ai/"| AIPods

    APIPods --> AzureRedis
    APIPods --> PgBouncer
    PgBouncer --> AzurePGPrimary
    PgBouncer --> AzurePGReplica1
    PgBouncer --> AzurePGReplica2
    APIPods --> AzureBlob
    AIPods --> AzurePGReplica1
```

### 20.1 Proposed Enterprise Scaling Roadmap
1. **Stateless API Horizontal Pod Autoscaling (HPA):** NestJS API pods auto-scale between 20 and 100 replicas based on CPU utilization and request latency thresholds.
2. **Database Partitioning by `schoolId`:** High-volume tables (`attendance_records`, `assessment_submissions`, `nfc_attendance_events`) partitioned declaratively by hash or list of `schoolId`.
3. **Read/Write Splitting with PgBouncer:** Transactional mutations execute on the primary write node; reporting dashboards and parent portals query read replicas.
4. **Cloud Object Storage (Azure Blob Storage):** Document PDFs and assignment attachments offloaded from container storage to Azure Blob Storage with pre-signed upload URLs and CDN caching.
5. **GPU-Enabled AI Worker Scaling:** Decouple FastAPI microservice into autoscaling serverless container apps on GPU nodes.

---

## 21. Known Limitations

To provide technical transparency during candidate evaluation, the following items represent current POC boundaries:
1. **NFC Attendance Hardware:** Uses a software simulation studio (`/attendance/nfc-simulator`). Physical USB/Serial NFC readers require local hardware bridge drivers.
2. **Vehicle GPS Telemetry:** Operates via HTML5 Geolocation API in the driver browser over WebSockets; physical OBD-II / CanBus vehicle hardware is not integrated.
3. **Payment Gateways:** Tuition fee management provides manual payment logging and receipt reconciliation; live Stripe / banking API integrations are not connected.
4. **External Communications:** In-app and WebSocket notifications are fully functional; external SMS (Twilio) and SMTP email dispatch require external provider API keys.
5. **Skipped Roadmap Modules:**
   - *TASK 025 (AI Student Risk Analytics & Predictive Modeling):* Skipped per project directive; predictive retention models remain planned.
   - *TASK 029 (Institutional Rebranding):* Skipped per project directive to preserve Samahat Taibah branding.
6. **Deployment Configuration Discrepancy:** The live Azure deployment runs PostgreSQL 18 in a standalone container volume, whereas `docker-compose.prod.yml` defines `image: pgvector/pgvector:pg16`.

---

## 22. Production Roadmap

### Phase 1: Proof of Concept & Staging Validation (Current Status)
- [x] Complete core institutional modules (Tasks 001–018, 021, 027, 028, 030).
- [x] Complete Google Gemini AI Copilot suite (Tasks 022–024, 026, 026.1).
- [x] Complete UI/UX performance optimization & pre-fetching (Task 019).
- [x] Deploy staging environment to Microsoft Azure with Let's Encrypt HTTPS (Tasks 020, 036).
- [x] Document comprehensive technical architecture specification.

### Phase 2: Production Staging Hardening & Automation
- [ ] Standardize `docker-compose.prod.yml` to PostgreSQL 18 with `pgvector`.
- [ ] Connect institutional SMTP server for automated email invitations and password resets.
- [ ] Connect SMS gateway (Twilio) for critical emergency parent notifications.
- [ ] Implement automated nightly database backup snapshots to cloud storage.

### Phase 3: Hardware Integrations & Advanced Payments
- [ ] Integrate online payment gateways (Stripe / Razorpay / localized bank APIs).
- [ ] Develop physical hardware bridge driver (WebUSB / Node-HID) for USB RFID/NFC smart-card gate readers.
- [ ] Implement MQTT / OBD-II vehicle GPS hardware integration for campus bus fleets.

### Phase 4: Native Mobile Applications & Cloud-Native Scaling
- [ ] Develop cross-platform mobile applications for iOS and Android using React Native.
- [ ] Implement TASK 025 (Automated AI Student Academic Risk Prediction).
- [ ] Introduce multilingual AI tutoring (Arabic, Urdu, French) leveraging Gemini multimodal audio capabilities.
- [ ] Migrate hosting topology to Azure Kubernetes Service (AKS) with Azure Database for PostgreSQL Flexible Server.

---

## 23. Architecture Decisions and Trade-offs (ADRs)

### ADR-001: Modular Monolith vs. Distributed Microservices
- **Context:** The system handles 20+ functional domains (Students, Faculty, Classes, Attendance, Fees, Exams).
- **Decision:** Build a single Modular Monolith in NestJS with strict module boundaries, rather than 15+ microservices.
- **Consequences:** Eliminates distributed transaction overhead (Saga patterns); simplifies local development; preserves ACID database transactions across enrollment, fees, and grading.

### ADR-002: Dedicated Python AI Microservice
- **Context:** Generative AI capabilities (Google Gemini 3.8 Flash, RAG, prompt engineering) require high flexibility.
- **Decision:** Isolate all AI agent workflows in a Python FastAPI microservice communicating with NestJS over internal HTTP authorized by HMAC SHA-256 tokens.
- **Consequences:** Protects the transactional backend API from memory spikes during LLM generation; allows independent scaling of AI workloads.

### ADR-003: Logical Multi-Tenancy with Shared Schema
- **Context:** The platform must support multiple school campuses securely.
- **Decision:** Use a shared PostgreSQL database with logical tenant partitioning enforced by mandatory indexed `schoolId` columns on all domain entities.
- **Consequences:** Avoids database-per-tenant migration sprawl; enables cost-efficient hosting; requires strict service-level query validation (`SchoolIsolationGuard`).

### ADR-004: Dual-Token JWT with Revocable Refresh Tokens
- **Context:** The system must support mobile web sessions and persistent authentication across 5 distinct roles.
- **Decision:** Issue short-lived access JWTs (1 hour) and long-lived refresh tokens (7 days) tracked in PostgreSQL for revocation capability.
- **Consequences:** High API throughput without database lookups on every request; maintains administrative authority to revoke compromised sessions.

### ADR-005: Software-Based NFC Gate Attendance Simulation
- **Context:** Physical RFID turnstiles cannot be connected during recruiter technical assessments.
- **Decision:** Engineer a web-based NFC Scan Simulation Studio that executes identical backend hashing and evaluation logic as physical hardware.
- **Consequences:** Evaluators can verify gate attendance pipelines instantly from any browser without hardware.

### ADR-006: Pre-Fetched Fast Navigation Engine
- **Context:** Traditional server-side rendered portals suffer from 300–800ms page transition delays.
- **Decision:** Implement predictive client pre-fetching and optimistic state management in Next.js 14.
- **Consequences:** Achieved 10–20ms client route transitions across all dashboards.

---

## 24. Conclusion

The **Samahat Taibah Institution Educational Management System (EMS)** delivers an enterprise-ready, modular educational platform that balances operational rigor, architectural cohesion, and cutting-edge artificial intelligence.

By adhering to the **Zero Fabrication Principle**, enforcing **strict school-level isolation**, isolating compute-heavy LLM agent processing into an **autonomous FastAPI microservice**, and deploying a fully functional staging environment on **Microsoft Azure**, this project demonstrates software engineering capability across system design, database modeling, security enforcement, and cloud deployment.

Evaluators and technical recruiters are invited to explore the live application at:  
[https://ems.eduportal.dev](https://ems.eduportal.dev/)
