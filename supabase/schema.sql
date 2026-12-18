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

-- 임상 실증 사용성 설문 (SUS)
create table public.sus(
  id bigint generated always as identity primary key,
  app text not null check (app in ('shoulder','elbow','wrist','neck','thx','lbp','sij','hip','knee','ankle')),
  created_at timestamptz not null default now(),
  code text check (char_length(code) <= 40),
  years numeric check (years >= 0 and years <= 60),
  setting text check (char_length(setting) <= 40),
  n_pts int check (n_pts >= 0 and n_pts <= 10000),
  items int[] not null check (array_length(items,1) = 10),
  score numeric not null check (score >= 0 and score <= 100),
  useful int check (useful between 1 and 5),
  good text check (char_length(good) <= 2000),
  improve text check (char_length(improve) <= 2000)
);
alter table public.sus enable row level security;
create policy "sus insert anyone" on public.sus for insert to anon, authenticated with check (true);
create policy "sus read admin" on public.sus for select to authenticated using ((select public.is_admin()));
revoke update, delete on public.sus from anon, authenticated;

-- 2026-12-18: 치료사용으로 전환 — 저장본(subs)과 프로필은 본인만 읽고 쓸 수 있음 (관리자 열람 제거)
drop policy if exists "subs read own or admin" on public.subs;
drop policy if exists "subs update own or admin" on public.subs;
drop policy if exists "subs delete own or admin" on public.subs;
create policy "subs read own" on public.subs for select to authenticated using (user_id = (select auth.uid()));
create policy "subs update own" on public.subs for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "subs delete own" on public.subs for delete to authenticated using (user_id = (select auth.uid()));
drop policy if exists "profiles read own or admin" on public.profiles;
create policy "profiles read own" on public.profiles for select to authenticated using (id = (select auth.uid()));
