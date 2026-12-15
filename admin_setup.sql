-- ════════════════════════════════════════════════════════════════
--  PONG+ ADMIN SYSTEM — run this ONCE in Supabase → SQL Editor
--  1. The owner account is already set to 1st_Acc_Jacob_Lee (last statement). Nobody else is admin.
--  2. Click RUN. (Safe to re-run.)
--  Roles: owner (you) · co_admin (can gift/ban normal players, cannot promote) · user
--  All changes to other accounts go through the functions below, which check the
--  caller's role ON THE SERVER — editing the website code can't fake admin rights.
-- ════════════════════════════════════════════════════════════════

create table if not exists public.admin_flags (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  role       text not null default 'user' check (role in ('user','co_admin','owner')),
  banned     boolean not null default false,
  ban_reason text,
  features   text[] not null default '{}',
  updated_by uuid,
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_gifts (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users(id) on delete cascade,
  coins      int  not null default 0,
  xp         int  not null default 0,
  card       text,
  note       text,
  from_admin uuid,
  claimed    boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.admin_flags enable row level security;
alter table public.admin_gifts enable row level security;

-- Players may only READ their own rows. There are no insert/update/delete policies,
-- so every change has to go through the SECURITY DEFINER functions below.
drop policy if exists "own flags" on public.admin_flags;
create policy "own flags" on public.admin_flags for select using (auth.uid() = user_id);
drop policy if exists "own gifts" on public.admin_gifts;
create policy "own gifts" on public.admin_gifts for select using (auth.uid() = user_id);

create or replace function public._role(uid uuid) returns text
language sql security definer stable set search_path = public as $$
  select coalesce((select role from public.admin_flags where user_id = uid), 'user')
$$;

create or replace function public._require_admin() returns text
language plpgsql security definer set search_path = public as $$
declare r text := public._role(auth.uid());
begin
  if r not in ('owner','co_admin') then raise exception 'not allowed'; end if;
  return r;
end $$;

-- Search players by username prefix (empty string = everyone, max 25)
create or replace function public.admin_find(q text)
returns table(user_id uuid, username text, role text, banned boolean, features text[])
language plpgsql security definer set search_path = public as $$
begin
  perform public._require_admin();
  return query
    select p.id, p.username, coalesce(f.role,'user'), coalesce(f.banned,false), coalesce(f.features,'{}')
    from public.profiles p left join public.admin_flags f on f.user_id = p.id
    where p.username ilike (replace(replace(q,'%',''),'_','\_') || '%')
    order by p.username limit 25;
end $$;

-- Everyone with a role, a ban or special features
create or replace function public.admin_list()
returns table(user_id uuid, username text, role text, banned boolean, features text[])
language plpgsql security definer set search_path = public as $$
begin
  perform public._require_admin();
  return query
    select f.user_id, p.username, f.role, f.banned, f.features
    from public.admin_flags f left join public.profiles p on p.id = f.user_id
    where f.role <> 'user' or f.banned or array_length(f.features,1) > 0
    order by f.role, p.username;
end $$;

-- Owner only: make someone co_admin / demote to user
create or replace function public.admin_set_role(target uuid, new_role text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if public._role(auth.uid()) <> 'owner' then raise exception 'owner only'; end if;
  if new_role not in ('user','co_admin') then raise exception 'bad role'; end if;
  if target = auth.uid() then raise exception 'cannot change your own role'; end if;
  insert into public.admin_flags(user_id, role, updated_by) values (target, new_role, auth.uid())
  on conflict (user_id) do update set role = excluded.role, updated_by = auth.uid(), updated_at = now();
end $$;

-- Owner + co_admin: ban / unban (co_admins cannot touch other staff)
create or replace function public.admin_set_ban(target uuid, b boolean, reason text) returns void
language plpgsql security definer set search_path = public as $$
declare me text := public._require_admin();
begin
  if target = auth.uid() then raise exception 'cannot ban yourself'; end if;
  if public._role(target) in ('owner','co_admin') and me <> 'owner' then raise exception 'cannot ban staff'; end if;
  if public._role(target) = 'owner' then raise exception 'cannot ban the owner'; end if;
  insert into public.admin_flags(user_id, banned, ban_reason, updated_by) values (target, b, case when b then reason else null end, auth.uid())
  on conflict (user_id) do update set banned = excluded.banned, ban_reason = excluded.ban_reason, updated_by = auth.uid(), updated_at = now();
end $$;

-- Special features per account, e.g. {'tuning'} lets a normal player open the dev tuning board
create or replace function public.admin_set_features(target uuid, feats text[]) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform public._require_admin();
  insert into public.admin_flags(user_id, features, updated_by) values (target, feats, auth.uid())
  on conflict (user_id) do update set features = excluded.features, updated_by = auth.uid(), updated_at = now();
end $$;

-- Gift coins / XP / a card. Co-admins are capped (5,000 coins, 5,000 XP per gift).
create or replace function public.admin_gift(target uuid, g_coins int, g_xp int, g_card text, g_note text) returns void
language plpgsql security definer set search_path = public as $$
declare me text := public._require_admin();
begin
  if g_coins < 0 or g_xp < 0 then raise exception 'negative gift'; end if;
  if me <> 'owner' and (g_coins > 5000 or g_xp > 5000) then raise exception 'co-admin gift limit is 5000'; end if;
  insert into public.admin_gifts(user_id, coins, xp, card, note, from_admin)
  values (target, g_coins, g_xp, nullif(g_card,''), left(coalesce(g_note,''),120), auth.uid());
end $$;

-- A player collects one of their own pending gifts (atomic: can never be claimed twice)
create or replace function public.claim_gift(gid uuid)
returns table(id uuid, coins int, xp int, card text, note text)
language plpgsql security definer set search_path = public as $$
begin
  return query
    update public.admin_gifts g set claimed = true
    where g.id = gid and g.user_id = auth.uid() and not g.claimed
    returning g.id, g.coins, g.xp, g.card, g.note;
end $$;

grant execute on function public.admin_find(text), public.admin_list(),
  public.admin_set_role(uuid,text), public.admin_set_ban(uuid,boolean,text),
  public.admin_set_features(uuid,text[]), public.admin_gift(uuid,int,int,text,text),
  public.claim_gift(uuid) to authenticated;

-- ► FINAL STEP: makes the account 1st_Acc_Jacob_Lee the ONLY owner/admin
insert into public.admin_flags(user_id, role)
select id, 'owner' from public.profiles where lower(username) = lower('1st_Acc_Jacob_Lee')
on conflict (user_id) do update set role = 'owner';
