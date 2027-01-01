-- Complete the feedback feature's database contract before adding its admin policies.
-- Safe on an existing installation: missing columns are added without dropping records.
create table if not exists public.app_feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  email text,
  category text not null default 'Diğer',
  message text not null,
  app_version text,
  status text not null default 'new',
  created_at timestamptz not null default now()
);

alter table public.app_feedback
  add column if not exists id uuid default gen_random_uuid(),
  add column if not exists user_id uuid references auth.users(id) on delete set null,
  add column if not exists email text,
  add column if not exists category text not null default 'Diğer',
  add column if not exists message text not null default '',
  add column if not exists app_version text,
  add column if not exists status text not null default 'new',
  add column if not exists created_at timestamptz not null default now();

create unique index if not exists app_feedback_id_uq on public.app_feedback(id);
create index if not exists app_feedback_created_at_idx on public.app_feedback(created_at desc);

alter table public.app_feedback enable row level security;

drop policy if exists "Anyone can submit feedback" on public.app_feedback;
create policy "Anyone can submit feedback"
  on public.app_feedback for insert to anon, authenticated
  with check (user_id is null or user_id = (select auth.uid()));

drop policy if exists "Admins can read all feedback" on public.app_feedback;
create policy "Admins can read all feedback"
  on public.app_feedback for select to authenticated
  using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can update feedback" on public.app_feedback;
create policy "Admins can update feedback"
  on public.app_feedback for update to authenticated
  using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  with check ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Admins can delete feedback" on public.app_feedback;
create policy "Admins can delete feedback"
  on public.app_feedback for delete to authenticated
  using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

grant insert on public.app_feedback to anon, authenticated;
grant select, delete on public.app_feedback to authenticated;
grant update (status) on public.app_feedback to authenticated;
