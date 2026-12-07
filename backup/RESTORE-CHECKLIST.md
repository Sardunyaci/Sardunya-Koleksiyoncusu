# Recovery acceptance checklist

Status: staging only; no production backup or restore has been verified.

## Required configuration
- Environment sardunya-backup: restrict to reviewed backup workflow branch.
- DATABASE_URL: session pooler URI, rotated if exposed, SSL required.
- RCLONE_CONFIG_CONTENT: private Drive OAuth and read-only Supabase S3 configuration; never commit.
- AGE_RECIPIENT: public age recipient. Keep private identity offline, with a second secure copy.
- RCLONE_REMOTE: authorized private Drive folder remote.
- STORAGE_REMOTE: authorized Supabase S3 source covering all required buckets.
- Verify PostgreSQL client major version is compatible with server.
- OAuth testing tokens may expire after seven days; resolve before unattended operation.

## First run
Manual dispatch requires workflow on default branch. Obtain explicit approval for default-branch workflow changes; do not merge unrelated staging catalog changes.
Verify all three encrypted files in same run folder. A partial folder is not a successful backup.
Check actual storage coverage, including external media references, and database schemas, grants, extensions, roles and Auth configuration. Current scripts cover public/auth/storage schemas and tracked main source only, not all platform settings or Git history.

## Recovery test
Use a separate disposable Supabase project, never production.
Decrypt locally with offline identity; inspect pg_restore inventory.
Restore supported schema/data in dependency order, accounting for managed Auth/storage objects and role mappings. Do not blindly overwrite managed schemas.
Extract media safely and verify SHA256SUMS from media directory. Restore objects and verify bucket permissions and metadata.
Compare counts and representative records, test admin and ordinary user access, RLS, product images/videos and membership flows.
Record recovery duration, missing items and test result. No automatic deletion or production restore until explicit approval and successful test.
Enable daily schedule only after successful test and review of default branch/environment restrictions. Retention target 30 days, subject to storage capacity and verified recovery.
