-- PONG+ : extra Supabase fixes applied by hand AFTER admin_setup.sql and recovery_setup.sql.
-- Run in the Supabase SQL editor (safe to re-run). NO passwords or keys belong in this file.

-- 1) Every auth user needs a profiles row, otherwise saving silently does nothing.
insert into public.profiles (id, username, stats, achievements)
select id,
       case when lower(split_part(email,'@',1)) = '1st_acc_jacob_lee' then '1st_Acc_Jacob_Lee' else split_part(email,'@',1) end,
       '{}'::jsonb, '[]'::jsonb
from auth.users
on conflict (id) do nothing;

-- 2) Logged-in users must be allowed to READ their own admin rows (row-level security limits it to their own row).
grant select on public.admin_flags, public.admin_gifts to authenticated;

-- 3) The one owner account.
insert into public.admin_flags(user_id, role)
select id, 'owner' from public.profiles where lower(username) = lower('1st_Acc_Jacob_Lee')
on conflict (user_id) do update set role = 'owner';

-- Check:  select p.username, f.role from public.admin_flags f join public.profiles p on p.id = f.user_id;
