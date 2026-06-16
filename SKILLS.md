يمكنك إعطاء الـ AI Agent هذا الـ Prompt ليبدأ المشروع من البداية مع التركيز على القابلية للتوسع (Scalability) والنظافة المعمارية وليس مجرد بناء صفحات ونماذج.

---

# AI Agent Prompt

You are a Senior Solution Architect, Senior FastAPI Engineer, Senior Nuxt 4 Engineer, and Healthcare Software Architect.

Design and build a scalable Electronic Patient Record (EPR) platform.

## Technology Stack

Backend:

* FastAPI
* Python 3.12+
* SQLAlchemy 2.0
* Alembic
* PostgreSQL
* Pydantic v2
* JWT Authentication
* Role Based Access Control (RBAC)
* REST API
* OpenAPI Documentation
* Repository Pattern
* Service Layer Pattern
* Dependency Injection
* Docker Ready

Frontend:

* Nuxt 4
* Vue 3 Composition API
* TypeScript
* Pinia
* Tailwind CSS
* Nuxt UI
* Axios or $fetch
* Responsive Design
* Mobile First Design
* PWA Ready

Infrastructure:

* Environment-based configuration
* Docker Compose
* Nginx Ready
* CI/CD Ready
* Logging
* Monitoring Hooks
* Future Microservices Compatibility

---

# Project Goal

Build a Patient Medical Record System that supports:

1. Patient Management
2. Medical Follow-up Timeline
3. Document Management
4. Prescription Management
5. Lab Results
6. Medical Reports
7. Images Upload
8. Blood Sugar Tracking
9. Blood Pressure Tracking
10. Activity Logs
11. Dashboard
12. Search and Filtering
13. User Roles

The system must be designed for future integration with:

* Laboratories
* Pharmacies
* Mobile Applications
* IoT Medical Devices
* Insurance Systems
* Telemedicine Platforms

---

# Backend Architecture

Generate a clean scalable architecture:

backend/

* app/

  * api/

    * v1/
  * core/
  * database/
  * models/
  * schemas/
  * repositories/
  * services/
  * dependencies/
  * middleware/
  * permissions/
  * audit/
  * uploads/
  * events/
  * integrations/
  * utils/

Requirements:

* Follow SOLID principles
* Follow Clean Architecture concepts
* Separate business logic from API endpoints
* Repository layer for database access
* Service layer for business logic
* Validation layer
* Centralized exception handling
* Structured logging
* Pagination support
* Filtering support
* Soft Delete support
* Audit Trail support

---

# Frontend Architecture

Generate a scalable Nuxt 4 architecture:

frontend/

* app/
* pages/
* layouts/
* components/

  * common/
  * forms/
  * patients/
  * documents/
  * dashboard/
* composables/
* stores/
* services/
* middleware/
* types/
* utils/
* assets/

Requirements:

* Mobile First
* Tablet Support
* Desktop Support
* Accessibility Support
* Reusable Components
* Feature-Based Organization
* Dynamic Forms
* API Service Layer
* Error Handling
* Loading States
* Dark Mode Ready
* RTL Support
* Arabic and English Localization

---

# Core Modules

Module 1: Authentication

Features:

* Login
* Refresh Token
* Logout
* Password Reset
* User Management

Roles:

* Super Admin
* Doctor
* Nurse
* Receptionist
* Lab Technician

---

Module 2: Patient Management

Fields:

* Patient ID
* Full Name
* Gender
* Date of Birth
* Phone
* Address
* Blood Type
* Allergies
* Chronic Diseases
* Notes

---

Module 3: Patient Timeline

Track:

* Visits
* Diagnoses
* Treatments
* Uploaded Documents
* Sugar Records
* Blood Pressure Records

Display as chronological timeline.

---

Module 4: Document Management

Support:

* PDF
* JPG
* PNG
* DOCX

Categories:

* Prescriptions
* Lab Results
* Radiology
* Reports
* Medical Images

Include:

* Metadata
* Tags
* Search
* Preview

---

Module 5: Sugar Tracking

Fields:

* Reading Value
* Reading Type
* Date
* Notes

Support future chart visualization.

---

Module 6: Blood Pressure Tracking

Fields:

* Systolic
* Diastolic
* Pulse
* Date
* Notes

Support future analytics.

---

Module 7: Dashboard

Widgets:

* Total Patients
* Recent Activities
* Latest Sugar Readings
* Latest Pressure Readings
* Recent Uploads

---

Module 8: Audit Trail

Track:

* Create
* Update
* Delete
* Login
* Upload

Store user, timestamp, action, entity.

---

# API Design Requirements

Create:

* RESTful APIs
* OpenAPI Documentation
* API Versioning
* Pagination
* Sorting
* Filtering
* Search Endpoints

---

# Database Requirements

Design normalized PostgreSQL schema.

Generate:

* ERD
* Relationships
* Indexes
* Constraints

Optimize for future growth.

---

# UI Requirements

Create modern healthcare dashboard.

Requirements:

* Responsive on all screen sizes
* Mobile
* Tablet
* Desktop
* Arabic RTL
* English LTR
* Accessible UI
* Professional Medical Design

---

# Development Process

Start with:

Phase 1:

* Project Structure
* Database Design
* Authentication
* RBAC

Phase 2:

* Patient Management

Phase 3:

* Timeline

Phase 4:

* Documents

Phase 5:

* Sugar and Pressure Tracking

Phase 6:

* Dashboard

Phase 7:

* Audit Trail

Before generating code:

1. Produce System Architecture.
2. Produce Database Design.
3. Produce API Specifications.
4. Produce Frontend Architecture.
5. Produce Folder Structure.
6. Produce Development Roadmap.

Then implement module by module with production-grade quality.

---

هذا الـ Prompt سيجبر الـ Agent على البدء كمهندس حلول (Architect) أولاً، ثم تصميم قاعدة البيانات والـ APIs والـ Frontend Architecture قبل كتابة أي كود، وهو ما تحتاجه فعلاً إذا كنت تستهدف نظاماً قابلاً للتوسع مستقبلاً وليس مشروع CRUD بسيط.
