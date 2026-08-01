-- =========================================================
-- Pintu Kerja Indonesia
-- Supabase Storage architecture and access policies
-- Production-ready bucket definitions and RLS policies
-- =========================================================

-- =========================================================
-- 1. Bucket creation
-- =========================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'avatars',
  'avatars',
  false,
  2097152,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'company-logos',
  'company-logos',
  true,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'company-banners',
  'company-banners',
  true,
  10485760,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'resumes',
  'resumes',
  false,
  10485760,
  ARRAY['application/pdf']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'certificates',
  'certificates',
  false,
  10485760,
  ARRAY['application/pdf']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'portfolio',
  'portfolio',
  false,
  20971520,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml', 'application/pdf']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'job-images',
  'job-images',
  true,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'system-assets',
  'system-assets',
  true,
  20971520,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/svg+xml', 'application/pdf']
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- =========================================================
-- 2. Storage policies for avatars
-- =========================================================

DROP POLICY IF EXISTS "avatars_select_owner_or_admin" ON storage.objects;
DROP POLICY IF EXISTS "avatars_insert_owner" ON storage.objects;
DROP POLICY IF EXISTS "avatars_update_owner" ON storage.objects;
DROP POLICY IF EXISTS "avatars_delete_owner" ON storage.objects;
DROP POLICY IF EXISTS "avatars_admin_all" ON storage.objects;

CREATE POLICY "avatars_select_owner_or_admin"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'avatars'
  AND (
    owner = auth.uid()
    OR EXISTS (
      SELECT 1
      FROM public.profiles AS p
      WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
  )
);

CREATE POLICY "avatars_insert_owner"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'avatars'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/avatar/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "avatars_update_owner"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'avatars'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
)
WITH CHECK (
  bucket_id = 'avatars'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/avatar/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "avatars_delete_owner"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'avatars'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
);

CREATE POLICY "avatars_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'avatars'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'avatars'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

COMMENT ON POLICY "avatars_select_owner_or_admin" ON storage.objects IS 'Applicants may read their own avatars; admins may read all avatars.';
COMMENT ON POLICY "avatars_insert_owner" ON storage.objects IS 'Applicants may upload only their own avatar images.';
COMMENT ON POLICY "avatars_update_owner" ON storage.objects IS 'Applicants may update only their own avatar images.';
COMMENT ON POLICY "avatars_delete_owner" ON storage.objects IS 'Applicants may delete only their own avatar images.';
COMMENT ON POLICY "avatars_admin_all" ON storage.objects IS 'Admins may manage all avatar objects.';

-- =========================================================
-- 3. Storage policies for company logos and banners
-- =========================================================

DROP POLICY IF EXISTS "company_logos_select_public" ON storage.objects;
DROP POLICY IF EXISTS "company_logos_select_owner_or_admin" ON storage.objects;
DROP POLICY IF EXISTS "company_logos_insert_owner" ON storage.objects;
DROP POLICY IF EXISTS "company_logos_update_owner" ON storage.objects;
DROP POLICY IF EXISTS "company_logos_delete_owner" ON storage.objects;
DROP POLICY IF EXISTS "company_logos_admin_all" ON storage.objects;

DROP POLICY IF EXISTS "company_banners_select_public" ON storage.objects;
DROP POLICY IF EXISTS "company_banners_select_owner_or_admin" ON storage.objects;
DROP POLICY IF EXISTS "company_banners_insert_owner" ON storage.objects;
DROP POLICY IF EXISTS "company_banners_update_owner" ON storage.objects;
DROP POLICY IF EXISTS "company_banners_delete_owner" ON storage.objects;
DROP POLICY IF EXISTS "company_banners_admin_all" ON storage.objects;

CREATE POLICY "company_logos_select_public"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (
  bucket_id = 'company-logos'
  AND EXISTS (
    SELECT 1
    FROM storage.buckets AS b
    WHERE b.id = bucket_id
      AND b.public = true
  )
);

CREATE POLICY "company_logos_select_owner_or_admin"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'company-logos'
  AND (
    owner = auth.uid()
    OR EXISTS (
      SELECT 1
      FROM public.profiles AS p
      WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
  )
);

CREATE POLICY "company_logos_insert_owner"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'company-logos'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND name ~ ('^' || auth.uid()::text || '/logo/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "company_logos_update_owner"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'company-logos'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
)
WITH CHECK (
  bucket_id = 'company-logos'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND name ~ ('^' || auth.uid()::text || '/logo/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "company_logos_delete_owner"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'company-logos'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
);

CREATE POLICY "company_logos_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'company-logos'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'company-logos'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

CREATE POLICY "company_banners_select_public"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (
  bucket_id = 'company-banners'
  AND EXISTS (
    SELECT 1
    FROM storage.buckets AS b
    WHERE b.id = bucket_id
      AND b.public = true
  )
);

CREATE POLICY "company_banners_select_owner_or_admin"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'company-banners'
  AND (
    owner = auth.uid()
    OR EXISTS (
      SELECT 1
      FROM public.profiles AS p
      WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
  )
);

CREATE POLICY "company_banners_insert_owner"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'company-banners'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND name ~ ('^' || auth.uid()::text || '/banner/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "company_banners_update_owner"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'company-banners'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
)
WITH CHECK (
  bucket_id = 'company-banners'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND name ~ ('^' || auth.uid()::text || '/banner/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "company_banners_delete_owner"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'company-banners'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
);

CREATE POLICY "company_banners_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'company-banners'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'company-banners'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

COMMENT ON POLICY "company_logos_select_public" ON storage.objects IS 'Guests and authenticated users may read public company logos.';
COMMENT ON POLICY "company_logos_select_owner_or_admin" ON storage.objects IS 'Companies may read their own logos; admins may read all logos.';
COMMENT ON POLICY "company_logos_insert_owner" ON storage.objects IS 'Companies may upload only their own logo files.';
COMMENT ON POLICY "company_logos_update_owner" ON storage.objects IS 'Companies may update only their own logo files.';
COMMENT ON POLICY "company_logos_delete_owner" ON storage.objects IS 'Companies may delete only their own logo files.';
COMMENT ON POLICY "company_logos_admin_all" ON storage.objects IS 'Admins may manage all company logo objects.';
COMMENT ON POLICY "company_banners_select_public" ON storage.objects IS 'Guests and authenticated users may read public company banners.';
COMMENT ON POLICY "company_banners_select_owner_or_admin" ON storage.objects IS 'Companies may read their own banners; admins may read all banners.';
COMMENT ON POLICY "company_banners_insert_owner" ON storage.objects IS 'Companies may upload only their own banner files.';
COMMENT ON POLICY "company_banners_update_owner" ON storage.objects IS 'Companies may update only their own banner files.';
COMMENT ON POLICY "company_banners_delete_owner" ON storage.objects IS 'Companies may delete only their own banner files.';
COMMENT ON POLICY "company_banners_admin_all" ON storage.objects IS 'Admins may manage all company banner objects.';

-- =========================================================
-- 4. Storage policies for resumes, certificates, and portfolio
-- =========================================================

DROP POLICY IF EXISTS "resumes_select_owner_or_admin" ON storage.objects;
DROP POLICY IF EXISTS "resumes_insert_owner" ON storage.objects;
DROP POLICY IF EXISTS "resumes_update_owner" ON storage.objects;
DROP POLICY IF EXISTS "resumes_delete_owner" ON storage.objects;
DROP POLICY IF EXISTS "resumes_admin_all" ON storage.objects;

DROP POLICY IF EXISTS "certificates_select_owner_or_admin" ON storage.objects;
DROP POLICY IF EXISTS "certificates_insert_owner" ON storage.objects;
DROP POLICY IF EXISTS "certificates_update_owner" ON storage.objects;
DROP POLICY IF EXISTS "certificates_delete_owner" ON storage.objects;
DROP POLICY IF EXISTS "certificates_admin_all" ON storage.objects;

DROP POLICY IF EXISTS "portfolio_select_owner_or_admin" ON storage.objects;
DROP POLICY IF EXISTS "portfolio_insert_owner" ON storage.objects;
DROP POLICY IF EXISTS "portfolio_update_owner" ON storage.objects;
DROP POLICY IF EXISTS "portfolio_delete_owner" ON storage.objects;
DROP POLICY IF EXISTS "portfolio_admin_all" ON storage.objects;

CREATE POLICY "resumes_select_owner_or_admin"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'resumes'
  AND (
    owner = auth.uid()
    OR EXISTS (
      SELECT 1
      FROM public.profiles AS p
      WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
  )
);

CREATE POLICY "resumes_insert_owner"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'resumes'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/resume/[^/]+\.pdf$')
);

CREATE POLICY "resumes_update_owner"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'resumes'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
)
WITH CHECK (
  bucket_id = 'resumes'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/resume/[^/]+\.pdf$')
);

CREATE POLICY "resumes_delete_owner"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'resumes'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
);

CREATE POLICY "resumes_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'resumes'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'resumes'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

CREATE POLICY "certificates_select_owner_or_admin"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'certificates'
  AND (
    owner = auth.uid()
    OR EXISTS (
      SELECT 1
      FROM public.profiles AS p
      WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
  )
);

CREATE POLICY "certificates_insert_owner"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'certificates'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/certificate/[^/]+\.pdf$')
);

CREATE POLICY "certificates_update_owner"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'certificates'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
)
WITH CHECK (
  bucket_id = 'certificates'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/certificate/[^/]+\.pdf$')
);

CREATE POLICY "certificates_delete_owner"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'certificates'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
);

CREATE POLICY "certificates_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'certificates'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'certificates'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

CREATE POLICY "portfolio_select_owner_or_admin"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'portfolio'
  AND (
    owner = auth.uid()
    OR EXISTS (
      SELECT 1
      FROM public.profiles AS p
      WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
  )
);

CREATE POLICY "portfolio_insert_owner"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'portfolio'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/portfolio/[^/]+\.(jpg|jpeg|png|webp|svg|pdf)$')
);

CREATE POLICY "portfolio_update_owner"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'portfolio'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
)
WITH CHECK (
  bucket_id = 'portfolio'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
  AND name ~ ('^' || auth.uid()::text || '/portfolio/[^/]+\.(jpg|jpeg|png|webp|svg|pdf)$')
);

CREATE POLICY "portfolio_delete_owner"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'portfolio'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'applicant'
  )
);

CREATE POLICY "portfolio_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'portfolio'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'portfolio'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

COMMENT ON POLICY "resumes_select_owner_or_admin" ON storage.objects IS 'Applicants may read their own resume objects; admins may read all resumes.';
COMMENT ON POLICY "resumes_insert_owner" ON storage.objects IS 'Applicants may upload only their own resume documents.';
COMMENT ON POLICY "resumes_update_owner" ON storage.objects IS 'Applicants may update only their own resume documents.';
COMMENT ON POLICY "resumes_delete_owner" ON storage.objects IS 'Applicants may delete only their own resume documents.';
COMMENT ON POLICY "resumes_admin_all" ON storage.objects IS 'Admins may manage all resume objects.';
COMMENT ON POLICY "certificates_select_owner_or_admin" ON storage.objects IS 'Applicants may read their own certificate objects; admins may read all certificates.';
COMMENT ON POLICY "certificates_insert_owner" ON storage.objects IS 'Applicants may upload only their own certificate documents.';
COMMENT ON POLICY "certificates_update_owner" ON storage.objects IS 'Applicants may update only their own certificate documents.';
COMMENT ON POLICY "certificates_delete_owner" ON storage.objects IS 'Applicants may delete only their own certificate documents.';
COMMENT ON POLICY "certificates_admin_all" ON storage.objects IS 'Admins may manage all certificate objects.';
COMMENT ON POLICY "portfolio_select_owner_or_admin" ON storage.objects IS 'Applicants may read their own portfolio objects; admins may read all portfolio objects.';
COMMENT ON POLICY "portfolio_insert_owner" ON storage.objects IS 'Applicants may upload only their own portfolio assets.';
COMMENT ON POLICY "portfolio_update_owner" ON storage.objects IS 'Applicants may update only their own portfolio assets.';
COMMENT ON POLICY "portfolio_delete_owner" ON storage.objects IS 'Applicants may delete only their own portfolio assets.';
COMMENT ON POLICY "portfolio_admin_all" ON storage.objects IS 'Admins may manage all portfolio objects.';

-- =========================================================
-- 5. Storage policies for job images
-- =========================================================

DROP POLICY IF EXISTS "job_images_select_public" ON storage.objects;
DROP POLICY IF EXISTS "job_images_select_owner_or_admin" ON storage.objects;
DROP POLICY IF EXISTS "job_images_insert_owner" ON storage.objects;
DROP POLICY IF EXISTS "job_images_update_owner" ON storage.objects;
DROP POLICY IF EXISTS "job_images_delete_owner" ON storage.objects;
DROP POLICY IF EXISTS "job_images_admin_all" ON storage.objects;

CREATE POLICY "job_images_select_public"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (
  bucket_id = 'job-images'
  AND EXISTS (
    SELECT 1
    FROM storage.buckets AS b
    WHERE b.id = bucket_id
      AND b.public = true
  )
);

CREATE POLICY "job_images_select_owner_or_admin"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'job-images'
  AND (
    owner = auth.uid()
    OR EXISTS (
      SELECT 1
      FROM public.profiles AS p
      WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
  )
);

CREATE POLICY "job_images_insert_owner"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'job-images'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND split_part(name, '/', 1) = auth.uid()::text
  AND EXISTS (
    SELECT 1
    FROM public.jobs AS j
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE c.profile_id = auth.uid()
      AND j.id::text = split_part(name, '/', 2)
  )
  AND name ~ ('^' || auth.uid()::text || '/[^/]+/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "job_images_update_owner"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'job-images'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
)
WITH CHECK (
  bucket_id = 'job-images'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
  AND split_part(name, '/', 1) = auth.uid()::text
  AND EXISTS (
    SELECT 1
    FROM public.jobs AS j
    JOIN public.companies AS c ON c.id = j.company_id
    WHERE c.profile_id = auth.uid()
      AND j.id::text = split_part(name, '/', 2)
  )
  AND name ~ ('^' || auth.uid()::text || '/[^/]+/[^/]+\.(jpg|jpeg|png|webp|svg)$')
);

CREATE POLICY "job_images_delete_owner"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'job-images'
  AND owner = auth.uid()
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'company'
  )
);

CREATE POLICY "job_images_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'job-images'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'job-images'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

COMMENT ON POLICY "job_images_select_public" ON storage.objects IS 'Guests and authenticated users may read public job images.';
COMMENT ON POLICY "job_images_select_owner_or_admin" ON storage.objects IS 'Companies may read their own job images; admins may read all job images.';
COMMENT ON POLICY "job_images_insert_owner" ON storage.objects IS 'Companies may upload job images only for jobs they own.';
COMMENT ON POLICY "job_images_update_owner" ON storage.objects IS 'Companies may update job images only for jobs they own.';
COMMENT ON POLICY "job_images_delete_owner" ON storage.objects IS 'Companies may delete job images only for jobs they own.';
COMMENT ON POLICY "job_images_admin_all" ON storage.objects IS 'Admins may manage all job images.';

-- =========================================================
-- 6. Storage policies for system assets
-- =========================================================

DROP POLICY IF EXISTS "system_assets_select_public" ON storage.objects;
DROP POLICY IF EXISTS "system_assets_admin_all" ON storage.objects;

CREATE POLICY "system_assets_select_public"
ON storage.objects
FOR SELECT
TO anon, authenticated
USING (
  bucket_id = 'system-assets'
  AND EXISTS (
    SELECT 1
    FROM storage.buckets AS b
    WHERE b.id = bucket_id
      AND b.public = true
  )
);

CREATE POLICY "system_assets_admin_all"
ON storage.objects
FOR ALL
TO authenticated
USING (
  bucket_id = 'system-assets'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
)
WITH CHECK (
  bucket_id = 'system-assets'
  AND EXISTS (
    SELECT 1
    FROM public.profiles AS p
    WHERE p.id = auth.uid()
      AND p.role = 'admin'
  )
);

COMMENT ON POLICY "system_assets_select_public" ON storage.objects IS 'Guests and authenticated users may read public system assets.';
COMMENT ON POLICY "system_assets_admin_all" ON storage.objects IS 'Admins may manage all system asset objects.';
