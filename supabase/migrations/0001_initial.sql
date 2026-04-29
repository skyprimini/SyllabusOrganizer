-- =====================================================================
-- Syllabus Organizer — initial schema (Phase 1)
--
-- Tables  : profiles, classes, assignments, important_dates, syllabus_files
-- Enums   : assignment_type, important_date_type
-- Storage : `syllabi` bucket (Phase 2 — created here so policies are atomic)
-- Auth    : trigger that auto-creates a profiles row on user signup
-- RLS     : every public table is owner-scoped (auth.uid() = user_id, or
--           the equivalent join through classes for child tables).
--
-- Run this in Supabase Studio → SQL Editor (one-shot) or via the
-- Supabase CLI: `supabase db push`.
-- =====================================================================

-- Required for gen_random_uuid()
create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------
do $$ begin
  create type public.assignment_type as enum
    ('homework', 'quiz', 'exam', 'project', 'reading', 'other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.important_date_type as enum
    ('exam', 'no_class', 'holiday', 'deadline', 'other');
exception when duplicate_object then null; end $$;

-- ---------------------------------------------------------------------
-- profiles  (1-1 with auth.users)
-- ---------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  school text,
  current_semester text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Trigger: when a row is inserted into auth.users, insert a matching
-- (empty) profile row. The onboarding screen fills in the details.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id) values (new.id)
    on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Bookkeeping: keep updated_at fresh on profile updates
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_touch_updated_at on public.profiles;
create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function public.touch_updated_at();

-- ---------------------------------------------------------------------
-- classes
-- ---------------------------------------------------------------------
create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  code text not null,
  instructor text,
  -- 7-character hex string, e.g. '#0ea5e9'. Validated again in app code.
  color text not null check (color ~ '^#[0-9a-fA-F]{6}$'),
  semester text not null,
  -- Compact day-mask string, e.g. 'MWF' or 'TR'. Optional / freeform.
  meeting_days text,
  -- Freeform 'TR 10:00–11:15' style. Optional.
  meeting_time text,
  location text,
  created_at timestamptz not null default now()
);

create index if not exists classes_user_id_idx on public.classes (user_id);
create index if not exists classes_user_semester_idx
  on public.classes (user_id, semester);

-- ---------------------------------------------------------------------
-- assignments
-- ---------------------------------------------------------------------
create table if not exists public.assignments (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  title text not null,
  description text,
  due_date date not null,
  due_time time,
  type public.assignment_type not null default 'homework',
  -- Percent of grade, 0–100. Nullable for ungraded work.
  weight numeric(5,2) check (weight is null or (weight >= 0 and weight <= 100)),
  completed boolean not null default false,
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists assignments_class_id_idx on public.assignments (class_id);
create index if not exists assignments_due_date_idx on public.assignments (due_date);
create index if not exists assignments_class_completed_idx
  on public.assignments (class_id, completed);

-- ---------------------------------------------------------------------
-- important_dates
-- ---------------------------------------------------------------------
create table if not exists public.important_dates (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  title text not null,
  date date not null,
  type public.important_date_type not null default 'other',
  notes text,
  created_at timestamptz not null default now()
);

create index if not exists important_dates_class_id_idx
  on public.important_dates (class_id);
create index if not exists important_dates_date_idx
  on public.important_dates (date);

-- ---------------------------------------------------------------------
-- syllabus_files  (Phase 2 — schema seeded now)
-- ---------------------------------------------------------------------
create table if not exists public.syllabus_files (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  -- Matches the object key in storage.objects (bucket: 'syllabi').
  file_path text not null,
  uploaded_at timestamptz not null default now(),
  parsed_at timestamptz
);

create index if not exists syllabus_files_class_id_idx
  on public.syllabus_files (class_id);

-- ---------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------
alter table public.profiles         enable row level security;
alter table public.classes          enable row level security;
alter table public.assignments      enable row level security;
alter table public.important_dates  enable row level security;
alter table public.syllabus_files   enable row level security;

-- profiles ----------------------------------------------------------
drop policy if exists "profiles_select_self" on public.profiles;
create policy "profiles_select_self"
  on public.profiles for select
  using (auth.uid() = id);

drop policy if exists "profiles_insert_self" on public.profiles;
create policy "profiles_insert_self"
  on public.profiles for insert
  with check (auth.uid() = id);

drop policy if exists "profiles_update_self" on public.profiles;
create policy "profiles_update_self"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "profiles_delete_self" on public.profiles;
create policy "profiles_delete_self"
  on public.profiles for delete
  using (auth.uid() = id);

-- classes -----------------------------------------------------------
drop policy if exists "classes_select_own" on public.classes;
create policy "classes_select_own"
  on public.classes for select
  using (auth.uid() = user_id);

drop policy if exists "classes_insert_own" on public.classes;
create policy "classes_insert_own"
  on public.classes for insert
  with check (auth.uid() = user_id);

drop policy if exists "classes_update_own" on public.classes;
create policy "classes_update_own"
  on public.classes for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "classes_delete_own" on public.classes;
create policy "classes_delete_own"
  on public.classes for delete
  using (auth.uid() = user_id);

-- Helper: child tables grant access only when the parent class
-- belongs to the current user. Repeated as inline EXISTS for clarity.

-- assignments -------------------------------------------------------
drop policy if exists "assignments_select_via_class" on public.assignments;
create policy "assignments_select_via_class"
  on public.assignments for select
  using (exists (
    select 1 from public.classes c
     where c.id = assignments.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "assignments_insert_via_class" on public.assignments;
create policy "assignments_insert_via_class"
  on public.assignments for insert
  with check (exists (
    select 1 from public.classes c
     where c.id = assignments.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "assignments_update_via_class" on public.assignments;
create policy "assignments_update_via_class"
  on public.assignments for update
  using (exists (
    select 1 from public.classes c
     where c.id = assignments.class_id and c.user_id = auth.uid()
  ))
  with check (exists (
    select 1 from public.classes c
     where c.id = assignments.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "assignments_delete_via_class" on public.assignments;
create policy "assignments_delete_via_class"
  on public.assignments for delete
  using (exists (
    select 1 from public.classes c
     where c.id = assignments.class_id and c.user_id = auth.uid()
  ));

-- important_dates ---------------------------------------------------
drop policy if exists "important_dates_select_via_class" on public.important_dates;
create policy "important_dates_select_via_class"
  on public.important_dates for select
  using (exists (
    select 1 from public.classes c
     where c.id = important_dates.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "important_dates_insert_via_class" on public.important_dates;
create policy "important_dates_insert_via_class"
  on public.important_dates for insert
  with check (exists (
    select 1 from public.classes c
     where c.id = important_dates.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "important_dates_update_via_class" on public.important_dates;
create policy "important_dates_update_via_class"
  on public.important_dates for update
  using (exists (
    select 1 from public.classes c
     where c.id = important_dates.class_id and c.user_id = auth.uid()
  ))
  with check (exists (
    select 1 from public.classes c
     where c.id = important_dates.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "important_dates_delete_via_class" on public.important_dates;
create policy "important_dates_delete_via_class"
  on public.important_dates for delete
  using (exists (
    select 1 from public.classes c
     where c.id = important_dates.class_id and c.user_id = auth.uid()
  ));

-- syllabus_files ----------------------------------------------------
drop policy if exists "syllabus_files_select_via_class" on public.syllabus_files;
create policy "syllabus_files_select_via_class"
  on public.syllabus_files for select
  using (exists (
    select 1 from public.classes c
     where c.id = syllabus_files.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "syllabus_files_insert_via_class" on public.syllabus_files;
create policy "syllabus_files_insert_via_class"
  on public.syllabus_files for insert
  with check (exists (
    select 1 from public.classes c
     where c.id = syllabus_files.class_id and c.user_id = auth.uid()
  ));

drop policy if exists "syllabus_files_delete_via_class" on public.syllabus_files;
create policy "syllabus_files_delete_via_class"
  on public.syllabus_files for delete
  using (exists (
    select 1 from public.classes c
     where c.id = syllabus_files.class_id and c.user_id = auth.uid()
  ));

-- ---------------------------------------------------------------------
-- Storage bucket: 'syllabi' (Phase 2)
--
-- Object keys must be of the form `<user_id>/<class_id>/<filename>`.
-- The policies below enforce that the leading folder == auth.uid() so
-- a user can only read/write objects inside their own folder.
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('syllabi', 'syllabi', false)
on conflict (id) do nothing;

drop policy if exists "syllabi_owner_select" on storage.objects;
create policy "syllabi_owner_select"
  on storage.objects for select
  using (
    bucket_id = 'syllabi'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "syllabi_owner_insert" on storage.objects;
create policy "syllabi_owner_insert"
  on storage.objects for insert
  with check (
    bucket_id = 'syllabi'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "syllabi_owner_update" on storage.objects;
create policy "syllabi_owner_update"
  on storage.objects for update
  using (
    bucket_id = 'syllabi'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "syllabi_owner_delete" on storage.objects;
create policy "syllabi_owner_delete"
  on storage.objects for delete
  using (
    bucket_id = 'syllabi'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
