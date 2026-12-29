-- Prime HR: leave type. Sick leave (Labour Law Art. 69) is recorded paid and never uses the annual balance. Safe to re-run.
alter table public.leave_records add column if not exists leave_type text not null default 'annual';
alter table public.leave_records drop constraint if exists leave_records_leave_type_check;
alter table public.leave_records add constraint leave_records_leave_type_check check (leave_type in ('annual','sick'));
