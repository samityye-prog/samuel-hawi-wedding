-- Run this in Supabase SQL Editor after creating your project.
-- This design allows public visitors to INSERT wishes, but not read them.
-- Only accounts you manually create for Samuel and Hawi should be able to sign in.

create table if not exists public.wedding_wishes (
  id bigint generated always as identity primary key,
  guest_name text not null check (char_length(trim(guest_name)) between 1 and 80),
  message text not null check (char_length(trim(message)) between 1 and 1000),
  created_at timestamptz not null default now()
);

alter table public.wedding_wishes enable row level security;

-- Remove broad defaults, then grant only what each role needs.
revoke all on table public.wedding_wishes from anon, authenticated;
grant insert on table public.wedding_wishes to anon;
grant select, delete on table public.wedding_wishes to authenticated;
grant usage, select on sequence public.wedding_wishes_id_seq to anon;

drop policy if exists "Visitors can submit a wish" on public.wedding_wishes;
create policy "Visitors can submit a wish"
on public.wedding_wishes
for insert
to anon
with check (
  char_length(trim(guest_name)) between 1 and 80
  and char_length(trim(message)) between 1 and 1000
);

drop policy if exists "Signed-in couple can read wishes" on public.wedding_wishes;
create policy "Signed-in couple can read wishes"
on public.wedding_wishes
for select
to authenticated
using (true);

drop policy if exists "Signed-in couple can delete wishes" on public.wedding_wishes;
create policy "Signed-in couple can delete wishes"
on public.wedding_wishes
for delete
to authenticated
using (true);
