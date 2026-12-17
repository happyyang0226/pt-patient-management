-- pt-patient-management Supabase 스키마 (서울 리전 프로젝트 nlnyfyybyatoevtzippv에 적용됨)
create table public.admins(email text primary key);
alter table public.admins enable row level security;
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists(select 1 from public.admins a where lower(a.email) = lower(coalesce(auth.jwt()->>'email',''))) $$;
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

create table public.profiles(
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text check (char_length(display_name) <= 60),
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
create policy "profiles read own or admin" on public.profiles for select to authenticated using (id = (select auth.uid()) or (select public.is_admin()));
create policy "profiles insert own" on public.profiles for insert to authenticated with check (id = (select auth.uid()));
create policy "profiles update own" on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

create table public.subs(
  app text not null check (app in ('shoulder','elbow','wrist','neck','thx','lbp','sij','hip','knee','ankle')),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (app, user_id)
);
alter table public.subs enable row level security;
create policy "subs read own or admin" on public.subs for select to authenticated using (user_id = (select auth.uid()) or (select public.is_admin()));
create policy "subs insert own" on public.subs for insert to authenticated with check (user_id = (select auth.uid()));
create policy "subs update own or admin" on public.subs for update to authenticated using (user_id = (select auth.uid()) or (select public.is_admin())) with check (user_id = (select auth.uid()) or (select public.is_admin()));
create policy "subs delete own or admin" on public.subs for delete to authenticated using (user_id = (select auth.uid()) or (select public.is_admin()));
create index subs_user_idx on public.subs(user_id);

-- 교수 계정 등록 (가입한 이메일로 바꿔 실행)
-- insert into public.admins(email) values ('교수님@이메일');
