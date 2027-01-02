-- Persist RSVP answers for together-planning invitations.
-- The app has used this table from TogetherEventScreen; this migration makes
-- that contract reproducible and adds the relation required by the calendar join.
create table if not exists public.community_event_responses (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.community_events(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null check (status in ('yes', 'no', 'maybe')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint community_event_responses_event_user_key unique (event_id, user_id)
);

alter table public.community_event_responses
  add column if not exists id uuid default gen_random_uuid(),
  add column if not exists event_id uuid references public.community_events(id) on delete cascade,
  add column if not exists user_id uuid references auth.users(id) on delete cascade,
  add column if not exists status text not null default 'maybe',
  add column if not exists created_at timestamptz not null default now(),
  add column if not exists updated_at timestamptz not null default now();

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'community_event_responses_event_id_fkey'
      and conrelid = 'public.community_event_responses'::regclass
  ) then
    alter table public.community_event_responses
      add constraint community_event_responses_event_id_fkey
      foreign key (event_id) references public.community_events(id) on delete cascade;
  end if;
end
$$;

create unique index if not exists community_event_responses_event_user_uq
  on public.community_event_responses(event_id, user_id);
create index if not exists community_event_responses_user_updated_idx
  on public.community_event_responses(user_id, updated_at desc);

alter table public.community_event_responses enable row level security;

drop policy if exists "Users can read own responses and responses to own events" on public.community_event_responses;
create policy "Users can read own responses and responses to own events"
  on public.community_event_responses for select to authenticated
  using (
    user_id = (select auth.uid())
    or exists (
      select 1 from public.community_events e
      where e.id = event_id and e.creator_id = (select auth.uid())
    )
  );

drop policy if exists "Users can submit own event responses" on public.community_event_responses;
create policy "Users can submit own event responses"
  on public.community_event_responses for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists "Users can update own event responses" on public.community_event_responses;
create policy "Users can update own event responses"
  on public.community_event_responses for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists "Users can delete own event responses" on public.community_event_responses;
create policy "Users can delete own event responses"
  on public.community_event_responses for delete to authenticated
  using (user_id = (select auth.uid()));

grant select, insert, update, delete on public.community_event_responses to authenticated;
