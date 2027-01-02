-- PostGIS extension-owned functions in public are owned by supabase_admin.
-- The project postgres role cannot revoke their default grants; Supabase documents
-- these as extension-managed objects. Keep the attempted least-privilege revokes
-- here for auditability; they are effective only if executed by the owning role.
revoke all on function public.st_estimatedextent(text, text) from public, anon, authenticated;
revoke all on function public.st_estimatedextent(text, text, text) from public, anon, authenticated;
revoke all on function public.st_estimatedextent(text, text, text, boolean) from public, anon, authenticated;
