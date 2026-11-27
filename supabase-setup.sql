-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.
create table if not exists public.tracker (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null default '{"projects":[]}'::jsonb,
  plan       jsonb,
  updated_at timestamptz not null default now()
);

alter table public.tracker enable row level security;

-- Each signed-in user can only see and change their own row.
drop policy if exists "own row select" on public.tracker;
drop policy if exists "own row insert" on public.tracker;
drop policy if exists "own row update" on public.tracker;
create policy "own row select" on public.tracker for select to authenticated using (user_id = auth.uid());
create policy "own row insert" on public.tracker for insert to authenticated with check (user_id = auth.uid());
create policy "own row update" on public.tracker for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
-- No delete policy on purpose; no access at all for the anonymous role.
