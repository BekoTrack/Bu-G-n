-- Tighten privileges on the new feature tables.
-- RLS controls rows, but it does not protect TRUNCATE; remove broad default grants.
begin;
revoke all privileges on table public.calendar_notes from public, anon, authenticated;
revoke all privileges on table public.saved_place_notes from public, anon, authenticated;
revoke all privileges on table public.city_foods from public, anon, authenticated;
revoke all privileges on table public.city_food_suggestions from public, anon, authenticated;
revoke all privileges on table public.community_event_responses from public, anon, authenticated;
revoke all privileges on table public.app_feedback from public, anon, authenticated;

grant select, insert, update, delete on public.calendar_notes to authenticated;
grant select, insert, update, delete on public.saved_place_notes to authenticated;
grant select, insert, update, delete on public.community_event_responses to authenticated;

grant select on public.city_foods to anon, authenticated;
grant insert, update, delete on public.city_foods to authenticated;
grant insert on public.city_food_suggestions to anon, authenticated;
grant select, delete on public.city_food_suggestions to authenticated;
grant update (status) on public.city_food_suggestions to authenticated;

grant insert on public.app_feedback to anon, authenticated;
grant select, delete on public.app_feedback to authenticated;
grant update (status) on public.app_feedback to authenticated;

revoke all on function public.swap_city_food_order(uuid, uuid) from public, anon, authenticated;
grant execute on function public.swap_city_food_order(uuid, uuid) to authenticated;
revoke all on function public.enforce_activity_capacity() from public, anon, authenticated, service_role;
revoke all on function public.notify_activity_host_of_response() from public, anon, authenticated, service_role;
alter function public.enforce_activity_capacity() set search_path = pg_catalog, public, pg_temp;
alter function public.notify_activity_host_of_response() set search_path = pg_catalog, public, pg_temp;
commit;
