-- Run in Supabase SQL editor. Read-only; no customer rows or secrets returned.
BEGIN TRANSACTION READ ONLY;
SELECT schemaname, tablename, rowsecurity FROM pg_tables WHERE schemaname IN ('public','storage') ORDER BY 1,2;
SELECT schemaname, tablename, policyname, roles, cmd, qual, with_check FROM pg_policies WHERE schemaname IN ('public','storage') ORDER BY 1,2,3;
SELECT table_schema, table_name, grantee, privilege_type FROM information_schema.role_table_grants WHERE table_schema IN ('public','storage') AND grantee IN ('anon','authenticated') ORDER BY 1,2,3,4;
SELECT table_name,column_name,data_type FROM information_schema.columns WHERE table_schema='public' ORDER BY table_name,ordinal_position;
SELECT conrelid::regclass AS relation, conname, pg_get_constraintdef(oid) AS definition FROM pg_constraint WHERE connamespace='public'::regnamespace ORDER BY 1,2;
SELECT id, public FROM storage.buckets ORDER BY id;
SELECT bucket_id,count(*) AS object_count FROM storage.objects GROUP BY bucket_id ORDER BY bucket_id;
SELECT count(*) AS orphan_images FROM public.product_images i LEFT JOIN public.products p ON p.id=i.product_id WHERE p.id IS NULL;
SELECT count(*) AS orphan_variant_media FROM public.product_variant_media i LEFT JOIN public.products p ON p.id=i.product_id WHERE p.id IS NULL;
SELECT count(*) AS orphan_variants FROM public.product_variants i LEFT JOIN public.products p ON p.id=i.product_id WHERE p.id IS NULL;
SELECT count(*) AS duplicate_code_groups FROM (SELECT product_code FROM public.products GROUP BY product_code HAVING count(*)>1) d;
ROLLBACK;
