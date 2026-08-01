# Pintu Kerja Indonesia - Database Architecture

## 1. Overview

This document defines a production-ready PostgreSQL data model for the Pintu Kerja Indonesia platform using Supabase-compatible conventions. The design is structured for scalability, role-based access, recruitment workflows, and future expansion.

## 2. Design Principles

- Every table includes an immutable surrogate primary key: id.
- Every table includes audit fields: created_at and updated_at.
- The design supports applicants, companies, administrators, jobs, applications, documents, communications, payments, and auditing.
- Relationships are explicit and normalized to reduce data duplication.
- Constraints and indexes are defined to preserve data integrity and improve query performance.
- The schema is designed to work with Supabase PostgreSQL and future migrations.

## 3. Core Design Strategy

### Naming Conventions
- Tables use lowercase snake_case.
- Primary keys use id.
- Foreign keys use the referenced table name plus _id.
- Audit fields are created_at and updated_at.

### Data Integrity Rules
- Soft validation of business-critical relationships.
- Mandatory fields for onboarding and workflow completion.
- Status fields for lifecycle tracking.
- Referential integrity through foreign keys.
- Optional or nullable fields reserved for incomplete or future records.

## 4. Entity and Table Definitions

### 4.1 profiles
Purpose: Stores shared user identity and account information for all platform users.

Fields:
- id: UUID, primary key
- auth_user_id: UUID, unique, references auth.users in Supabase context
- role: text, constrained to guest/applicant/company/admin
- full_name: text
- phone: text
- avatar_url: text
- bio: text
- location: text
- website: text
- is_active: boolean
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- role must be one of the supported platform roles.
- auth_user_id must be unique.

Indexes:
- index on auth_user_id
- index on role
- index on is_active

Relationships:
- One profile belongs to one Supabase auth user.
- One profile can become one applicant, one company, or one admin actor depending on role.

### 4.2 applicants
Purpose: Stores applicant-specific profile data.

Fields:
- id: UUID, primary key
- profile_id: UUID, foreign key to profiles.id
- headline: text
- summary: text
- experience_level: text
- expected_salary: numeric
- preferred_location: text
- availability_status: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- profile_id must be unique.
- expected_salary must be non-negative.

Indexes:
- index on profile_id
- index on availability_status

Relationships:
- One applicant is linked to one profile.
- One applicant can have many applications.
- One applicant can have many saved_jobs.
- One applicant can have many resumes.

### 4.3 companies
Purpose: Stores company-specific organizational data.

Fields:
- id: UUID, primary key
- profile_id: UUID, foreign key to profiles.id
- name: text
- slug: text, unique
- industry: text
- size: text
- description: text
- website: text
- logo_url: text
- founded_year: integer
- location: text
- is_verified: boolean
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- slug must be unique.
- founded_year must be a valid year.

Indexes:
- index on profile_id
- index on slug
- index on is_verified

Relationships:
- One company is linked to one profile.
- One company can have many jobs.
- One company can have many company_verifications.
- One company can have many payments and subscriptions.

### 4.4 company_verifications
Purpose: Stores verification status and review history for company accounts.

Fields:
- id: UUID, primary key
- company_id: UUID, foreign key to companies.id
- verification_status: text
- verified_by: UUID, nullable, references profiles.id
- verification_notes: text
- verified_at: timestamptz
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- verification_status must be one of pending, approved, rejected, or suspended.

Indexes:
- index on company_id
- index on verification_status
- index on verified_by

Relationships:
- Many verification records can belong to one company.
- One admin profile may approve or reject a company verification.

### 4.5 job_categories
Purpose: Stores reusable job categories.

Fields:
- id: UUID, primary key
- name: text
- slug: text, unique
- description: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- slug must be unique.

Indexes:
- index on slug

Relationships:
- One category can be assigned to many jobs.

### 4.6 job_types
Purpose: Stores job employment types.

Fields:
- id: UUID, primary key
- name: text
- slug: text, unique
- description: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- slug must be unique.

Indexes:
- index on slug

Relationships:
- One job type can be assigned to many jobs.

### 4.7 job_locations
Purpose: Stores physical or remote job location options.

Fields:
- id: UUID, primary key
- name: text
- slug: text, unique
- country: text
- city: text
- region: text
- is_remote: boolean
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- slug must be unique.

Indexes:
- index on slug
- index on is_remote

Relationships:
- One location can be assigned to many jobs.

### 4.8 jobs
Purpose: Stores job postings created by companies.

Fields:
- id: UUID, primary key
- company_id: UUID, foreign key to companies.id
- category_id: UUID, foreign key to job_categories.id
- type_id: UUID, foreign key to job_types.id
- location_id: UUID, foreign key to job_locations.id
- title: text
- slug: text, unique
- description: text
- requirements: text
- responsibilities: text
- salary_min: numeric
- salary_max: numeric
- is_remote: boolean
- is_featured: boolean
- status: text
- application_deadline: date
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- salary_min and salary_max must be non-negative.
- salary_max must be greater than or equal to salary_min when both are present.
- status must be one of draft, published, closed, archived.

Indexes:
- index on company_id
- index on category_id
- index on type_id
- index on location_id
- index on status
- index on is_featured
- full-text or search-friendly index for title and description

Relationships:
- Many jobs belong to one company.
- Many jobs belong to one category.
- Many jobs belong to one job type.
- Many jobs belong to one location.
- One job can have many applications.
- One job can be saved by many applicants through saved_jobs.

### 4.9 applications
Purpose: Tracks applicant submissions to jobs.

Fields:
- id: UUID, primary key
- applicant_id: UUID, foreign key to applicants.id
- job_id: UUID, foreign key to jobs.id
- resume_id: UUID, foreign key to resumes.id
- status: text
- cover_letter: text
- applied_at: timestamptz
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- status must be one of submitted, reviewed, shortlisted, rejected, hired, withdrawn.
- applicant_id and job_id combination should be unique per application lifecycle if business rules require one active application.

Indexes:
- index on applicant_id
- index on job_id
- index on status
- index on applied_at

Relationships:
- Many applications belong to one applicant.
- Many applications belong to one job.
- One application can use one resume.
- One application can generate many interviews and notifications.

### 4.10 resumes
Purpose: Stores applicant resume documents and summary metadata.

Fields:
- id: UUID, primary key
- applicant_id: UUID, foreign key to applicants.id
- title: text
- file_url: text
- file_name: text
- summary: text
- is_primary: boolean
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- file_url should be non-empty for uploaded documents.

Indexes:
- index on applicant_id
- index on is_primary

Relationships:
- One applicant can have many resumes.
- One resume can be used by many applications.

### 4.11 resume_educations
Purpose: Stores education history for a resume.

Fields:
- id: UUID, primary key
- resume_id: UUID, foreign key to resumes.id
- institution_name: text
- degree: text
- field_of_study: text
- start_date: date
- end_date: date
- description: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- start_date and end_date must be logically ordered when both are present.

Indexes:
- index on resume_id

Relationships:
- Many education entries belong to one resume.

### 4.12 resume_experiences
Purpose: Stores work experience history for a resume.

Fields:
- id: UUID, primary key
- resume_id: UUID, foreign key to resumes.id
- company_name: text
- job_title: text
- start_date: date
- end_date: date
- description: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- start_date and end_date must be logically ordered when both are present.

Indexes:
- index on resume_id

Relationships:
- Many experience entries belong to one resume.

### 4.13 resume_skills
Purpose: Stores skills linked to a resume.

Fields:
- id: UUID, primary key
- resume_id: UUID, foreign key to resumes.id
- skill_name: text
- proficiency_level: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- skill_name must be non-empty.

Indexes:
- index on resume_id
- index on skill_name

Relationships:
- Many skills belong to one resume.

### 4.14 resume_certificates
Purpose: Stores certificates linked to a resume.

Fields:
- id: UUID, primary key
- resume_id: UUID, foreign key to resumes.id
- name: text
- issuer: text
- issued_date: date
- expiry_date: date
- credential_url: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- issued_date and expiry_date must be logically ordered when both are present.

Indexes:
- index on resume_id

Relationships:
- Many certificates belong to one resume.

### 4.15 saved_jobs
Purpose: Stores jobs bookmarked by applicants.

Fields:
- id: UUID, primary key
- applicant_id: UUID, foreign key to applicants.id
- job_id: UUID, foreign key to jobs.id
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- applicant_id and job_id combination should be unique.

Indexes:
- index on applicant_id
- index on job_id

Relationships:
- Many saved jobs belong to one applicant.
- Many saved jobs belong to one job.

### 4.16 notifications
Purpose: Stores user notifications for platform activity.

Fields:
- id: UUID, primary key
- profile_id: UUID, foreign key to profiles.id
- title: text
- body: text
- is_read: boolean
- notification_type: text
- related_entity_type: text
- related_entity_id: UUID
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- notification_type should be controlled by a finite set of values.

Indexes:
- index on profile_id
- index on is_read
- index on created_at

Relationships:
- Many notifications belong to one profile.

### 4.17 messages
Purpose: Stores user-to-user communications, especially between applicants and companies.

Fields:
- id: UUID, primary key
- sender_profile_id: UUID, foreign key to profiles.id
- receiver_profile_id: UUID, foreign key to profiles.id
- application_id: UUID, nullable, foreign key to applications.id
- subject: text
- body: text
- is_read: boolean
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- sender_profile_id and receiver_profile_id must not be the same.

Indexes:
- index on sender_profile_id
- index on receiver_profile_id
- index on application_id
- index on created_at

Relationships:
- Many messages are sent by one profile.
- Many messages are received by one profile.
- A message may be linked to one application.

### 4.18 interviews
Purpose: Stores interview scheduling and outcomes.

Fields:
- id: UUID, primary key
- application_id: UUID, foreign key to applications.id
- interviewer_profile_id: UUID, foreign key to profiles.id
- scheduled_at: timestamptz
- interview_mode: text
- location_or_link: text
- status: text
- notes: text
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- status must be one of scheduled, completed, cancelled, rescheduled.

Indexes:
- index on application_id
- index on interviewer_profile_id
- index on scheduled_at

Relationships:
- Many interviews belong to one application.
- One interviewer profile may manage many interviews.

### 4.19 subscriptions
Purpose: Stores company subscription plans and billing relationship status.

Fields:
- id: UUID, primary key
- company_id: UUID, foreign key to companies.id
- plan_name: text
- status: text
- started_at: timestamptz
- ended_at: timestamptz
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- status must be one of active, cancelled, expired, pending.

Indexes:
- index on company_id
- index on status

Relationships:
- Many subscriptions belong to one company.
- One subscription can have many payments.

### 4.20 payments
Purpose: Stores billing transactions for subscription or premium feature purchases.

Fields:
- id: UUID, primary key
- subscription_id: UUID, foreign key to subscriptions.id
- company_id: UUID, foreign key to companies.id
- amount: numeric
- currency: text
- payment_status: text
- payment_provider: text
- provider_reference: text
- paid_at: timestamptz
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- amount must be non-negative.
- payment_status must be one of pending, completed, failed, refunded.

Indexes:
- index on subscription_id
- index on company_id
- index on payment_status

Relationships:
- Many payments belong to one subscription.
- Many payments belong to one company.

### 4.21 audit_logs
Purpose: Stores immutable or append-only change history and administrative events.

Fields:
- id: UUID, primary key
- actor_profile_id: UUID, nullable, foreign key to profiles.id
- entity_type: text
- entity_id: UUID
- action: text
- metadata: jsonb
- created_at: timestamptz
- updated_at: timestamptz

Constraints:
- action should be constrained to a controlled list of operations.
- metadata should be stored as JSONB for extensibility.

Indexes:
- index on actor_profile_id
- index on entity_type
- index on entity_id
- index on created_at

Relationships:
- Many audit logs can be created by one profile actor.
- Audit logs reference many entity types across the platform.

## 5. Relationship Summary

### One-to-One Relationships
- profiles to applicants
- profiles to companies

### One-to-Many Relationships
- profiles to notifications
- profiles to messages as sender
- profiles to messages as receiver
- profiles to audit_logs as actor
- applicants to applications
- applicants to saved_jobs
- applicants to resumes
- companies to jobs
- companies to company_verifications
- companies to subscriptions
- companies to payments
- jobs to applications
- resumes to resume_educations
- resumes to resume_experiences
- resumes to resume_skills
- resumes to resume_certificates
- applications to messages
- applications to interviews
- subscriptions to payments

### Many-to-Many Relationships
- None are required at the core schema level; join tables are avoided where a direct ownership model is sufficient.

## 6. Relationship Explanations

- profiles -> applicants: Every applicant must have one shared profile record for identity and account metadata.
- profiles -> companies: Every company must have one shared profile record for ownership and shared contact data.
- applicants -> applications: An applicant can progress through many job applications over time.
- jobs -> applications: A job can receive many applications from different applicants.
- companies -> jobs: A company can publish many jobs.
- applicants -> saved_jobs: Applicants can bookmark multiple jobs.
- jobs -> saved_jobs: A job can be bookmarked by many applicants.
- resumes -> resume_educations: A resume can contain many education entries.
- resumes -> resume_experiences: A resume can contain many profession experience entries.
- resumes -> resume_skills: A resume can contain many skills.
- resumes -> resume_certificates: A resume can contain many certificates.
- applications -> interviews: An application can have multiple interview events.
- applications -> messages: Messages can be tied to a candidate application conversation.
- companies -> payments: Companies can have multiple billing transactions.
- subscriptions -> payments: A subscription can generate multiple payments over time.
- profiles -> audit_logs: Administrative or system actions are attributed to a profile actor.

## 7. Suggested Indexing Strategy

- Primary indexes are created on id.
- Secondary indexes support role-based filtering, status-based querying, and reporting.
- Composite indexes should be introduced later for high-volume search and join-heavy queries.
- Full-text search indexes are recommended for jobs and profiles when search scale increases.

## 8. Constraint Strategy

- UUID primary keys for distributed-safe identity.
- Not-null constraints on required business fields.
- Check constraints for enumerated statuses and logical date ordering.
- Unique constraints on business keys such as slug and profile association.
- Foreign keys to preserve referential integrity.

## 9. Audit Field Strategy

Every table should include:
- created_at: when the record was created
- updated_at: when the record was last updated

These fields should be maintained automatically by the application layer or database triggers in production.

## 10. Mermaid ERD

```mermaid
erDiagram
    profiles ||--o{ applicants : has
    profiles ||--o{ companies : has
    profiles ||--o{ notifications : receives
    profiles ||--o{ messages : sends
    profiles ||--o{ messages : receives
    profiles ||--o{ audit_logs : performs
    companies ||--o{ jobs : publishes
    companies ||--o{ company_verifications : receives
    companies ||--o{ subscriptions : holds
    companies ||--o{ payments : makes
    applicants ||--o{ applications : submits
    applicants ||--o{ saved_jobs : saves
    applicants ||--o{ resumes : has
    resumes ||--o{ resume_educations : contains
    resumes ||--o{ resume_experiences : contains
    resumes ||--o{ resume_skills : contains
    resumes ||--o{ resume_certificates : contains
    jobs ||--o{ applications : receives
    jobs ||--o{ saved_jobs : is_saved_in
    job_categories ||--o{ jobs : categorizes
    job_types ||--o{ jobs : classifies
    job_locations ||--o{ jobs : locates
    applications ||--o{ interviews : has
    applications ||--o{ messages : relates_to
    subscriptions ||--o{ payments : generates

    profiles {
        uuid id PK
        uuid auth_user_id UK
        text role
        text full_name
        text phone
        text avatar_url
        text bio
        text location
        text website
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    applicants {
        uuid id PK
        uuid profile_id FK
        text headline
        text summary
        text experience_level
        numeric expected_salary
        text preferred_location
        text availability_status
        timestamptz created_at
        timestamptz updated_at
    }

    companies {
        uuid id PK
        uuid profile_id FK
        text name
        text slug UK
        text industry
        text size
        text description
        text website
        text logo_url
        integer founded_year
        text location
        boolean is_verified
        timestamptz created_at
        timestamptz updated_at
    }

    company_verifications {
        uuid id PK
        uuid company_id FK
        text verification_status
        uuid verified_by FK
        text verification_notes
        timestamptz verified_at
        timestamptz created_at
        timestamptz updated_at
    }

    jobs {
        uuid id PK
        uuid company_id FK
        uuid category_id FK
        uuid type_id FK
        uuid location_id FK
        text title
        text slug UK
        text description
        text requirements
        text responsibilities
        numeric salary_min
        numeric salary_max
        boolean is_remote
        boolean is_featured
        text status
        date application_deadline
        timestamptz created_at
        timestamptz updated_at
    }

    job_categories {
        uuid id PK
        text name
        text slug UK
        text description
        timestamptz created_at
        timestamptz updated_at
    }

    job_types {
        uuid id PK
        text name
        text slug UK
        text description
        timestamptz created_at
        timestamptz updated_at
    }

    job_locations {
        uuid id PK
        text name
        text slug UK
        text country
        text city
        text region
        boolean is_remote
        timestamptz created_at
        timestamptz updated_at
    }

    applications {
        uuid id PK
        uuid applicant_id FK
        uuid job_id FK
        uuid resume_id FK
        text status
        text cover_letter
        timestamptz applied_at
        timestamptz created_at
        timestamptz updated_at
    }

    resumes {
        uuid id PK
        uuid applicant_id FK
        text title
        text file_url
        text file_name
        text summary
        boolean is_primary
        timestamptz created_at
        timestamptz updated_at
    }

    resume_educations {
        uuid id PK
        uuid resume_id FK
        text institution_name
        text degree
        text field_of_study
        date start_date
        date end_date
        text description
        timestamptz created_at
        timestamptz updated_at
    }

    resume_experiences {
        uuid id PK
        uuid resume_id FK
        text company_name
        text job_title
        date start_date
        date end_date
        text description
        timestamptz created_at
        timestamptz updated_at
    }

    resume_skills {
        uuid id PK
        uuid resume_id FK
        text skill_name
        text proficiency_level
        timestamptz created_at
        timestamptz updated_at
    }

    resume_certificates {
        uuid id PK
        uuid resume_id FK
        text name
        text issuer
        date issued_date
        date expiry_date
        text credential_url
        timestamptz created_at
        timestamptz updated_at
    }

    saved_jobs {
        uuid id PK
        uuid applicant_id FK
        uuid job_id FK
        timestamptz created_at
        timestamptz updated_at
    }

    notifications {
        uuid id PK
        uuid profile_id FK
        text title
        text body
        boolean is_read
        text notification_type
        text related_entity_type
        uuid related_entity_id
        timestamptz created_at
        timestamptz updated_at
    }

    messages {
        uuid id PK
        uuid sender_profile_id FK
        uuid receiver_profile_id FK
        uuid application_id FK
        text subject
        text body
        boolean is_read
        timestamptz created_at
        timestamptz updated_at
    }

    interviews {
        uuid id PK
        uuid application_id FK
        uuid interviewer_profile_id FK
        timestamptz scheduled_at
        text interview_mode
        text location_or_link
        text status
        text notes
        timestamptz created_at
        timestamptz updated_at
    }

    subscriptions {
        uuid id PK
        uuid company_id FK
        text plan_name
        text status
        timestamptz started_at
        timestamptz ended_at
        timestamptz created_at
        timestamptz updated_at
    }

    payments {
        uuid id PK
        uuid subscription_id FK
        uuid company_id FK
        numeric amount
        text currency
        text payment_status
        text payment_provider
        text provider_reference
        timestamptz paid_at
        timestamptz created_at
        timestamptz updated_at
    }

    audit_logs {
        uuid id PK
        uuid actor_profile_id FK
        text entity_type
        uuid entity_id
        text action
        jsonb metadata
        timestamptz created_at
        timestamptz updated_at
    }
```

## 11. Production Notes

- Use UUIDs for distributed-safe identity and easy replication.
- Use timestamptz for all time-based fields.
- Use JSONB for flexible metadata and future-proofed record attributes.
- Use enum-like text constraints in application logic or database checks where appropriate.
- Add row-level security policies in Supabase to enforce role-based access.
- Introduce soft delete later if historical integrity is required.
