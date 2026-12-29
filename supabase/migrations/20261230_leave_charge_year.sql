-- Prime HR: which entitlement year an annual leave is charged to (yearly-reset policy). NULL = the year the leave starts in. Safe to re-run.
alter table public.leave_records add column if not exists charge_year smallint;
alter table public.leave_records drop constraint if exists leave_records_charge_year_check;
alter table public.leave_records add constraint leave_records_charge_year_check check (charge_year is null or charge_year between 2000 and 2100);
