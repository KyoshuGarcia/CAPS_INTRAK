-- Integration checks for a DISPOSABLE local/staging Supabase project.
-- Run with `supabase test db` after applying migrations. Transaction rolls back.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(8);

insert into auth.users(id, email, email_confirmed_at, raw_user_meta_data)
values
 ('10000000-0000-0000-0000-000000000001', 'student@test.invalid', now(), '{"role":"administrator"}'),
 ('10000000-0000-0000-0000-000000000002', 'admin@test.invalid', now(), '{}'),
 ('10000000-0000-0000-0000-000000000003', 'unverified@test.invalid', null, '{}');
update public.account_profiles set role='administrator' where id='10000000-0000-0000-0000-000000000002';

select is((select role from public.account_profiles where id='10000000-0000-0000-0000-000000000001'), 'student', 'Signup metadata cannot grant admin');
select ok(not has_table_privilege('anon', 'public.account_profiles', 'SELECT'), 'Anonymous reads denied');
select ok(not has_table_privilege('authenticated', 'public.account_profiles', 'UPDATE'), 'Client role changes denied');
select ok(not has_table_privilege('authenticated', 'public.account_profiles', 'INSERT'), 'Client profile injection denied');

set local role authenticated;
select set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000001', true);
select is((select count(*) from public.account_profiles), 1::bigint, 'Student sees only own profile');
select set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000002', true);
select ok((select count(*) from public.account_profiles) >= 3, 'Admin can read accounts');
select set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000003', true);
select is((select count(*) from public.account_profiles), 0::bigint, 'Unverified users denied');
reset role;
update public.account_profiles set is_active=false where id='10000000-0000-0000-0000-000000000001';
set local role authenticated;
select set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000001', true);
select is((select count(*) from public.account_profiles), 0::bigint, 'Disabled users denied');
reset role;
select * from finish();
rollback;
