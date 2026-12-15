-- Prime HR: fingerprint attendance (optional, separate from payroll) + hourly part-time staff.
-- attendance_config: one row per company (shift settings + device-ID → person mapping).
-- attendance_months: punches imported from the fingerprint device, one row per company per month.
-- part_timers: hourly workers who are not on the employee register. Safe to re-run.

create table if not exists public.attendance_config (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  config jsonb not null default '{}'::jsonb check (pg_column_size(config) < 200000),
  updated_at timestamptz not null default now()
);

create table if not exists public.attendance_months (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  month text not null check (month ~ '^[0-9]{4}-[0-9]{2}$'),
  punches jsonb not null default '{}'::jsonb check (pg_column_size(punches) < 3000000),
  file_name text check (char_length(file_name) <= 200),
  imported_at timestamptz not null default now(),
  unique (user_id, month)
);

create table if not exists public.part_timers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 120),
  bio_id text check (char_length(bio_id) <= 40),
  hourly_rate numeric(10,3) not null default 0 check (hourly_rate >= 0 and hourly_rate < 1000),
  phone text check (char_length(phone) <= 30),
  iban text check (char_length(iban) <= 40),
  notes text check (char_length(notes) <= 300),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists part_timers_user_idx on public.part_timers(user_id);

do $$
declare tbl text;
begin
  foreach tbl in array array['attendance_config','attendance_months','part_timers'] loop
    execute format('alter table public.%I enable row level security', tbl);
    execute format('drop policy if exists isolated_by_user on public.%I', tbl);
    execute format('create policy isolated_by_user on public.%I for all to authenticated
      using (user_id = (select auth.uid()) and (select public.is_active_subscriber()))
      with check (user_id = (select auth.uid()) and (select public.is_active_subscriber()))', tbl);
    execute format('revoke all on public.%I from anon', tbl);
    execute format('revoke truncate, references, trigger on public.%I from authenticated', tbl);
  end loop;
end $$;
