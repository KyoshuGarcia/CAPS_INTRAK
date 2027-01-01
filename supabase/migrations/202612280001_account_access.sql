-- Run in the linked Supabase project before enabling app registration.
begin;

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table public.account_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  student_id text not null default '',
  program text not null default '',
  section text not null default '',
  role text not null default 'student'
    check (role in ('student', 'administrator', 'supervisor', 'faculty')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.account_profiles enable row level security;
revoke all on public.account_profiles from public, anon, authenticated;
grant select on public.account_profiles to authenticated;

-- Server-only provisioning: user-supplied role/is_active metadata is ignored.
create function private.create_account_profile()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.account_profiles(id, full_name, student_id, program, section, role, is_active)
  values (new.id,
    left(coalesce(new.raw_user_meta_data ->> 'full_name', ''), 160),
    left(coalesce(new.raw_user_meta_data ->> 'student_id', ''), 80),
    left(coalesce(new.raw_user_meta_data ->> 'program', ''), 80),
    left(coalesce(new.raw_user_meta_data ->> 'section', ''), 80),
    'student', true);
  return new;
end;
$$;
revoke all on function private.create_account_profile() from public, anon, authenticated;
create trigger intrak_create_account_profile after insert on auth.users
for each row execute function private.create_account_profile();

-- Existing auth users receive no special privilege during migration.
insert into public.account_profiles(id, full_name)
select id, left(coalesce(raw_user_meta_data ->> 'full_name', ''), 160) from auth.users
on conflict (id) do nothing;

-- Do not trust client-editable metadata or a caller-supplied user ID.
create function private.current_account_role()
returns text language sql stable security definer set search_path = '' as $$
  select p.role from public.account_profiles p
  join auth.users u on u.id = p.id
  where p.id = (select auth.uid()) and p.is_active
    and u.email_confirmed_at is not null
    and (u.banned_until is null or u.banned_until <= now());
$$;
revoke all on function private.current_account_role() from public, anon, authenticated;
grant usage on schema private to authenticated;
grant execute on function private.current_account_role() to authenticated;

create policy "Verified active users read own profile; admins read profiles"
on public.account_profiles for select to authenticated
using (
  (select private.current_account_role()) is not null
  and (id = (select auth.uid()) or (select private.current_account_role()) = 'administrator')
);

-- There are deliberately no client INSERT, UPDATE, or DELETE grants/policies.
-- Provision staff/admin roles only from a trusted server or Dashboard SQL editor.
commit;
