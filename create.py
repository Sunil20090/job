from docx import Document
from docx.shared import Inches, Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH

doc = Document()
sec = doc.sections[0]
sec.top_margin = Inches(0.65)
sec.bottom_margin = Inches(0.65)
sec.left_margin = Inches(0.75)
sec.right_margin = Inches(0.75)

doc.styles["Normal"].font.name = "Aptos"
doc.styles["Normal"].font.size = Pt(10)

def bullets(items, level=0):
    for x in items:
        p = doc.add_paragraph(style="List Bullet" if level == 0 else "List Bullet 2")
        p.add_run(x)

def nums(items):
    for x in items:
        doc.add_paragraph(x, style="List Number")

def code(text):
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Inches(0.25)
    r = p.add_run(text)
    r.font.name = "Consolas"
    r.font.size = Pt(8.5)

def heading(t, level=1):
    doc.add_heading(t, level=level)

# Cover
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("GLOBAL PROBLEM-SOLVING PLATFORM")
r.bold = True
r.font.size = Pt(24)
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("Product, System & Scalable Technical Architecture")
r.italic = True
r.font.size = Pt(14)
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.add_run("Problem posting • Expert proposals • Discussion • Project collaboration • Realtime chat • Payments • Reputation • Matching")
doc.add_page_break()

heading("1. Executive Summary")
doc.add_paragraph(
    "The proposed platform is a global problem-solving marketplace where any registered user can post a problem "
    "and other users around the world can provide solutions by submitting proposals. Users may maintain multiple "
    "skills and expertise areas. The problem owner reviews proposals, discusses requirements with potential solvers, "
    "accepts a proposal, and then collaborates with the selected user through a private project workspace and chat."
)
doc.add_paragraph(
    "The architecture should be scalable, secure, realtime-capable and suitable for both web and mobile clients. "
    "The recommended approach is a modular monolith first, using FastAPI, PostgreSQL, Redis, S3 and WebSockets. "
    "The modules should be designed so that high-load components can later be extracted into independent services."
)

heading("2. Product Vision")
doc.add_paragraph("The platform should make it easy to move from a problem to a trusted solution:")
nums([
    "Post a problem with a clear description and required skills.",
    "Allow qualified users from anywhere in the world to discover the problem.",
    "Allow users to submit proposals describing their approach, price and estimated completion time.",
    "Allow the problem owner to compare proposals and communicate with proposers.",
    "Allow the owner to select one proposal.",
    "Automatically create a project/contract from the accepted proposal.",
    "Enable private realtime chat and file sharing after acceptance.",
    "Allow the expert to deliver the solution and the owner to accept it.",
    "Support payment and payment release when paid work is enabled.",
    "Collect ratings and reviews to build reputation."
])

heading("3. Core Product Principle")
bullets([
    "One user account can both post problems and solve other users' problems.",
    "A user can have multiple skills, each with its own experience level.",
    "A problem can require multiple skills.",
    "A problem can receive multiple proposals.",
    "Normally only one proposal becomes the selected project.",
    "Private project chat becomes available after proposal acceptance.",
    "The system should support international users, currencies and time zones.",
    "Trust, reputation, moderation and security are first-class platform concerns."
])

heading("4. High-Level System Architecture")
code("""                         ┌───────────────────────────┐
                         │       CLIENT LAYER         │
                         │ Flutter Mobile / Web       │
                         │ Angular Web (optional)     │
                         └─────────────┬─────────────┘
                                       │
                              HTTPS / WebSocket
                                       │
                         ┌─────────────▼─────────────┐
                         │ Load Balancer / Nginx     │
                         │ API Gateway               │
                         └─────────────┬─────────────┘
                                       │
              ┌────────────────────────▼────────────────────────┐
              │                 FASTAPI BACKEND                  │
              │                                                  │
              │ Auth | Users | Skills | Problems | Proposals    │
              │ Projects | Discussion | Chat | Search           │
              │ Matching | Notifications | Payments | Ratings   │
              │ Moderation | Administration                     │
              └───────────────┬───────────────┬─────────────────┘
                              │               │
                    ┌─────────▼───────┐   ┌───▼──────────────┐
                    │ PostgreSQL      │   │ Redis            │
                    │ Transaction DB  │   │ Cache / Queue    │
                    └─────────────────┘   │ Pub/Sub / Limits │
                                          └───────┬──────────┘
                                                  │
                                         ┌────────▼────────┐
                                         │ Background      │
                                         │ Workers/Celery  │
                                         └────────┬────────┘
                                                  │
                              ┌───────────────────┼──────────────────┐
                              ▼                   ▼                  ▼
                            Email               FCM              Search
                         Notifications        Push             OpenSearch

                         AWS S3 = file/object storage""")

heading("5. Recommended Technology Stack")
stack = [
    ("Mobile", "Flutter", "Android and iOS"),
    ("Web", "Flutter Web or Angular", "Browser application"),
    ("Backend", "Python + FastAPI", "REST APIs, business logic and WebSockets"),
    ("Database", "PostgreSQL", "Transactional relational data"),
    ("Cache", "Redis", "Cache, rate limits, temporary data and realtime coordination"),
    ("Background jobs", "Celery + Redis", "Email, notifications, file processing"),
    ("Realtime", "WebSocket", "Chat, typing, read and online status"),
    ("Object storage", "AWS S3", "Attachments, documents, images and other files"),
    ("Push notifications", "Firebase Cloud Messaging", "Mobile notifications"),
    ("Search", "OpenSearch / Elasticsearch", "Full-text search and ranking"),
    ("Proxy", "Nginx", "TLS, routing and reverse proxy"),
    ("Containers", "Docker", "Deployment consistency"),
    ("CI/CD", "GitHub Actions", "Automated testing and deployment"),
    ("Monitoring", "Sentry + Prometheus/Grafana", "Errors, metrics and health"),
    ("Cloud", "AWS", "Scalable infrastructure")
]
table = doc.add_table(rows=1, cols=3)
table.style = "Light Shading Accent 1"
for i, h in enumerate(["Layer", "Technology", "Purpose"]):
    table.rows[0].cells[i].text = h
for row in stack:
    cells = table.add_row().cells
    for i, v in enumerate(row):
        cells[i].text = v

heading("6. Core Business Domains")
bullets([
    "Authentication and authorization",
    "Users and profiles",
    "Skills and expertise",
    "Problems",
    "Problem skills",
    "Proposals",
    "Proposal discussion",
    "Projects/contracts",
    "Private chat",
    "Attachments",
    "Notifications",
    "Payments",
    "Ratings and reputation",
    "Search and discovery",
    "Expert matching",
    "Reports, blocking and moderation",
    "Administration"
])

heading("7. User and Skill Architecture")
code("""users
-------------------------
id
username
email
password_hash
name
profile_image
country
timezone
bio
status
created_at
updated_at

skills
-------------------------
id
name
category_id
description

user_skills
-------------------------
id
user_id
skill_id
experience_years
skill_level
verified""")
doc.add_paragraph("Example:")
code("""User
 ├── Flutter       Expert
 ├── Dart          Expert
 ├── Python        Advanced
 ├── PostgreSQL    Advanced
 └── AWS           Intermediate""")

heading("8. Problem Architecture")
code("""problems
-------------------------
id
user_id
title
description
status
budget_min
budget_max
currency
priority
visibility
deadline
created_at
updated_at

problem_skills
-------------------------
problem_id
skill_id
importance""")
doc.add_paragraph("Recommended problem states:")
bullets(["DRAFT", "OPEN", "IN_DISCUSSION", "PROPOSAL_SELECTED", "IN_PROGRESS", "COMPLETED", "CANCELLED", "CLOSED"])

heading("9. Proposal Architecture")
code("""proposals
-------------------------
id
problem_id
user_id
description
price
currency
estimated_days
status
created_at
updated_at""")
doc.add_paragraph("Recommended proposal states:")
bullets(["SUBMITTED", "UNDER_REVIEW", "ACCEPTED", "REJECTED", "WITHDRAWN", "EXPIRED"])
doc.add_paragraph(
    "Proposal rules should prevent inconsistent states. The backend should validate ownership, duplicate active "
    "proposals, proposal deadlines and the rule that normally only one proposal can be selected."
)

heading("10. Discussion and Communication")
doc.add_paragraph(
    "Communication should be divided into two stages. Before acceptance, the platform can provide controlled "
    "proposal-level discussion for clarification. After acceptance, the selected expert receives a private project "
    "conversation with the problem owner."
)
code("""Problem
 ├── Proposal A ── Discussion
 ├── Proposal B ── Discussion
 └── Proposal C ── Discussion

Accepted Proposal
        │
        ▼
     Project
        │
        ▼
 Private Chat
        │
        ├── Messages
        └── Attachments""")

heading("11. Project / Contract Architecture")
code("""projects
-------------------------
id
problem_id
proposal_id
owner_id
expert_id
status
agreed_price
currency
start_date
expected_end_date
completed_at""")
doc.add_paragraph("Recommended project flow:")
code("""ACCEPT PROPOSAL
      ↓
CREATE PROJECT
      ↓
ENABLE PRIVATE CHAT
      ↓
IN PROGRESS
      ↓
SOLUTION SUBMITTED
      ↓
OWNER ACCEPTS
      ↓
COMPLETED
      ↓
PAYMENT / RATING""")

heading("12. Realtime Chat Architecture")
code("""Client A
   │ WebSocket
   ▼
Chat/API Server 1
   │
   ├──────── Redis Pub/Sub ────────┐
   │                               │
   ▼                               ▼
PostgreSQL                    Chat/API Server 2
                                   │ WebSocket
                                   ▼
                                Client B""")
doc.add_paragraph(
    "Messages must be persisted in PostgreSQL. Redis should coordinate events between multiple API instances. "
    "This avoids depending on one server's in-memory state and allows horizontal scaling."
)
bullets([
    "Message delivery",
    "Typing indicator",
    "Online/offline status",
    "Read receipts",
    "Attachment messages",
    "Conversation membership validation",
    "Message pagination",
    "Unread message counters"
])

heading("13. File and Attachment Architecture")
doc.add_paragraph(
    "Large files should not be stored directly in PostgreSQL. Use S3 object storage and store only metadata and storage keys in the database."
)
code("""Client
  ↓
Backend creates authorized upload URL
  ↓
Client uploads directly to S3
  ↓
Backend stores attachment metadata

attachments
-------------------------
id
problem_id / project_id
uploaded_by
file_name
file_size
mime_type
storage_key
created_at""")
bullets([
    "Use private buckets for private project files.",
    "Use temporary signed URLs for downloads.",
    "Validate file size and MIME type.",
    "Scan untrusted uploads where appropriate.",
    "Use CDN delivery for public assets."
])

heading("14. Expert Matching")
doc.add_paragraph(
    "The platform can automatically rank users who are likely to solve a problem. The first version should use a "
    "transparent scoring algorithm rather than immediately depending on machine learning."
)
code("""matching_score =
    skill_match
  + experience
  + rating
  + completed_projects
  + response_rate
  + availability
  + timezone/location fit""")
doc.add_paragraph("Example:")
code("""Required: Flutter + Python + AWS + PostgreSQL

Expert A → 92%
Expert B → 81%
Expert C → 64%""")
doc.add_paragraph(
    "Later, machine-learning recommendations can use historical proposal acceptance, completion success, ratings, "
    "response time and user preferences."
)

heading("15. Search and Discovery")
bullets([
    "Search problems by title, description and required skills.",
    "Search users/experts by skill and experience.",
    "Filter by budget, rating, availability and status.",
    "Support relevance-based ranking.",
    "Use PostgreSQL search for the MVP.",
    "Introduce OpenSearch/Elasticsearch as scale and search requirements grow."
])

heading("16. Notification Architecture")
code("""POST /proposal
      ↓
Save transaction
      ↓
Create notification/job event
      ↓
Return API response
      ↓
Background worker
   ├── Email
   ├── Push notification
   └── In-app notification""")
doc.add_paragraph(
    "The API should not wait for external email or push providers. Background processing keeps API response times predictable."
)

heading("17. Payment Architecture")
doc.add_paragraph(
    "If the platform supports paid solutions, payments should be associated with projects/contracts created from accepted proposals."
)
code("""Client
  │
  ▼
Payment Provider
  │
  │ Hold / platform flow where supported
  ▼
Expert performs work
  │
  ▼
Client accepts
  │
  ▼
Payment release""")
bullets([
    "Use provider webhooks.",
    "Make payment operations idempotent.",
    "Maintain transaction records.",
    "Implement reconciliation and failure handling.",
    "Support refunds/disputes according to business rules.",
    "Choose providers based on supported countries, currencies and applicable legal requirements."
])

heading("18. Ratings and Reputation")
code("""ratings
-------------------------
id
project_id
from_user_id
to_user_id
rating
review
created_at""")
doc.add_paragraph("A public expert profile can display:")
bullets([
    "Average rating",
    "Problems solved",
    "Projects completed",
    "Completion rate",
    "Response rate",
    "On-time completion",
    "Verified skills",
    "Reviews"
])
doc.add_paragraph("A two-way rating system can allow both client and expert to rate the completed collaboration.")

heading("19. Trust, Safety and Moderation")
bullets([
    "Report problem",
    "Report user",
    "Report proposal",
    "Report message",
    "Block user",
    "Admin moderation queue",
    "Spam and rate-limit protection",
    "Malicious file scanning",
    "Audit trail for moderation actions"
])
code("""reports
-------------------------
id
reporter_id
target_type
target_id
reason
description
status
created_at""")

heading("20. Authentication and Security")
bullets([
    "Use short-lived access tokens and refresh tokens.",
    "Never store plain-text passwords.",
    "Use strong password hashing.",
    "Use role-based access control for administration.",
    "Use HTTPS everywhere.",
    "Check authorization on every protected resource.",
    "Rate-limit login, proposal creation, messaging and public APIs.",
    "Use signed URLs for private files.",
    "Store secrets in environment variables or a managed secret store.",
    "Use database transactions for critical state transitions.",
    "Use idempotency keys for operations that may be retried.",
    "Keep audit logs for important administrative and financial operations."
])
doc.add_paragraph(
    "Do not base authentication on a custom token derived only from IP address, timestamp and user ID. "
    "Use established token/session mechanisms instead."
)

heading("21. API Architecture")
code("""/api/v1/auth
/api/v1/users
/api/v1/skills
/api/v1/problems
/api/v1/problems/{id}
/api/v1/problems/{id}/proposals
/api/v1/proposals
/api/v1/proposals/{id}/accept
/api/v1/proposals/{id}/reject
/api/v1/projects
/api/v1/projects/{id}
/api/v1/projects/{id}/messages
/api/v1/notifications
/api/v1/search
/api/v1/ratings
/api/v1/reports""")
doc.add_paragraph(
    "Use API versioning from the beginning. Keep route handlers thin and place business rules in service/domain layers."
)

heading("22. FastAPI Backend Structure")
code("""backend/
├── app/
│   ├── main.py
│   ├── core/
│   │   ├── config.py
│   │   ├── security.py
│   │   └── database.py
│   ├── modules/
│   │   ├── auth/
│   │   ├── users/
│   │   ├── skills/
│   │   ├── problems/
│   │   ├── proposals/
│   │   ├── projects/
│   │   ├── discussions/
│   │   ├── chat/
│   │   ├── notifications/
│   │   ├── payments/
│   │   ├── ratings/
│   │   ├── search/
│   │   └── moderation/
│   ├── workers/
│   └── websocket/
├── migrations/
├── tests/
├── Dockerfile
└── docker-compose.yml""")

heading("23. Database Relationship Model")
code("""User
 ├── UserSkill ── Skill
 │
 ├── Problem
 │     ├── ProblemSkill ── Skill
 │     ├── Proposal
 │     │     └── Proposal Discussion
 │     ├── Attachment
 │     └── Project
 │           ├── Conversation
 │           │     └── Message
 │           ├── Payment
 │           └── Rating
 │
 ├── Rating
 └── Notification""")
doc.add_paragraph(
    "PostgreSQL is the source of truth for transactional entities. Use foreign keys, unique constraints, "
    "indexes, timestamps and database migrations such as Alembic."
)

heading("24. Scalability Strategy")
heading("Phase 1 — MVP", level=2)
code("""Flutter / Web
      │
    FastAPI
      │
 ┌────┼─────┐
 ▼    ▼     ▼
PG  Redis   S3""")
bullets([
    "One modular backend application.",
    "One PostgreSQL database.",
    "Redis for cache and queues.",
    "S3 for files.",
    "WebSocket support for chat."
])

heading("Phase 2 — Growth", level=2)
code("""                Load Balancer
                 /    |    \\
                /     |     \\
             API-1   API-2   API-3
                \\     |     /
                  PostgreSQL
                       │
                     Redis""")
bullets([
    "Run multiple stateless API instances.",
    "Use managed PostgreSQL.",
    "Scale background workers separately.",
    "Add CDN for static/public assets.",
    "Add OpenSearch for large-scale search."
])

heading("Phase 3 — Large Scale", level=2)
code("""                    API Gateway
                        │
        ┌───────────────┼────────────────┐
        ▼               ▼                ▼
   User Service    Problem Service   Proposal Service
        │               │                │
        └───────────────┼────────────────┘
                        ▼
                   Event Broker
                        │
          ┌─────────────┼─────────────┐
          ▼             ▼             ▼
    Notification      Chat          Search
       Service       Service        Service""")
doc.add_paragraph(
    "Extract services only when there is a real reason: independent scaling, deployment isolation, team ownership, "
    "fault isolation or a measurable performance bottleneck."
)

heading("25. Caching Strategy")
bullets([
    "Cache popular problem lists.",
    "Cache skill catalogs.",
    "Cache frequently requested public profile data where appropriate.",
    "Use TTLs and explicit invalidation.",
    "Use Redis for OTPs, temporary state and rate limiting.",
    "Avoid long-lived caching of security-sensitive authorization data."
])

heading("26. Observability and Operations")
bullets([
    "Structured centralized logs",
    "Error tracking",
    "API latency and error metrics",
    "Database performance monitoring",
    "WebSocket connection metrics",
    "Worker queue depth",
    "Payment webhook monitoring",
    "S3/storage usage",
    "Health and readiness endpoints",
    "Automated backups",
    "Restore testing",
    "Infrastructure alerts"
])

heading("27. Important State Transitions")
code("""PROBLEM
DRAFT → OPEN → IN_DISCUSSION → PROPOSAL_SELECTED
                                  ↓
                              IN_PROGRESS
                                  ↓
                              COMPLETED

PROPOSAL
SUBMITTED → UNDER_REVIEW → ACCEPTED
                         ├→ REJECTED
                         ├→ WITHDRAWN
                         └→ EXPIRED

PROJECT
CREATED → IN_PROGRESS → SUBMITTED → COMPLETED
                              └────→ DISPUTED (future)""")
doc.add_paragraph(
    "Critical transitions should be transactional. Proposal acceptance should atomically select the proposal, "
    "update the problem state, create the project and enable the project conversation."
)

heading("28. MVP Scope")
bullets([
    "Registration and login",
    "User profile",
    "Multiple skills per user",
    "Create/edit/publish problem",
    "Problem skill requirements",
    "Browse and basic search",
    "Proposal submission",
    "Proposal review",
    "Accept/reject proposal",
    "Automatic project creation after acceptance",
    "Private chat",
    "Basic file attachments",
    "Push/in-app notifications",
    "Basic ratings/reviews",
    "Basic reporting and blocking",
    "Essential admin moderation"
])
doc.add_paragraph(
    "AI recommendations, complex escrow, advanced analytics and microservice decomposition should normally be deferred until they are justified by real product usage."
)

heading("29. Development Roadmap")
nums([
    "Finalize product requirements and business rules.",
    "Design the complete PostgreSQL ER model.",
    "Define all state transitions and permissions.",
    "Implement authentication and user profiles.",
    "Implement skills and user skill profiles.",
    "Implement problem creation and publishing.",
    "Implement proposal submission and review.",
    "Implement proposal discussion.",
    "Implement proposal acceptance and project creation.",
    "Implement private WebSocket chat.",
    "Implement S3 attachment uploads.",
    "Implement notifications and background workers.",
    "Implement ratings and reputation.",
    "Implement moderation/reporting.",
    "Implement payments if monetization is required.",
    "Add advanced search.",
    "Add deterministic expert matching.",
    "Add analytics and recommendation improvements.",
    "Scale infrastructure according to real traffic."
])

heading("30. Example End-to-End User Journey")
nums([
    "Alice creates a problem: 'I need help fixing a Flutter Firebase crash.'",
    "She selects Flutter, Dart and Firebase as required skills.",
    "The problem becomes OPEN and discoverable.",
    "Bob discovers the problem because his skills match.",
    "Bob submits a proposal with his approach, price and estimated time.",
    "Alice reviews the proposal and asks a clarification question.",
    "Bob answers through proposal discussion.",
    "Alice accepts Bob's proposal.",
    "The system creates a project and private conversation.",
    "Alice and Bob collaborate through realtime chat and attachments.",
    "Bob submits the completed solution.",
    "Alice accepts the work.",
    "Payment is released if the platform uses a paid workflow.",
    "Both users rate the collaboration.",
    "Bob's reputation and completed-project statistics are updated."
])

heading("31. Future Features")
bullets([
    "AI-assisted problem categorization",
    "AI-generated skill recommendations",
    "Expert recommendation engine",
    "Semantic search",
    "Verified certifications",
    "Availability calendars",
    "Milestones and deliverables",
    "Escrow/dispute workflows",
    "Team-based problem solving",
    "Group conversations",
    "Video/voice meetings",
    "Code collaboration",
    "Knowledge base from completed solutions",
    "Subscription plans",
    "Enterprise accounts",
    "API access for external customers",
    "Gamification and achievement badges"
])

heading("32. Final Architecture Recommendation")
doc.add_paragraph(
    "The recommended initial production architecture is a modular FastAPI monolith with PostgreSQL as the transactional "
    "database, Redis for cache/queues/realtime coordination, AWS S3 for file storage, WebSockets for chat, Celery for "
    "background jobs and Firebase Cloud Messaging for mobile notifications. Flutter can provide the mobile application, "
    "while Flutter Web or Angular can provide the web client."
)
doc.add_paragraph(
    "The most important architectural goal is not to start with the maximum number of technologies. It is to establish "
    "clean domain boundaries, reliable state transitions, strong authorization, stateless APIs, asynchronous processing "
    "and scalable storage. With those foundations, the platform can grow from an MVP to multiple API instances and later "
    "to independently scalable services without rewriting the core business model."
)

heading("33. Architecture Checklist")
bullets([
    "✓ Modular backend",
    "✓ Stateless API design",
    "✓ PostgreSQL transactional source of truth",
    "✓ Redis cache and shared realtime infrastructure",
    "✓ S3 object storage",
    "✓ WebSocket private chat",
    "✓ Background workers",
    "✓ API versioning",
    "✓ Multiple skills per user",
    "✓ Multiple skills per problem",
    "✓ Proposal lifecycle",
    "✓ Project lifecycle",
    "✓ Ratings and reputation",
    "✓ Search-ready architecture",
    "✓ Matching-ready architecture",
    "✓ Payment-ready architecture",
    "✓ Moderation and reporting",
    "✓ Monitoring and backups",
    "✓ Horizontal scaling path"
])

# Footer
for s in doc.sections:
    f = s.footer.paragraphs[0]
    f.alignment = WD_ALIGN_PARAGRAPH.CENTER
    f.add_run("Global Problem-Solving Platform — Architecture Document")

path = "global_problem_solving_platform_architecture.docx"
doc.save(path)
print(f"Created: {path}")
