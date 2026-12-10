-- Aama Care employer portal: Phase 1
-- Run this once in Supabase > SQL Editor (project qzcherrtnklpjgedwmmn).
-- Safe to re-run: uses "if not exists" and "create or replace" where possible.

-- 1. Profiles (one per sign-in). Role is set only by an admin.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'employer' check (role in ('employer','admin')),
  created_at timestamptz not null default now()
);

-- If a "profiles" table already existed (for example from a Supabase starter), add what we need and
-- remove any old policies on it, so nobody can read other people's emails or roles.
alter table public.profiles add column if not exists email text;
alter table public.profiles add column if not exists role text not null default 'employer';
alter table public.profiles add column if not exists created_at timestamptz not null default now();
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'profiles_role_check' and conrelid = 'public.profiles'::regclass) then
    alter table public.profiles add constraint profiles_role_check check (role in ('employer','admin'));
  end if;
end $$;
do $$ declare p record; begin
  for p in select policyname from pg_policies where schemaname = 'public' and tablename = 'profiles' loop
    execute format('drop policy %I on public.profiles', p.policyname);
  end loop;
end $$;

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email) values (new.id, new.email) on conflict (id) do nothing;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- backfill anyone who signed in before this script ran
insert into public.profiles (id, email) select id, email from auth.users on conflict (id) do nothing;

create or replace function public.is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

-- 2. Organisations (employers)
create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references auth.users(id) on delete cascade,
  name text not null,
  country text not null,
  city text,
  website text,
  registration_no text,
  contact_name text,
  contact_phone text,
  about text,
  documents text[] not null default '{}',
  status text not null default 'pending' check (status in ('pending','verified','changes_requested','rejected')),
  admin_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Vacancies
create table if not exists public.vacancies (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  created_by uuid not null references auth.users(id),
  status text not null default 'draft' check (status in ('draft','pending_review','changes_requested','approved','rejected','closed')),
  visibility text not null default 'private' check (visibility in ('private','public')),
  requested_visibility text not null default 'private' check (requested_visibility in ('private','public')),
  title text not null default '',
  type text not null default 'worker' check (type in ('worker','internship','traineeship')),
  country text,
  city text,
  openings int check (openings is null or openings > 0),
  start_date date,
  deadline date,
  contract_months int,
  description text,
  responsibilities text,
  schedule text,
  skills text,
  min_experience_years int,
  education text,
  languages jsonb not null default '[]',
  salary_min numeric,
  salary_max numeric,
  currency text,
  salary_period text,
  accommodation text,
  food text,
  transport text,
  ticket_paid_by text,
  visa_paid_by text,
  no_fee_declaration boolean not null default false,
  hiring_route text not null default 'unsure' check (hiring_route in ('aama','fast','unsure')),
  admin_note text,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists vacancies_org_idx on public.vacancies(org_id);
create index if not exists vacancies_status_idx on public.vacancies(status);

-- 4. Audit log
create table if not exists public.audit_log (
  id bigint generated always as identity primary key,
  actor uuid,
  entity text not null,
  entity_id uuid not null,
  action text not null,
  note text,
  created_at timestamptz not null default now()
);

-- 5. Guards: employers can never approve, verify, publish or edit review notes.
create or replace function public.guard_org() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.updated_at := now();
  if public.is_admin() then return new; end if;
  if tg_op = 'INSERT' then
    new.status := 'pending'; new.admin_note := null; new.owner_id := auth.uid();
  else
    new.status := case when old.status = 'changes_requested' then 'pending' else old.status end;
    new.admin_note := old.admin_note;
    new.owner_id := old.owner_id;
  end if;
  return new;
end $$;
drop trigger if exists guard_org_trg on public.organizations;
create trigger guard_org_trg before insert or update on public.organizations
  for each row execute function public.guard_org();

create or replace function public.guard_vacancy() returns trigger
language plpgsql security definer set search_path = public as $$
declare org_status text;
begin
  new.updated_at := now();
  if public.is_admin() then
    if new.status = 'approved' and (tg_op = 'INSERT' or old.status <> 'approved') then new.published_at := now(); end if;
    return new;
  end if;
  new.created_by := coalesce(case when tg_op = 'UPDATE' then old.created_by end, auth.uid());
  if tg_op = 'INSERT' then
    if new.status not in ('draft','pending_review') then new.status := 'draft'; end if;
    new.visibility := 'private'; new.admin_note := null; new.published_at := null;
  else
    new.visibility := old.visibility; new.admin_note := old.admin_note; new.published_at := old.published_at;
    if old.status in ('draft','changes_requested') then
      if new.status not in ('draft','pending_review') then
        new.status := case when old.status = 'changes_requested' then 'changes_requested' else 'draft' end;
      end if;
    elsif old.status = 'pending_review' then
      if new.status <> 'draft' then new.status := 'pending_review'; end if;
    elsif old.status = 'approved' then
      if new.status <> 'closed' then new.status := 'approved'; end if;
      -- once approved, content is frozen except closing
      new.title := old.title; new.description := old.description; new.salary_min := old.salary_min;
      new.salary_max := old.salary_max; new.currency := old.currency; new.salary_period := old.salary_period;
    else
      new.status := old.status;
    end if;
  end if;
  if new.status = 'pending_review' then
    select status into org_status from public.organizations where id = new.org_id;
    if org_status is distinct from 'verified' then
      raise exception 'Your organisation must be verified before you can submit a vacancy.';
    end if;
    if not new.no_fee_declaration then
      raise exception 'You must confirm that workers pay no recruitment or placement fee.';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists guard_vacancy_trg on public.vacancies;
create trigger guard_vacancy_trg before insert or update on public.vacancies
  for each row execute function public.guard_vacancy();

create or replace function public.log_status() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' or new.status is distinct from old.status then
    insert into public.audit_log(actor, entity, entity_id, action, note)
    values (auth.uid(), tg_table_name, new.id, new.status, new.admin_note);
  end if;
  return new;
end $$;
drop trigger if exists log_org_trg on public.organizations;
create trigger log_org_trg after insert or update on public.organizations for each row execute function public.log_status();
drop trigger if exists log_vac_trg on public.vacancies;
create trigger log_vac_trg after insert or update on public.vacancies for each row execute function public.log_status();

-- 6. Row-level security
alter table public.profiles enable row level security;
alter table public.organizations enable row level security;
alter table public.vacancies enable row level security;
alter table public.audit_log enable row level security;

drop policy if exists profiles_read on public.profiles;
create policy profiles_read on public.profiles for select to authenticated using (id = auth.uid() or public.is_admin());
drop policy if exists profiles_admin_update on public.profiles;
create policy profiles_admin_update on public.profiles for update to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists org_read on public.organizations;
create policy org_read on public.organizations for select to authenticated using (owner_id = auth.uid() or public.is_admin());
drop policy if exists org_insert on public.organizations;
create policy org_insert on public.organizations for insert to authenticated with check (owner_id = auth.uid());
drop policy if exists org_update on public.organizations;
create policy org_update on public.organizations for update to authenticated using (owner_id = auth.uid() or public.is_admin()) with check (owner_id = auth.uid() or public.is_admin());

drop policy if exists vac_read on public.vacancies;
create policy vac_read on public.vacancies for select to authenticated
  using (public.is_admin() or exists (select 1 from public.organizations o where o.id = org_id and o.owner_id = auth.uid()));
drop policy if exists vac_insert on public.vacancies;
create policy vac_insert on public.vacancies for insert to authenticated
  with check (public.is_admin() or exists (select 1 from public.organizations o where o.id = org_id and o.owner_id = auth.uid()));
drop policy if exists vac_update on public.vacancies;
create policy vac_update on public.vacancies for update to authenticated
  using (public.is_admin() or exists (select 1 from public.organizations o where o.id = org_id and o.owner_id = auth.uid()))
  with check (public.is_admin() or exists (select 1 from public.organizations o where o.id = org_id and o.owner_id = auth.uid()));
drop policy if exists vac_delete on public.vacancies;
create policy vac_delete on public.vacancies for delete to authenticated
  using (status = 'draft' and exists (select 1 from public.organizations o where o.id = org_id and o.owner_id = auth.uid()));

drop policy if exists audit_admin on public.audit_log;
create policy audit_admin on public.audit_log for select to authenticated using (public.is_admin());

-- 7. Public view: only approved + public vacancies, only safe columns.
create or replace view public.public_vacancies as
select v.id, v.title, v.type, v.country, v.city, v.openings, v.start_date, v.deadline, v.contract_months,
       v.description, v.responsibilities, v.schedule, v.skills, v.min_experience_years, v.education, v.languages,
       v.salary_min, v.salary_max, v.currency, v.salary_period, v.accommodation, v.food, v.transport,
       v.ticket_paid_by, v.visa_paid_by, v.hiring_route, v.published_at,
       o.name as org_name, o.country as org_country
from public.vacancies v join public.organizations o on o.id = v.org_id
where v.status = 'approved' and v.visibility = 'public' and o.status = 'verified';
grant select on public.public_vacancies to anon, authenticated;

-- 8. Private storage for organisation documents (registration papers etc.)
insert into storage.buckets (id, name, public) values ('org-documents', 'org-documents', false) on conflict (id) do nothing;
drop policy if exists orgdocs_insert on storage.objects;
create policy orgdocs_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'org-documents' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists orgdocs_read on storage.objects;
create policy orgdocs_read on storage.objects for select to authenticated
  using (bucket_id = 'org-documents' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

-- 9. MAKE YOURSELF ADMIN: sign in once at /portal/ with your email, then run:
-- update public.profiles set role = 'admin' where email = 'aamacarepvtltd@gmail.com';
