-- Evaluate JWT helper functions once per statement instead of once per row.
-- These ALTER POLICY statements preserve each policy's original access conditions.
alter policy "Inviters can create activity invitations" on public.activity_invitations
with check ((select auth.uid()) = inviter_user_id and exists (
  select 1 from public.community_activities a
  where a.id = activity_invitations.activity_id and a.host_user_id = (select auth.uid())
));
alter policy "Inviters can read own activity invitations" on public.activity_invitations
using ((select auth.uid()) = inviter_user_id);
alter policy "Users read own activity notifications" on public.activity_notifications
using (recipient_user_id = (select auth.uid()));
alter policy "Users update own activity notifications" on public.activity_notifications
using (recipient_user_id = (select auth.uid()))
with check (recipient_user_id = (select auth.uid()));
alter policy "Users can join open future activities" on public.activity_participants
with check ((select auth.uid()) = user_id and exists (
  select 1 from public.community_activities a
  where a.id = activity_participants.activity_id and a.status = 'open' and a.starts_at > now()
));
alter policy "Users can leave activities" on public.activity_participants
using ((select auth.uid()) = user_id);
alter policy "Users can read own participation and hosts can see attendees" on public.activity_participants
using ((select auth.uid()) = user_id or exists (
  select 1 from public.community_activities a
  where a.id = activity_participants.activity_id and a.host_user_id = (select auth.uid())
));
alter policy "Users can update own participation" on public.activity_participants
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
alter policy "Admins can delete feedback" on public.app_feedback
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Admins can update feedback" on public.app_feedback
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Owners and admins can read feedback" on public.app_feedback
using (user_id = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Admins can delete food suggestions" on public.city_food_suggestions
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Admins can read food suggestions" on public.city_food_suggestions
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Admins can update food suggestions" on public.city_food_suggestions
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Anyone can submit food suggestions" on public.city_food_suggestions
with check (status = 'pending' and (user_id is null or user_id = (select auth.uid())));
alter policy "Admins can delete city foods" on public.city_foods
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Admins can insert city foods" on public.city_foods
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Admins can update city foods" on public.city_foods
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Public and admins can read city foods" on public.city_foods
using (is_active = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Hosts can create own community activities" on public.community_activities
with check ((select auth.uid()) = host_user_id);
alter policy "Hosts can delete own community activities" on public.community_activities
using ((select auth.uid()) = host_user_id);
alter policy "Hosts can update own community activities" on public.community_activities
using ((select auth.uid()) = host_user_id)
with check ((select auth.uid()) = host_user_id);
alter policy "Creators and admins can delete community events" on public.community_events
using (creator_id = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Creators and admins can update community events" on public.community_events
using (creator_id = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (creator_id = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Users create own community events" on public.community_events
with check (creator_id = (select auth.uid()));
alter policy "Admins can delete managed events" on public.events
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin' and admin_managed = true);
alter policy "Admins can insert managed events" on public.events
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin' and admin_managed = true and source_id is null and external_id is null);
alter policy "Admins can update events" on public.events
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Public and admins can read events" on public.events
using (is_active = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Only admins can delete offers" on public.offers
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Only admins can insert offers" on public.offers
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin' and created_by = (select auth.uid()));
alter policy "Only admins can update offers" on public.offers
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Public and admins can read offers" on public.offers
using (((is_active = true) and (starts_at is null or starts_at <= now()) and (ends_at is null or ends_at >= now()))
  or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Admins can update places" on public.places
using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Public and admins can read places" on public.places
using (is_active = true or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "Users can read own saved items" on public.saved_items
using ((select auth.uid()) = user_id);
alter policy "Users can remove own saved items" on public.saved_items
using ((select auth.uid()) = user_id);
alter policy "Users can update own saved items" on public.saved_items
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
