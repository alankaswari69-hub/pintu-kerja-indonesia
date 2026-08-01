-- =========================================================
-- Pintu Kerja Indonesia
-- PostgreSQL schema for Supabase
-- Production-ready structure without RLS or seed data
-- =========================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE user_role AS ENUM ('guest', 'applicant', 'company', 'admin');
CREATE TYPE application_status AS ENUM ('submitted', 'reviewed', 'shortlisted', 'rejected', 'hired', 'withdrawn');
CREATE TYPE company_verification_status AS ENUM ('pending', 'approved', 'rejected', 'suspended');
CREATE TYPE interview_status AS ENUM ('scheduled', 'completed', 'cancelled', 'rescheduled');
CREATE TYPE payment_status AS ENUM ('pending', 'completed', 'failed', 'refunded');
CREATE TYPE subscription_status AS ENUM ('active', 'cancelled', 'expired', 'pending');
CREATE TYPE job_status AS ENUM ('draft', 'published', 'closed', 'archived');
CREATE TYPE interview_mode AS ENUM ('online', 'offline', 'phone');

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION public.set_updated_at() IS 'Shared trigger helper to maintain updated_at timestamps.';

CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    role user_role NOT NULL DEFAULT 'guest',
    full_name TEXT,
    phone TEXT,
    avatar_url TEXT,
    bio TEXT,
    country TEXT,
    province TEXT,
    city TEXT,
    district TEXT,
    postal_code TEXT,
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6),
    website TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE profiles IS 'Stores shared identity and account details for all platform users, directly keyed to the Supabase auth user record.';

CREATE INDEX idx_profiles_role ON profiles (role);
CREATE INDEX idx_profiles_is_active ON profiles (is_active);
CREATE INDEX idx_profiles_deleted_at ON profiles (deleted_at);

CREATE TRIGGER trg_profiles_updated_at
BEFORE UPDATE ON profiles
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE applicants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    slug TEXT UNIQUE,
    headline TEXT,
    summary TEXT,
    experience_level TEXT,
    expected_salary NUMERIC(12,2) CHECK (expected_salary IS NULL OR expected_salary >= 0),
    preferred_location TEXT,
    availability_status TEXT NOT NULL DEFAULT 'available',
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE applicants IS 'Stores applicant-specific profile data and application preferences.';

CREATE INDEX idx_applicants_profile_id ON applicants (profile_id);
CREATE INDEX idx_applicants_slug ON applicants (slug);
CREATE INDEX idx_applicants_availability_status ON applicants (availability_status);
CREATE INDEX idx_applicants_deleted_at ON applicants (deleted_at);

CREATE TRIGGER trg_applicants_updated_at
BEFORE UPDATE ON applicants
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    industry TEXT,
    size TEXT,
    description TEXT,
    website TEXT,
    logo_url TEXT,
    founded_year INTEGER CHECK (founded_year IS NULL OR founded_year BETWEEN 1800 AND 2100),
    country TEXT,
    province TEXT,
    city TEXT,
    district TEXT,
    postal_code TEXT,
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6),
    is_verified BOOLEAN NOT NULL DEFAULT false,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE companies IS 'Stores company identity, branding, and location information.';

CREATE INDEX idx_companies_profile_id ON companies (profile_id);
CREATE INDEX idx_companies_slug ON companies (slug);
CREATE INDEX idx_companies_is_verified ON companies (is_verified);
CREATE INDEX idx_companies_deleted_at ON companies (deleted_at);

CREATE TRIGGER trg_companies_updated_at
BEFORE UPDATE ON companies
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE company_verifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE ON UPDATE CASCADE,
    verification_status company_verification_status NOT NULL DEFAULT 'pending',
    verified_by UUID REFERENCES profiles(id) ON DELETE SET NULL ON UPDATE CASCADE,
    verification_notes TEXT,
    verified_at TIMESTAMPTZ,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE company_verifications IS 'Tracks verification state and review history for company accounts.';

CREATE INDEX idx_company_verifications_company_id ON company_verifications (company_id);
CREATE INDEX idx_company_verifications_status ON company_verifications (verification_status);
CREATE INDEX idx_company_verifications_verified_by ON company_verifications (verified_by);
CREATE INDEX idx_company_verifications_deleted_at ON company_verifications (deleted_at);

CREATE TRIGGER trg_company_verifications_updated_at
BEFORE UPDATE ON company_verifications
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE job_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parent_id UUID REFERENCES job_categories(id) ON DELETE SET NULL ON UPDATE CASCADE,
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE job_categories IS 'Stores hierarchical job categories for discovery and filtering.';

CREATE INDEX idx_job_categories_parent_id ON job_categories (parent_id);
CREATE INDEX idx_job_categories_slug ON job_categories (slug);
CREATE INDEX idx_job_categories_deleted_at ON job_categories (deleted_at);

CREATE TRIGGER trg_job_categories_updated_at
BEFORE UPDATE ON job_categories
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE job_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE job_types IS 'Stores reusable employment types such as full-time or contract.';

CREATE INDEX idx_job_types_slug ON job_types (slug);
CREATE INDEX idx_job_types_deleted_at ON job_types (deleted_at);

CREATE TRIGGER trg_job_types_updated_at
BEFORE UPDATE ON job_types
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE job_locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    country TEXT,
    province TEXT,
    city TEXT,
    district TEXT,
    postal_code TEXT,
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6),
    region TEXT,
    is_remote BOOLEAN NOT NULL DEFAULT false,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE job_locations IS 'Stores reusable work locations and remote-place options for job postings.';

CREATE INDEX idx_job_locations_slug ON job_locations (slug);
CREATE INDEX idx_job_locations_is_remote ON job_locations (is_remote);
CREATE INDEX idx_job_locations_deleted_at ON job_locations (deleted_at);

CREATE TRIGGER trg_job_locations_updated_at
BEFORE UPDATE ON job_locations
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE skills IS 'Stores normalized skill catalog data for resumes and job matching.';

CREATE INDEX idx_skills_slug ON skills (slug);
CREATE INDEX idx_skills_deleted_at ON skills (deleted_at);

CREATE TRIGGER trg_skills_updated_at
BEFORE UPDATE ON skills
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE jobs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE ON UPDATE CASCADE,
    category_id UUID NOT NULL REFERENCES job_categories(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    type_id UUID NOT NULL REFERENCES job_types(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    location_id UUID NOT NULL REFERENCES job_locations(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    title TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salary_min NUMERIC(12,2) CHECK (salary_min IS NULL OR salary_min >= 0),
    salary_max NUMERIC(12,2) CHECK (salary_max IS NULL OR salary_max >= 0),
    is_remote BOOLEAN NOT NULL DEFAULT false,
    is_featured BOOLEAN NOT NULL DEFAULT false,
    status job_status NOT NULL DEFAULT 'draft',
    application_deadline DATE,
    published_at TIMESTAMPTZ,
    closed_at TIMESTAMPTZ,
    search_vector TSVECTOR,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_jobs_salary_range CHECK (
        salary_min IS NULL OR salary_max IS NULL OR salary_max >= salary_min
    )
);
COMMENT ON TABLE jobs IS 'Stores job postings created by companies and their lifecycle state.';

CREATE INDEX idx_jobs_company_id ON jobs (company_id);
CREATE INDEX idx_jobs_category_id ON jobs (category_id);
CREATE INDEX idx_jobs_type_id ON jobs (type_id);
CREATE INDEX idx_jobs_location_id ON jobs (location_id);
CREATE INDEX idx_jobs_status ON jobs (status);
CREATE INDEX idx_jobs_is_featured ON jobs (is_featured);
CREATE INDEX idx_jobs_deleted_at ON jobs (deleted_at);
CREATE INDEX idx_jobs_published_at ON jobs (published_at);
CREATE INDEX idx_jobs_closed_at ON jobs (closed_at);
CREATE INDEX idx_jobs_search_vector ON jobs USING gin (search_vector);

CREATE TRIGGER trg_jobs_updated_at
BEFORE UPDATE ON jobs
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_jobs_search_vector
BEFORE INSERT OR UPDATE OF title, description, requirements, responsibilities ON jobs
FOR EACH ROW EXECUTE FUNCTION tsvector_update_trigger(search_vector, 'pg_catalog.english', title, description, requirements, responsibilities);

CREATE TABLE resumes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    applicant_id UUID NOT NULL REFERENCES applicants(id) ON DELETE CASCADE ON UPDATE CASCADE,
    title TEXT NOT NULL,
    file_url TEXT,
    file_name TEXT,
    summary TEXT,
    is_primary BOOLEAN NOT NULL DEFAULT false,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE resumes IS 'Stores applicant resume documents and summary metadata.';

CREATE INDEX idx_resumes_applicant_id ON resumes (applicant_id);
CREATE INDEX idx_resumes_is_primary ON resumes (is_primary);
CREATE INDEX idx_resumes_deleted_at ON resumes (deleted_at);

CREATE TRIGGER trg_resumes_updated_at
BEFORE UPDATE ON resumes
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE applications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    applicant_id UUID NOT NULL REFERENCES applicants(id) ON DELETE CASCADE ON UPDATE CASCADE,
    job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE ON UPDATE CASCADE,
    resume_id UUID REFERENCES resumes(id) ON DELETE SET NULL ON UPDATE CASCADE,
    status application_status NOT NULL DEFAULT 'submitted',
    cover_letter TEXT,
    applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE applications IS 'Tracks candidate applications submitted to job postings.';

CREATE INDEX idx_applications_applicant_id ON applications (applicant_id);
CREATE INDEX idx_applications_job_id ON applications (job_id);
CREATE INDEX idx_applications_status ON applications (status);
CREATE INDEX idx_applications_applied_at ON applications (applied_at);
CREATE INDEX idx_applications_deleted_at ON applications (deleted_at);

CREATE TRIGGER trg_applications_updated_at
BEFORE UPDATE ON applications
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE resume_educations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resume_id UUID NOT NULL REFERENCES resumes(id) ON DELETE CASCADE ON UPDATE CASCADE,
    institution_name TEXT NOT NULL,
    degree TEXT,
    field_of_study TEXT,
    start_date DATE,
    end_date DATE,
    description TEXT,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_resume_educations_dates CHECK (
        start_date IS NULL OR end_date IS NULL OR end_date >= start_date
    )
);
COMMENT ON TABLE resume_educations IS 'Stores educational history for applicant resumes.';

CREATE INDEX idx_resume_educations_resume_id ON resume_educations (resume_id);
CREATE INDEX idx_resume_educations_deleted_at ON resume_educations (deleted_at);

CREATE TRIGGER trg_resume_educations_updated_at
BEFORE UPDATE ON resume_educations
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE resume_experiences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resume_id UUID NOT NULL REFERENCES resumes(id) ON DELETE CASCADE ON UPDATE CASCADE,
    company_name TEXT NOT NULL,
    job_title TEXT NOT NULL,
    start_date DATE,
    end_date DATE,
    description TEXT,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_resume_experiences_dates CHECK (
        start_date IS NULL OR end_date IS NULL OR end_date >= start_date
    )
);
COMMENT ON TABLE resume_experiences IS 'Stores professional experience history for applicant resumes.';

CREATE INDEX idx_resume_experiences_resume_id ON resume_experiences (resume_id);
CREATE INDEX idx_resume_experiences_deleted_at ON resume_experiences (deleted_at);

CREATE TRIGGER trg_resume_experiences_updated_at
BEFORE UPDATE ON resume_experiences
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE resume_skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resume_id UUID NOT NULL REFERENCES resumes(id) ON DELETE CASCADE ON UPDATE CASCADE,
    skill_id UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE ON UPDATE CASCADE,
    proficiency_level TEXT,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (resume_id, skill_id)
);
COMMENT ON TABLE resume_skills IS 'Junction table linking resumes to normalized skills.';

CREATE INDEX idx_resume_skills_resume_id ON resume_skills (resume_id);
CREATE INDEX idx_resume_skills_skill_id ON resume_skills (skill_id);
CREATE INDEX idx_resume_skills_deleted_at ON resume_skills (deleted_at);

CREATE TRIGGER trg_resume_skills_updated_at
BEFORE UPDATE ON resume_skills
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE resume_certificates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resume_id UUID NOT NULL REFERENCES resumes(id) ON DELETE CASCADE ON UPDATE CASCADE,
    name TEXT NOT NULL,
    issuer TEXT,
    issued_date DATE,
    expiry_date DATE,
    credential_url TEXT,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_resume_certificates_dates CHECK (
        issued_date IS NULL OR expiry_date IS NULL OR expiry_date >= issued_date
    )
);
COMMENT ON TABLE resume_certificates IS 'Stores professional certificates linked to applicant resumes.';

CREATE INDEX idx_resume_certificates_resume_id ON resume_certificates (resume_id);
CREATE INDEX idx_resume_certificates_deleted_at ON resume_certificates (deleted_at);

CREATE TRIGGER trg_resume_certificates_updated_at
BEFORE UPDATE ON resume_certificates
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE saved_jobs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    applicant_id UUID NOT NULL REFERENCES applicants(id) ON DELETE CASCADE ON UPDATE CASCADE,
    job_id UUID NOT NULL REFERENCES jobs(id) ON DELETE CASCADE ON UPDATE CASCADE,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (applicant_id, job_id)
);
COMMENT ON TABLE saved_jobs IS 'Stores jobs bookmarked by applicants.';

CREATE INDEX idx_saved_jobs_applicant_id ON saved_jobs (applicant_id);
CREATE INDEX idx_saved_jobs_job_id ON saved_jobs (job_id);
CREATE INDEX idx_saved_jobs_deleted_at ON saved_jobs (deleted_at);

CREATE TRIGGER trg_saved_jobs_updated_at
BEFORE UPDATE ON saved_jobs
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    title TEXT NOT NULL,
    body TEXT,
    is_read BOOLEAN NOT NULL DEFAULT false,
    read_at TIMESTAMPTZ,
    notification_type TEXT NOT NULL,
    related_entity_type TEXT,
    related_entity_id UUID,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE notifications IS 'Stores system and workflow notifications for users.';

CREATE INDEX idx_notifications_profile_id ON notifications (profile_id);
CREATE INDEX idx_notifications_is_read ON notifications (is_read);
CREATE INDEX idx_notifications_read_at ON notifications (read_at);
CREATE INDEX idx_notifications_created_at ON notifications (created_at);
CREATE INDEX idx_notifications_deleted_at ON notifications (deleted_at);

CREATE TRIGGER trg_notifications_updated_at
BEFORE UPDATE ON notifications
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    receiver_profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    application_id UUID REFERENCES applications(id) ON DELETE SET NULL ON UPDATE CASCADE,
    subject TEXT,
    body TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT false,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_messages_participants CHECK (sender_profile_id <> receiver_profile_id)
);
COMMENT ON TABLE messages IS 'Stores direct messages between applicants, companies, and administrators.';

CREATE INDEX idx_messages_sender_profile_id ON messages (sender_profile_id);
CREATE INDEX idx_messages_receiver_profile_id ON messages (receiver_profile_id);
CREATE INDEX idx_messages_application_id ON messages (application_id);
CREATE INDEX idx_messages_created_at ON messages (created_at);
CREATE INDEX idx_messages_deleted_at ON messages (deleted_at);

CREATE TRIGGER trg_messages_updated_at
BEFORE UPDATE ON messages
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE interviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    application_id UUID NOT NULL REFERENCES applications(id) ON DELETE CASCADE ON UPDATE CASCADE,
    interviewer_profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    scheduled_at TIMESTAMPTZ NOT NULL,
    interview_mode interview_mode NOT NULL DEFAULT 'online',
    location_or_link TEXT,
    status interview_status NOT NULL DEFAULT 'scheduled',
    notes TEXT,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE interviews IS 'Tracks interview scheduling, mode, and outcomes for applications.';

CREATE INDEX idx_interviews_application_id ON interviews (application_id);
CREATE INDEX idx_interviews_interviewer_profile_id ON interviews (interviewer_profile_id);
CREATE INDEX idx_interviews_scheduled_at ON interviews (scheduled_at);
CREATE INDEX idx_interviews_deleted_at ON interviews (deleted_at);

CREATE TRIGGER trg_interviews_updated_at
BEFORE UPDATE ON interviews
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE ON UPDATE CASCADE,
    plan_name TEXT NOT NULL,
    status subscription_status NOT NULL DEFAULT 'pending',
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ended_at TIMESTAMPTZ,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE subscriptions IS 'Stores company subscription plans and billing lifecycle state.';

CREATE INDEX idx_subscriptions_company_id ON subscriptions (company_id);
CREATE INDEX idx_subscriptions_status ON subscriptions (status);
CREATE INDEX idx_subscriptions_deleted_at ON subscriptions (deleted_at);

CREATE TRIGGER trg_subscriptions_updated_at
BEFORE UPDATE ON subscriptions
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE ON UPDATE CASCADE,
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    invoice_number TEXT UNIQUE,
    transaction_id TEXT UNIQUE,
    payment_method TEXT,
    subtotal NUMERIC(12,2) NOT NULL DEFAULT 0,
    discount NUMERIC(12,2) NOT NULL DEFAULT 0,
    tax NUMERIC(12,2) NOT NULL DEFAULT 0,
    total_amount NUMERIC(12,2) NOT NULL DEFAULT 0,
    amount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (amount >= 0),
    currency TEXT NOT NULL DEFAULT 'IDR',
    payment_status payment_status NOT NULL DEFAULT 'pending',
    payment_provider TEXT,
    provider_reference TEXT,
    paid_at TIMESTAMPTZ,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_payments_total_amount CHECK (total_amount >= 0),
    CONSTRAINT chk_payments_amount CHECK (amount >= 0)
);
COMMENT ON TABLE payments IS 'Stores billing transactions and payment processing metadata for subscriptions.';

CREATE INDEX idx_payments_subscription_id ON payments (subscription_id);
CREATE INDEX idx_payments_company_id ON payments (company_id);
CREATE INDEX idx_payments_payment_status ON payments (payment_status);
CREATE INDEX idx_payments_deleted_at ON payments (deleted_at);

CREATE TRIGGER trg_payments_updated_at
BEFORE UPDATE ON payments
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_profile_id UUID REFERENCES profiles(id) ON DELETE SET NULL ON UPDATE CASCADE,
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    action TEXT NOT NULL,
    metadata JSONB,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE audit_logs IS 'Stores immutable or append-only activity history for platform governance and troubleshooting.';

CREATE INDEX idx_audit_logs_actor_profile_id ON audit_logs (actor_profile_id);
CREATE INDEX idx_audit_logs_entity_type ON audit_logs (entity_type);
CREATE INDEX idx_audit_logs_entity_id ON audit_logs (entity_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs (created_at);
CREATE INDEX idx_audit_logs_deleted_at ON audit_logs (deleted_at);

CREATE TRIGGER trg_audit_logs_updated_at
BEFORE UPDATE ON audit_logs
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
