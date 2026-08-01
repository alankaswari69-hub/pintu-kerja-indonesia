# Pintu Kerja Indonesia - Storage Architecture

## 1. Overview

Supabase Storage is used as the persistent file layer for applicant documents, company media, job assets, and admin-managed platform content. The design below follows Supabase Storage best practices and enforces role-based access through storage policies backed by the existing profile and role model from the platform schema.

## 2. Storage Principles

- Use dedicated buckets for each content class.
- Keep private and public content separated.
- Enforce object paths that encode ownership.
- Restrict uploads by MIME type and file size.
- Use the authenticated user identity through auth.uid().
- Prefer least-privilege access.
- Keep public assets readable by guests while keeping private content inaccessible to unauthenticated users.

## 3. Bucket Naming Conventions

- Bucket IDs are lowercase and kebab-case.
- Bucket names mirror the business domain directly.
- Object paths use the pattern: {owner_key}/{resource_key}/{file_name}.
- Ownership is encoded in the object path using the profile UUID.

## 4. Folder Naming Conventions

- Avatars: avatars/{profile_id}/avatar/{file_name}
- Company logos: company-logos/{profile_id}/logo/{file_name}
- Company banners: company-banners/{profile_id}/banner/{file_name}
- Resumes: resumes/{profile_id}/resume/{file_name}
- Certificates: certificates/{profile_id}/certificate/{file_name}
- Portfolio: portfolio/{profile_id}/portfolio/{file_name}
- Job images: job-images/{profile_id}/{job_id}/{file_name}
- System assets: system-assets/{admin_id}/{file_name}

## 5. File Naming Conventions

- Use lowercase ASCII characters.
- Avoid spaces and special characters.
- Prefer descriptive, stable names such as avatar, logo, banner, resume, certificate, portfolio, job-cover, or system-asset.
- Preserve file extension for MIME validation.
- Example: avatar.webp, logo.png, banner.jpg, resume-01.pdf, certificate-01.pdf.

## 6. Bucket Inventory

| Bucket | Purpose | Allowed file types | Max size | Visibility | Upload | Update | Delete | Download |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| avatars | Applicant profile pictures | jpg, jpeg, png, webp, svg | 2 MB | Private | Applicant only for own avatar | Applicant only for own avatar | Applicant only for own avatar | Applicant and admin |
| company-logos | Company brand logo images | jpg, jpeg, png, webp, svg | 5 MB | Public | Company only for own company logo | Company only for own company logo | Company only for own company logo | Guest, authenticated users, and admin |
| company-banners | Company hero/banner images | jpg, jpeg, png, webp, svg | 10 MB | Public | Company only for own company banner | Company only for own company banner | Company only for own company banner | Guest, authenticated users, and admin |
| resumes | Applicant resume documents | pdf | 10 MB | Private | Applicant only for own resume | Applicant only for own resume | Applicant only for own resume | Applicant and admin |
| certificates | Applicant certificate documents | pdf | 10 MB | Private | Applicant only for own certificate | Applicant only for own certificate | Applicant only for own certificate | Applicant and admin |
| portfolio | Applicant portfolio media and attachments | jpg, jpeg, png, webp, svg, pdf | 20 MB | Private | Applicant only for own portfolio | Applicant only for own portfolio | Applicant only for own portfolio | Applicant and admin |
| job-images | Images used for job postings | jpg, jpeg, png, webp, svg | 5 MB | Public | Company only for jobs they own | Company only for jobs they own | Company only for jobs they own | Guest, authenticated users, and admin |
| system-assets | Platform-wide assets such as marketing media and shared visuals | jpg, jpeg, png, webp, svg, pdf | 20 MB | Public | Admin only | Admin only | Admin only | Guest, authenticated users, and admin |

## 7. Bucket-by-Bucket Security Model

### avatars
- Purpose: Stores applicant profile pictures.
- Security posture: private by default to prevent personal profile images from being broadly discoverable.
- Allowed MIME types: image/jpeg, image/png, image/webp, image/svg+xml.
- Max size: 2 MB.
- Policies: applicants can manage only their own avatar path; admins can manage all avatars; guests cannot read avatars.

### company-logos
- Purpose: Stores public company brand logos.
- Security posture: public because company logos are part of public company profiles.
- Allowed MIME types: image/jpeg, image/png, image/webp, image/svg+xml.
- Max size: 5 MB.
- Policies: companies can manage only their own logo path; admins can manage all logos; guests and authenticated users may read public logos.

### company-banners
- Purpose: Stores public company banner images.
- Security posture: public because banners are part of public company presentation.
- Allowed MIME types: image/jpeg, image/png, image/webp, image/svg+xml.
- Max size: 10 MB.
- Policies: companies can manage only their own banner path; admins can manage all banners; guests and authenticated users may read public banners.

### resumes
- Purpose: Stores applicant resume files.
- Security posture: private because resumes contain sensitive personal information.
- Allowed MIME types: application/pdf.
- Max size: 10 MB.
- Policies: applicants can manage only their own resume objects; admins can manage all resumes; guests cannot read resumes.

### certificates
- Purpose: Stores applicant certificate documents.
- Security posture: private because certificates may contain sensitive identity and credential data.
- Allowed MIME types: application/pdf.
- Max size: 10 MB.
- Policies: applicants can manage only their own certificate objects; admins can manage all certificate objects; guests cannot read certificates.

### portfolio
- Purpose: Stores applicant portfolio materials such as project screenshots or PDF case studies.
- Security posture: private for privacy and ownership control.
- Allowed MIME types: image/jpeg, image/png, image/webp, image/svg+xml, application/pdf.
- Max size: 20 MB.
- Policies: applicants can manage only their own portfolio objects; admins can manage all portfolio objects; guests cannot read portfolio files.

### job-images
- Purpose: Stores images associated with job postings.
- Security posture: public because job images are part of public listings.
- Allowed MIME types: image/jpeg, image/png, image/webp, image/svg+xml.
- Max size: 5 MB.
- Policies: companies can manage images only for jobs they own; admins can manage all job images; guests and authenticated users may read public job images.

### system-assets
- Purpose: Stores shared platform assets such as marketing images, illustrations, and documentation assets.
- Security posture: public to support landing pages, marketing, and shared UI content.
- Allowed MIME types: image/jpeg, image/png, image/webp, image/svg+xml, application/pdf.
- Max size: 20 MB.
- Policies: admins can manage the bucket; guests and authenticated users may read public system assets.

## 8. Security Policies Summary

### Applicant policies
- Applicants may upload, update, and delete only their own avatars.
- Applicants may upload, update, and delete only their own resumes.
- Applicants may upload, update, and delete only their own certificates.
- Applicants may upload, update, and delete only their own portfolio assets.
- Applicants may read only the objects they own in private buckets.
- Applicants may not access other users’ private storage objects.

### Company policies
- Companies may upload, update, and delete only their own company logos.
- Companies may upload, update, and delete only their own company banners.
- Companies may upload, update, and delete images only for jobs they own.
- Companies may not access other companies’ private or public assets outside their own ownership scope.

### Admin policies
- Admins may read, write, update, and delete any object in every bucket.
- Admins are the only role permitted to manage system assets.

### Guest policies
- Guests may read only public buckets.
- Guests may not upload, update, or delete any object.
- Guests may not access private buckets.

## 9. Security Recommendations

- Keep private buckets private and never rely on a public bucket for sensitive content.
- Use object paths that encode ownership so policies can validate access without exposing other users’ content.
- Enforce MIME type and size constraints at the bucket level.
- Prefer short-lived signed URLs for temporary share access when needed.
- Do not expose storage object metadata that reveals private paths to unauthorized users.
- Keep admin access auditable and limited to administrative workflows.

## 10. Lifecycle Recommendations

- Enable object versioning where available to recover from accidental deletions.
- Apply lifecycle rules to remove stale temporary uploads and old versions.
- Convert large images to optimized formats such as WebP for public-facing media.
- Store derived files separately from originals where applicable.
- Retain resumes and certificates only as long as required by the hiring workflow or compliance policy.

## 11. Backup Recommendations

- Treat storage as a first-class backup surface alongside the database.
- Maintain versioning or backup retention for public media and private applicant documents.
- Consider export or replication strategies for critical content such as resumes, certificates, and company branding assets.
- Ensure that backup and recovery procedures are tested periodically.
