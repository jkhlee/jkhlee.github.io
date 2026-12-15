-- ════════════════════════════════════════════════════════════════
--  PONG+ PASSWORD RECOVERY — run ONCE in Supabase → SQL Editor (safe to re-run)
--  Accounts use made-up emails (name@pongplus.gg), so e-mail resets can't work.
--  Instead each player gets a secret RECOVERY CODE. "Forgot password?" on the login
--  screen + the code lets them set a new password. Codes are stored hashed (bcrypt),
--  wrong guesses are limited (5 tries, then a 15-minute lock).
-- ════════════════════════════════════════════════════════════════
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.recovery (
  user_id      uuid primary key references auth.users(id) on delete cascade,
  code_hash    text not null,
  fails        int  not null default 0,
  locked_until timestamptz
);
alter table public.recovery enable row level security;   -- no policies: nobody can read it directly

-- Logged-in player creates / replaces their own recovery code
create or replace function public.set_recovery_code(code text) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare c text := upper(regexp_replace(code, '[^A-Za-z0-9]', '', 'g'));
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  if length(c) < 12 then raise exception 'code too short'; end if;
  insert into public.recovery(user_id, code_hash, fails, locked_until)
  values (auth.uid(), extensions.crypt(c, extensions.gen_salt('bf')), 0, null)
  on conflict (user_id) do update set code_hash = excluded.code_hash, fails = 0, locked_until = null;
end $$;

-- Anyone (not signed in) can try to recover an account with its code
create or replace function public.recover_password(uname text, code text, newpw text) returns boolean
language plpgsql security definer set search_path = public, extensions, auth as $$
declare uid uuid; r public.recovery%rowtype; c text := upper(regexp_replace(code, '[^A-Za-z0-9]', '', 'g'));
begin
  if length(newpw) < 4 then raise exception 'password too short'; end if;
  select id into uid from public.profiles where lower(username) = lower(uname);
  if uid is null then return false; end if;
  select * into r from public.recovery where user_id = uid;
  if not found then return false; end if;
  if r.locked_until is not null and r.locked_until > now() then raise exception 'too many tries - wait 15 minutes'; end if;
  if extensions.crypt(c, r.code_hash) = r.code_hash then
    update auth.users set encrypted_password = extensions.crypt(newpw, extensions.gen_salt('bf')), updated_at = now() where id = uid;
    update public.recovery set fails = 0, locked_until = null where user_id = uid;
    return true;
  end if;
  update public.recovery set fails = fails + 1,
    locked_until = case when fails + 1 >= 5 then now() + interval '15 minutes' else null end,
    fails = case when fails + 1 >= 5 then 0 else fails + 1 end
  where user_id = uid;
  return false;
end $$;

-- Owner only (needs admin_setup.sql): set a new password for any player
create or replace function public.admin_reset_password(target uuid, newpw text) returns void
language plpgsql security definer set search_path = public, extensions, auth as $$
begin
  if public._role(auth.uid()) <> 'owner' then raise exception 'owner only'; end if;
  if length(newpw) < 4 then raise exception 'password too short'; end if;
  update auth.users set encrypted_password = extensions.crypt(newpw, extensions.gen_salt('bf')), updated_at = now() where id = target;
end $$;

-- Does the signed-in player already have a code? (the game asks once if not)
create or replace function public.has_recovery() returns boolean
language sql security definer stable set search_path = public as $$
  select exists(select 1 from public.recovery where user_id = auth.uid())
$$;
grant execute on function public.has_recovery() to authenticated;
grant execute on function public.set_recovery_code(text) to authenticated;
grant execute on function public.recover_password(text, text, text) to anon, authenticated;
grant execute on function public.admin_reset_password(uuid, text) to authenticated;

-- ► GET BACK INTO YOUR OWN ACCOUNT RIGHT NOW (edit the two values, then run just this line):
-- update auth.users set encrypted_password = extensions.crypt('YOUR_NEW_PASSWORD', extensions.gen_salt('bf')), updated_at = now() where email = 'your_username_in_lowercase@pongplus.gg';
