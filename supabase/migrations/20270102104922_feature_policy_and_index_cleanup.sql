-- Consolidate duplicate policies and indexes created during feature integration.
begin;
drop index if exists public.app_feedback_id_uq;
drop index if exists public.community_event_responses_event_user_uq;

drop policy if exists "Admins can read all feedback" on public.app_feedback;
drop policy if exists "Users can read own feedback" on public.app_feedback;
create policy "Owners and admins can read feedback" on public.app_feedback
for select to authenticated
using (user_id = (select auth.uid()) or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can delete feedback" on public.app_feedback;
create policy "Admins can delete feedback" on public.app_feedback
for delete to authenticated
using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can update feedback" on public.app_feedback;
create policy "Admins can update feedback" on public.app_feedback
for update to authenticated
using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can read all city foods" on public.city_foods;
drop policy if exists "Public can read published city foods" on public.city_foods;
create policy "Public and admins can read city foods" on public.city_foods
for select to anon, authenticated
using (is_active = true or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Users can add own response to an event" on public.community_event_responses;
drop policy if exists "Users can read own response and creators can see event response" on public.community_event_responses;
drop policy if exists "Users can update own event response" on public.community_event_responses;

drop policy if exists "Admins can delete all community events" on public.community_events;
drop policy if exists "Creators delete own community events" on public.community_events;
create policy "Creators and admins can delete community events" on public.community_events
for delete to authenticated
using (creator_id = (select auth.uid()) or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can update all community events" on public.community_events;
drop policy if exists "Creators update own community events" on public.community_events;
create policy "Creators and admins can update community events" on public.community_events
for update to authenticated
using (creator_id = (select auth.uid()) or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check (creator_id = (select auth.uid()) or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can read all events" on public.events;
drop policy if exists "Public can read active events" on public.events;
create policy "Public and admins can read events" on public.events
for select to anon, authenticated
using (is_active = true or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can read all offers" on public.offers;
drop policy if exists "Public can read active offers" on public.offers;
create policy "Public and admins can read offers" on public.offers
for select to anon, authenticated
using (
  ((is_active = true) and (starts_at is null or starts_at <= now()) and (ends_at is null or ends_at >= now()))
  or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
);

drop policy if exists "Admins can read all places" on public.places;
drop policy if exists "Public can read active places" on public.places;
create policy "Public and admins can read places" on public.places
for select to anon, authenticated
using (is_active = true or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Users can save items to own account" on public.saved_items;
commit;
