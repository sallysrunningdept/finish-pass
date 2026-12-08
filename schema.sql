create table if not exists public.fp_races (
  id uuid primary key default gen_random_uuid(),
  race_code text not null unique,
  name text not null,
  race_date date not null,
  start_at timestamptz not null,
  cutoff_minutes int,
  organizer_passcode text not null,
  public_token text not null unique,
  finished_at timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists public.fp_categories (
  id uuid primary key default gen_random_uuid(),
  race_id uuid not null references public.fp_races(id) on delete cascade,
  label text not null,
  gender text check (gender in ('male','female')),
  min_age int,
  max_age int,
  include_in_overall boolean not null default true,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  unique (race_id, label, gender)
);
create table if not exists public.fp_runners (
  id uuid primary key default gen_random_uuid(),
  race_id uuid not null references public.fp_races(id) on delete cascade,
  bib text not null,
  name text not null,
  gender text not null default 'male' check (gender in ('male','female')),
  age int,
  team text,
  status text not null default 'entered' check (status in ('entered','dns','dnf')),
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  unique (race_id, bib)
);
create table if not exists public.fp_finishes (
  id uuid primary key default gen_random_uuid(),
  race_id uuid not null references public.fp_races(id) on delete cascade,
  runner_id uuid not null references public.fp_runners(id) on delete cascade,
  finished_at timestamptz not null default now(),
  source text not null default 'timer' check (source in ('timer','manual','edited')),
  is_over_cutoff boolean not null default false,
  cancelled_at timestamptz,
  edited_at timestamptz,
  note text,
  created_at timestamptz not null default now()
);
create unique index if not exists fp_finishes_one_active_per_runner on public.fp_finishes (runner_id) where cancelled_at is null;
create index if not exists fp_finishes_race_idx on public.fp_finishes (race_id, finished_at);
create index if not exists fp_runners_race_idx on public.fp_runners (race_id, bib);
alter table public.fp_races enable row level security;
alter table public.fp_categories enable row level security;
alter table public.fp_runners enable row level security;
alter table public.fp_finishes enable row level security;
drop policy if exists fp_all on public.fp_races;
drop policy if exists fp_all on public.fp_categories;
drop policy if exists fp_all on public.fp_runners;
drop policy if exists fp_all on public.fp_finishes;
create policy fp_all on public.fp_races for all to anon, authenticated using (true) with check (true);
create policy fp_all on public.fp_categories for all to anon, authenticated using (true) with check (true);
create policy fp_all on public.fp_runners for all to anon, authenticated using (true) with check (true);
create policy fp_all on public.fp_finishes for all to anon, authenticated using (true) with check (true);
alter publication supabase_realtime add table public.fp_finishes;
alter publication supabase_realtime add table public.fp_runners;

-- 2026-12-06 migration: runner display order for admin screen
alter table public.fp_runners add column if not exists sort_order int not null default 0;

-- 2026-12-06 migration: courses (e.g. Long / Middle). Bib numbers are unique across courses;
-- each runner belongs to at most one course. Results are grouped per course.
create table if not exists public.fp_courses (
  id uuid primary key default gen_random_uuid(),
  race_id uuid not null references public.fp_races(id) on delete cascade,
  label text not null,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  unique (race_id, label)
);
alter table public.fp_runners add column if not exists course_id uuid references public.fp_courses(id) on delete set null;
create index if not exists fp_runners_course_idx on public.fp_runners (race_id, course_id);
alter table public.fp_courses enable row level security;
drop policy if exists fp_all on public.fp_courses;
create policy fp_all on public.fp_courses for all to anon, authenticated using (true) with check (true);
alter publication supabase_realtime add table public.fp_courses;
