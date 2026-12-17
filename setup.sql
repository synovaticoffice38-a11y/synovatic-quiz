-- Synovatic Quiz backend. Run this once in Supabase: SQL Editor > New query > paste > Run.

create table if not exists public.quiz_attempts (
  id uuid primary key,
  created_at timestamptz not null default now(),
  applicant_name text not null check (char_length(applicant_name) between 1 and 80),
  position text not null check (char_length(position) between 1 and 80),
  started_at timestamptz,
  completed_at timestamptz,
  total_ms int check (total_ms >= 0),
  score numeric check (score between 0 and 100),
  accuracy numeric check (accuracy between 0 and 100),
  correct int, incorrect int, missed int,
  r1_score numeric, r2_score numeric, r3_score numeric, r4_score numeric,
  r1_ms int, r2_ms int, r3_ms int, r4_ms int,
  left_page_count int default 0,
  away_ms int default 0,
  refresh_count int default 0,
  language text,
  user_agent text,
  screen text,
  timezone text,
  -- admin-only tracking fields
  status text not null default 'new' check (status in ('new','shortlisted','interview','hired','rejected')),
  notes text
);
create index if not exists quiz_attempts_created_idx on public.quiz_attempts (created_at desc);

-- list of admin accounts
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text
);

create or replace function public.is_admin() returns boolean
language sql security definer set search_path = public stable as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

alter table public.quiz_attempts enable row level security;
alter table public.admins enable row level security;

-- Applicants (not logged in) may ONLY insert. They can never read anything back.
create policy "applicants can submit" on public.quiz_attempts
  for insert to anon, authenticated
  with check (status = 'new' and notes is null);

-- Only admins can read, update (status/notes) or delete.
create policy "admins read" on public.quiz_attempts for select to authenticated using (public.is_admin());
create policy "admins update" on public.quiz_attempts for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admins delete" on public.quiz_attempts for delete to authenticated using (public.is_admin());

-- Admins can see the admin list; nobody can edit it from the website (add admins via SQL only).
create policy "admins see admins" on public.admins for select to authenticated using (public.is_admin());

-- ADD AN ADMIN: first create the user in Authentication > Users > Add user (email + password),
-- then run this with their email:
-- insert into public.admins (user_id, email) select id, email from auth.users where email = 'you@company.com';
