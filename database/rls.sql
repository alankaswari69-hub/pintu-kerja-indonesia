-- =========================================================
-- Pintu Kerja Indonesia
-- Row Level Security configuration for Supabase PostgreSQL
-- Production-ready policies for guests, authenticated users,
-- applicants, companies, and administrators.
-- =========================================================

-- Enable RLS on all user-facing tables.
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.applicants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.company_verifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resumes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resume_educations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resume_experiences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resume_skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resume_certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.interviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- =========================================================
-- Profiles
-- =========================================================

CREATE POLICY "profiles_insert_self"
ON public.profiles
FOR INSERT
TO authenticated
WITH CHECK (id = auth.uid());

CREATE POLICY "profiles_select_self"
ON public.profiles
FOR SELECT
TO authenticated
USING (id = auth.uid());

CREATE POLICY "profiles_update_self"
ON public.profiles
FOR UPDATE
TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

CREATE POLICY "profiles_admin_all"
ON public.profiles
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "profiles_insert_self" ON public.profiles IS 'Allow authenticated users to create their own profile row.';
COMMENT ON POLICY "profiles_select_self" ON public.profiles IS 'Allow authenticated users to read only their own profile.';
COMMENT ON POLICY "profiles_update_self" ON public.profiles IS 'Allow authenticated users to update only their own profile.';
COMMENT ON POLICY "profiles_admin_all" ON public.profiles IS 'Allow administrators to manage all profiles.';

-- =========================================================
-- Applicants
-- =========================================================

CREATE POLICY "applicants_insert_self"
ON public.applicants
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND profile_id = auth.uid()
);

CREATE POLICY "applicants_select_self"
ON public.applicants
FOR SELECT
TO authenticated
USING (
  profile_id = auth.uid()
);

CREATE POLICY "applicants_update_self"
ON public.applicants
FOR UPDATE
TO authenticated
USING (
  profile_id = auth.uid()
)
WITH CHECK (
  profile_id = auth.uid()
);

CREATE POLICY "applicants_admin_all"
ON public.applicants
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "applicants_insert_self" ON public.applicants IS 'Allow applicants to create their own applicant record.';
COMMENT ON POLICY "applicants_select_self" ON public.applicants IS 'Allow applicants to read only their own applicant record.';
COMMENT ON POLICY "applicants_update_self" ON public.applicants IS 'Allow applicants to update only their own applicant record.';
COMMENT ON POLICY "applicants_admin_all" ON public.applicants IS 'Allow administrators to manage every applicant record.';

-- =========================================================
-- Companies
-- =========================================================

CREATE POLICY "companies_insert_self"
ON public.companies
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND profile_id = auth.uid()
);

CREATE POLICY "companies_select_public"
ON public.companies
FOR SELECT
TO anon, authenticated
USING (is_verified = true AND deleted_at IS NULL);

CREATE POLICY "companies_select_self"
ON public.companies
FOR SELECT
TO authenticated
USING (profile_id = auth.uid());

CREATE POLICY "companies_update_self"
ON public.companies
FOR UPDATE
TO authenticated
USING (profile_id = auth.uid())
WITH CHECK (profile_id = auth.uid());

CREATE POLICY "companies_admin_all"
ON public.companies
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "companies_insert_self" ON public.companies IS 'Allow companies to create their own company profile.';
COMMENT ON POLICY "companies_select_public" ON public.companies IS 'Allow guests and authenticated users to read verified public company profiles.';
COMMENT ON POLICY "companies_select_self" ON public.companies IS 'Allow companies to read only their own company profile.';
COMMENT ON POLICY "companies_update_self" ON public.companies IS 'Allow companies to update only their own company profile.';
COMMENT ON POLICY "companies_admin_all" ON public.companies IS 'Allow administrators to manage every company profile.';

-- =========================================================
-- Company verifications
-- =========================================================

CREATE POLICY "company_verifications_admin_all"
ON public.company_verifications
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "company_verifications_admin_all" ON public.company_verifications IS 'Allow administrators to manage company verification records.';

-- =========================================================
-- Public reference data
-- =========================================================

CREATE POLICY "job_categories_select_public"
ON public.job_categories
FOR SELECT
TO anon, authenticated
USING (deleted_at IS NULL);

CREATE POLICY "job_types_select_public"
ON public.job_types
FOR SELECT
TO anon, authenticated
USING (deleted_at IS NULL);

CREATE POLICY "job_locations_select_public"
ON public.job_locations
FOR SELECT
TO anon, authenticated
USING (deleted_at IS NULL);

CREATE POLICY "skills_select_public"
ON public.skills
FOR SELECT
TO anon, authenticated
USING (deleted_at IS NULL);

CREATE POLICY "reference_data_admin_all"
ON public.job_categories
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

CREATE POLICY "job_types_admin_all"
ON public.job_types
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

CREATE POLICY "job_locations_admin_all"
ON public.job_locations
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

CREATE POLICY "skills_admin_all"
ON public.skills
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "job_categories_select_public" ON public.job_categories IS 'Allow guests and authenticated users to read public job categories.';
COMMENT ON POLICY "job_types_select_public" ON public.job_types IS 'Allow guests and authenticated users to read public job types.';
COMMENT ON POLICY "job_locations_select_public" ON public.job_locations IS 'Allow guests and authenticated users to read public job locations.';
COMMENT ON POLICY "skills_select_public" ON public.skills IS 'Allow guests and authenticated users to read public skill catalog entries.';
COMMENT ON POLICY "reference_data_admin_all" ON public.job_categories IS 'Allow administrators to manage job categories.';
COMMENT ON POLICY "job_types_admin_all" ON public.job_types IS 'Allow administrators to manage job types.';
COMMENT ON POLICY "job_locations_admin_all" ON public.job_locations IS 'Allow administrators to manage locations.';
COMMENT ON POLICY "skills_admin_all" ON public.skills IS 'Allow administrators to manage skills.';

-- =========================================================
-- Jobs
-- =========================================================

CREATE POLICY "jobs_select_public"
ON public.jobs
FOR SELECT
TO anon, authenticated
USING (status = 'published' AND deleted_at IS NULL);

CREATE POLICY "jobs_select_company"
ON public.jobs
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = jobs.company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "jobs_insert_company"
ON public.jobs
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "jobs_update_company"
ON public.jobs
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = jobs.company_id
      AND c.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = jobs.company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "jobs_admin_all"
ON public.jobs
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "jobs_select_public" ON public.jobs IS 'Allow guests and authenticated users to read published jobs only.';
COMMENT ON POLICY "jobs_select_company" ON public.jobs IS 'Allow companies to read their own job postings.';
COMMENT ON POLICY "jobs_insert_company" ON public.jobs IS 'Allow companies to create jobs for their own company profile.';
COMMENT ON POLICY "jobs_update_company" ON public.jobs IS 'Allow companies to update only their own job postings.';
COMMENT ON POLICY "jobs_admin_all" ON public.jobs IS 'Allow administrators to manage every job posting.';

-- =========================================================
-- Resumes and resume details
-- =========================================================

CREATE POLICY "resumes_select_self"
ON public.resumes
FOR SELECT
TO authenticated
USING (
  applicant_id = (
    SELECT a.id
    FROM public.applicants AS a
    WHERE a.profile_id = auth.uid()
    LIMIT 1
  )
);

CREATE POLICY "resumes_insert_self"
ON public.resumes
FOR INSERT
TO authenticated
WITH CHECK (
  applicant_id = (
    SELECT a.id
    FROM public.applicants AS a
    WHERE a.profile_id = auth.uid()
    LIMIT 1
  )
);

CREATE POLICY "resumes_update_self"
ON public.resumes
FOR UPDATE
TO authenticated
USING (
  applicant_id = (
    SELECT a.id
    FROM public.applicants AS a
    WHERE a.profile_id = auth.uid()
    LIMIT 1
  )
)
WITH CHECK (
  applicant_id = (
    SELECT a.id
    FROM public.applicants AS a
    WHERE a.profile_id = auth.uid()
    LIMIT 1
  )
);

CREATE POLICY "resumes_delete_self"
ON public.resumes
FOR DELETE
TO authenticated
USING (
  applicant_id = (
    SELECT a.id
    FROM public.applicants AS a
    WHERE a.profile_id = auth.uid()
    LIMIT 1
  )
);

CREATE POLICY "resume_details_admin_all"
ON public.resume_educations
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

CREATE POLICY "resume_experiences_admin_all"
ON public.resume_experiences
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

CREATE POLICY "resume_skills_admin_all"
ON public.resume_skills
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

CREATE POLICY "resume_certificates_admin_all"
ON public.resume_certificates
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

CREATE POLICY "resumes_admin_all"
ON public.resumes
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "resumes_select_self" ON public.resumes IS 'Allow applicants to read only their own resumes.';
COMMENT ON POLICY "resumes_insert_self" ON public.resumes IS 'Allow applicants to upload their own resumes.';
COMMENT ON POLICY "resumes_update_self" ON public.resumes IS 'Allow applicants to manage only their own resumes.';
COMMENT ON POLICY "resumes_delete_self" ON public.resumes IS 'Allow applicants to delete only their own resumes.';
COMMENT ON POLICY "resumes_admin_all" ON public.resumes IS 'Allow administrators to manage every resume record.';

-- =========================================================
-- Resume details scoped to owner resumes
-- =========================================================

CREATE POLICY "resume_educations_select_self"
ON public.resume_educations
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_educations.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_educations_insert_self"
ON public.resume_educations
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_educations.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_educations_update_self"
ON public.resume_educations
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_educations.resume_id
      AND a.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_educations.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_educations_delete_self"
ON public.resume_educations
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_educations.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_experiences_select_self"
ON public.resume_experiences
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_experiences.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_experiences_insert_self"
ON public.resume_experiences
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_experiences.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_experiences_update_self"
ON public.resume_experiences
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_experiences.resume_id
      AND a.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_experiences.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_experiences_delete_self"
ON public.resume_experiences
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_experiences.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_skills_select_self"
ON public.resume_skills
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_skills.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_skills_insert_self"
ON public.resume_skills
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_skills.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_skills_update_self"
ON public.resume_skills
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_skills.resume_id
      AND a.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_skills.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_skills_delete_self"
ON public.resume_skills
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_skills.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_certificates_select_self"
ON public.resume_certificates
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_certificates.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_certificates_insert_self"
ON public.resume_certificates
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_certificates.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_certificates_update_self"
ON public.resume_certificates
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_certificates.resume_id
      AND a.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_certificates.resume_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "resume_certificates_delete_self"
ON public.resume_certificates
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.resumes AS r
    JOIN public.applicants AS a ON a.id = r.applicant_id
    WHERE r.id = resume_certificates.resume_id
      AND a.profile_id = auth.uid()
  )
);

COMMENT ON POLICY "resume_educations_select_self" ON public.resume_educations IS 'Allow applicants to read educational history for their own resumes only.';
COMMENT ON POLICY "resume_educations_insert_self" ON public.resume_educations IS 'Allow applicants to add educational history to their own resumes.';
COMMENT ON POLICY "resume_educations_update_self" ON public.resume_educations IS 'Allow applicants to update educational history for their own resumes.';
COMMENT ON POLICY "resume_educations_delete_self" ON public.resume_educations IS 'Allow applicants to delete educational history for their own resumes.';
COMMENT ON POLICY "resume_experiences_select_self" ON public.resume_experiences IS 'Allow applicants to read work experience for their own resumes only.';
COMMENT ON POLICY "resume_experiences_insert_self" ON public.resume_experiences IS 'Allow applicants to add work experience to their own resumes.';
COMMENT ON POLICY "resume_experiences_update_self" ON public.resume_experiences IS 'Allow applicants to update work experience for their own resumes.';
COMMENT ON POLICY "resume_experiences_delete_self" ON public.resume_experiences IS 'Allow applicants to delete work experience for their own resumes.';
COMMENT ON POLICY "resume_skills_select_self" ON public.resume_skills IS 'Allow applicants to read skills attached to their own resumes only.';
COMMENT ON POLICY "resume_skills_insert_self" ON public.resume_skills IS 'Allow applicants to attach skills to their own resumes.';
COMMENT ON POLICY "resume_skills_update_self" ON public.resume_skills IS 'Allow applicants to update skills attached to their own resumes.';
COMMENT ON POLICY "resume_skills_delete_self" ON public.resume_skills IS 'Allow applicants to remove skills from their own resumes.';
COMMENT ON POLICY "resume_certificates_select_self" ON public.resume_certificates IS 'Allow applicants to read certificates for their own resumes only.';
COMMENT ON POLICY "resume_certificates_insert_self" ON public.resume_certificates IS 'Allow applicants to add certificates to their own resumes.';
COMMENT ON POLICY "resume_certificates_update_self" ON public.resume_certificates IS 'Allow applicants to update certificates for their own resumes.';
COMMENT ON POLICY "resume_certificates_delete_self" ON public.resume_certificates IS 'Allow applicants to delete certificates from their own resumes.';

-- =========================================================
-- Applications
-- =========================================================

CREATE POLICY "applications_insert_self"
ON public.applications
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.applicants AS a
    WHERE a.id = applications.applicant_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "applications_select_self"
ON public.applications
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.applicants AS a
    WHERE a.id = applications.applicant_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "applications_select_company"
ON public.applications
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.jobs AS j
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE j.id = applications.job_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "applications_update_company"
ON public.applications
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.jobs AS j
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE j.id = applications.job_id
      AND c.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.jobs AS j
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE j.id = applications.job_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "applications_admin_all"
ON public.applications
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "applications_insert_self" ON public.applications IS 'Allow applicants to submit applications only for themselves.';
COMMENT ON POLICY "applications_select_self" ON public.applications IS 'Allow applicants to read only their own applications.';
COMMENT ON POLICY "applications_select_company" ON public.applications IS 'Allow companies to read applications for their own jobs.';
COMMENT ON POLICY "applications_update_company" ON public.applications IS 'Allow companies to review applications for their own jobs.';
COMMENT ON POLICY "applications_admin_all" ON public.applications IS 'Allow administrators to manage all applications.';

-- =========================================================
-- Saved jobs
-- =========================================================

CREATE POLICY "saved_jobs_select_self"
ON public.saved_jobs
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.applicants AS a
    WHERE a.id = saved_jobs.applicant_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "saved_jobs_insert_self"
ON public.saved_jobs
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.applicants AS a
    WHERE a.id = saved_jobs.applicant_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "saved_jobs_update_self"
ON public.saved_jobs
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.applicants AS a
    WHERE a.id = saved_jobs.applicant_id
      AND a.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.applicants AS a
    WHERE a.id = saved_jobs.applicant_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "saved_jobs_delete_self"
ON public.saved_jobs
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.applicants AS a
    WHERE a.id = saved_jobs.applicant_id
      AND a.profile_id = auth.uid()
  )
);

CREATE POLICY "saved_jobs_admin_all"
ON public.saved_jobs
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "saved_jobs_select_self" ON public.saved_jobs IS 'Allow applicants to read only their own saved jobs.';
COMMENT ON POLICY "saved_jobs_insert_self" ON public.saved_jobs IS 'Allow applicants to save jobs for themselves.';
COMMENT ON POLICY "saved_jobs_update_self" ON public.saved_jobs IS 'Allow applicants to update only their own saved jobs.';
COMMENT ON POLICY "saved_jobs_delete_self" ON public.saved_jobs IS 'Allow applicants to delete only their own saved jobs.';
COMMENT ON POLICY "saved_jobs_admin_all" ON public.saved_jobs IS 'Allow administrators to manage all saved jobs.';

-- =========================================================
-- Notifications
-- =========================================================

CREATE POLICY "notifications_select_self"
ON public.notifications
FOR SELECT
TO authenticated
USING (profile_id = auth.uid());

CREATE POLICY "notifications_insert_self"
ON public.notifications
FOR INSERT
TO authenticated
WITH CHECK (profile_id = auth.uid());

CREATE POLICY "notifications_update_self"
ON public.notifications
FOR UPDATE
TO authenticated
USING (profile_id = auth.uid())
WITH CHECK (profile_id = auth.uid());

CREATE POLICY "notifications_admin_all"
ON public.notifications
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "notifications_select_self" ON public.notifications IS 'Allow users to read only their own notifications.';
COMMENT ON POLICY "notifications_insert_self" ON public.notifications IS 'Allow users to create notifications for themselves.';
COMMENT ON POLICY "notifications_update_self" ON public.notifications IS 'Allow users to update only their own notifications.';
COMMENT ON POLICY "notifications_admin_all" ON public.notifications IS 'Allow administrators to manage all notifications.';

-- =========================================================
-- Messages
-- =========================================================

CREATE POLICY "messages_select_own"
ON public.messages
FOR SELECT
TO authenticated
USING (
  sender_profile_id = auth.uid()
  OR receiver_profile_id = auth.uid()
);

CREATE POLICY "messages_insert_own"
ON public.messages
FOR INSERT
TO authenticated
WITH CHECK (sender_profile_id = auth.uid());

CREATE POLICY "messages_update_own"
ON public.messages
FOR UPDATE
TO authenticated
USING (
  sender_profile_id = auth.uid()
  OR receiver_profile_id = auth.uid()
)
WITH CHECK (
  sender_profile_id = auth.uid()
  OR receiver_profile_id = auth.uid()
);

CREATE POLICY "messages_admin_all"
ON public.messages
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "messages_select_own" ON public.messages IS 'Allow users to read messages involving their own profile only.';
COMMENT ON POLICY "messages_insert_own" ON public.messages IS 'Allow users to send messages only from their own profile.';
COMMENT ON POLICY "messages_update_own" ON public.messages IS 'Allow users to update only messages they are involved in.';
COMMENT ON POLICY "messages_admin_all" ON public.messages IS 'Allow administrators to manage all messages.';

-- =========================================================
-- Interviews
-- =========================================================

CREATE POLICY "interviews_select_self"
ON public.interviews
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.applications AS a
    JOIN public.applicants AS ap ON ap.id = a.applicant_id
    WHERE a.id = interviews.application_id
      AND ap.profile_id = auth.uid()
  )
  OR EXISTS (
    SELECT 1
    FROM public.applications AS a
    JOIN public.jobs AS j ON j.id = a.job_id
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE a.id = interviews.application_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "interviews_insert_company"
ON public.interviews
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.applications AS a
    JOIN public.jobs AS j ON j.id = a.job_id
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE a.id = interviews.application_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "interviews_update_company"
ON public.interviews
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.applications AS a
    JOIN public.jobs AS j ON j.id = a.job_id
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE a.id = interviews.application_id
      AND c.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.applications AS a
    JOIN public.jobs AS j ON j.id = a.job_id
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE a.id = interviews.application_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "interviews_admin_all"
ON public.interviews
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "interviews_select_self" ON public.interviews IS 'Allow applicants and companies to read interviews relevant to their own applications or jobs.';
COMMENT ON POLICY "interviews_insert_company" ON public.interviews IS 'Allow companies to schedule interviews for their own jobs only.';
COMMENT ON POLICY "interviews_update_company" ON public.interviews IS 'Allow companies to update interviews for their own jobs only.';
COMMENT ON POLICY "interviews_admin_all" ON public.interviews IS 'Allow administrators to manage all interviews.';

-- =========================================================
-- Subscriptions
-- =========================================================

CREATE POLICY "subscriptions_select_company"
ON public.subscriptions
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = subscriptions.company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "subscriptions_insert_company"
ON public.subscriptions
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = subscriptions.company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "subscriptions_update_company"
ON public.subscriptions
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = subscriptions.company_id
      AND c.profile_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = subscriptions.company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "subscriptions_delete_company"
ON public.subscriptions
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = subscriptions.company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "subscriptions_admin_all"
ON public.subscriptions
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "subscriptions_select_company" ON public.subscriptions IS 'Allow companies to read only their own subscriptions.';
COMMENT ON POLICY "subscriptions_insert_company" ON public.subscriptions IS 'Allow companies to create subscriptions for their own company.';
COMMENT ON POLICY "subscriptions_update_company" ON public.subscriptions IS 'Allow companies to update only their own subscriptions.';
COMMENT ON POLICY "subscriptions_delete_company" ON public.subscriptions IS 'Allow companies to delete only their own subscriptions.';
COMMENT ON POLICY "subscriptions_admin_all" ON public.subscriptions IS 'Allow administrators to manage all subscriptions.';

-- =========================================================
-- Payments
-- =========================================================

CREATE POLICY "payments_select_company"
ON public.payments
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.companies AS c
    WHERE c.id = payments.company_id
      AND c.profile_id = auth.uid()
  )
);

CREATE POLICY "payments_admin_all"
ON public.payments
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "payments_select_company" ON public.payments IS 'Allow companies to read only their own payments.';
COMMENT ON POLICY "payments_admin_all" ON public.payments IS 'Allow administrators to manage all payments.';

-- =========================================================
-- Audit logs
-- =========================================================

CREATE POLICY "audit_logs_admin_all"
ON public.audit_logs
FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.profiles AS admin_profile
    WHERE admin_profile.id = auth.uid()
      AND admin_profile.role = 'admin'
  )
);

COMMENT ON POLICY "audit_logs_admin_all" ON public.audit_logs IS 'Allow administrators to manage platform audit logs.';
