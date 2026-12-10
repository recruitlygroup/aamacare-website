-- Aama Care portal: EVERYTHING in one file (portal + candidates + v2). Run once in Supabase > SQL Editor.
-- Safe to re-run. Does not touch your leads table.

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

-- ===== candidates =====
-- Aama Care portal: Phase 2 (candidate applications)
-- Run AFTER supabase-portal.sql, once, in Supabase > SQL Editor. Safe to re-run.

-- 1. Candidate profiles (one per sign-in)
create table if not exists public.candidates (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  full_name text not null,
  phone text not null,
  email text,
  current_city text,
  experience_years int check (experience_years is null or experience_years >= 0),
  skills text,
  languages text,
  has_certificate boolean not null default false,
  cv_path text,
  share_consent boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Applications
create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  vacancy_id uuid not null references public.vacancies(id) on delete cascade,
  candidate_id uuid not null references public.candidates(id) on delete cascade,
  stage text not null default 'applied' check (stage in ('applied','screened','shortlisted','interview','offer','placed','rejected','withdrawn')),
  message text,
  internal_note text,
  employer_decision text check (employer_decision is null or employer_decision in ('interested','not_suitable')),
  employer_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (vacancy_id, candidate_id)
);
create index if not exists applications_vacancy_idx on public.applications(vacancy_id);
create index if not exists applications_candidate_idx on public.applications(candidate_id);

-- 3. Guards
create or replace function public.guard_candidate() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.updated_at := now();
  if public.is_admin() then return new; end if;
  new.user_id := case when tg_op = 'UPDATE' then old.user_id else auth.uid() end;
  return new;
end $$;
drop trigger if exists guard_candidate_trg on public.candidates;
create trigger guard_candidate_trg before insert or update on public.candidates
  for each row execute function public.guard_candidate();

create or replace function public.guard_application() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.updated_at := now();
  if public.is_admin() or current_setting('app.rpc', true) = '1' then return new; end if;
  if tg_op <> 'INSERT' then raise exception 'Not allowed.'; end if;
  if not exists (select 1 from public.vacancies v where v.id = new.vacancy_id and v.status = 'approved' and v.visibility = 'public') then
    raise exception 'This vacancy is not open for applications.';
  end if;
  if not exists (select 1 from public.candidates c where c.id = new.candidate_id and c.user_id = auth.uid() and c.share_consent) then
    raise exception 'Please complete your profile and agree to share it with employers.';
  end if;
  new.stage := 'applied'; new.internal_note := null; new.employer_decision := null; new.employer_note := null;
  return new;
end $$;
drop trigger if exists guard_application_trg on public.applications;
create trigger guard_application_trg before insert or update on public.applications
  for each row execute function public.guard_application();

create or replace function public.log_app_status() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' or new.stage is distinct from old.stage then
    insert into public.audit_log(actor, entity, entity_id, action) values (auth.uid(), 'applications', new.id, new.stage);
  end if;
  return new;
end $$;
drop trigger if exists log_app_trg on public.applications;
create trigger log_app_trg after insert or update on public.applications for each row execute function public.log_app_status();

-- 4. Row-level security
alter table public.candidates enable row level security;
alter table public.applications enable row level security;

drop policy if exists cand_read on public.candidates;
create policy cand_read on public.candidates for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists cand_insert on public.candidates;
create policy cand_insert on public.candidates for insert to authenticated with check (user_id = auth.uid());
drop policy if exists cand_update on public.candidates;
create policy cand_update on public.candidates for update to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());

-- Applications: admin full access. Candidates may only INSERT (own). They read via my_applications, employers via employer_applications.
drop policy if exists app_admin on public.applications;
create policy app_admin on public.applications for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists app_insert on public.applications;
create policy app_insert on public.applications for insert to authenticated
  with check (exists (select 1 from public.candidates c where c.id = candidate_id and c.user_id = auth.uid()));

-- 5. Views (they filter by auth.uid() themselves)
create or replace view public.my_applications as
select a.id, a.vacancy_id, a.stage, a.created_at, v.title, o.name as org_name, v.country
from public.applications a
join public.candidates c on c.id = a.candidate_id
join public.vacancies v on v.id = a.vacancy_id
join public.organizations o on o.id = v.org_id
where c.user_id = auth.uid();
grant select on public.my_applications to authenticated;

-- Employers see shortlisted candidates only, and never phone, email or CV.
drop view if exists public.employer_applications;
create view public.employer_applications as
select a.id as application_id, a.vacancy_id, a.stage, a.employer_decision, a.employer_note,
       c.full_name, c.current_city, c.experience_years, c.skills, c.languages, c.has_certificate
from public.applications a
join public.candidates c on c.id = a.candidate_id
join public.vacancies v on v.id = a.vacancy_id
join public.organizations o on o.id = v.org_id
where o.owner_id = auth.uid() and a.stage in ('shortlisted','interview','offer','placed');
grant select on public.employer_applications to authenticated;

-- 6. Functions for the few changes candidates and employers may make
create or replace function public.withdraw_application(p_id uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform set_config('app.rpc', '1', true);
  update public.applications a set stage = 'withdrawn'
  where a.id = p_id and a.stage in ('applied','screened','shortlisted','interview')
    and exists (select 1 from public.candidates c where c.id = a.candidate_id and c.user_id = auth.uid());
  perform set_config('app.rpc', '0', true);
end $$;

create or replace function public.employer_decide(p_id uuid, p_decision text, p_note text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if p_decision not in ('interested','not_suitable') then raise exception 'Invalid decision.'; end if;
  perform set_config('app.rpc', '1', true);
  update public.applications a set employer_decision = p_decision, employer_note = left(p_note, 1000)
  where a.id = p_id and a.stage in ('shortlisted','interview','offer','placed')
    and exists (select 1 from public.vacancies v join public.organizations o on o.id = v.org_id
                where v.id = a.vacancy_id and o.owner_id = auth.uid());
  perform set_config('app.rpc', '0', true);
end $$;
grant execute on function public.withdraw_application(uuid) to authenticated;
grant execute on function public.employer_decide(uuid, text, text) to authenticated;

-- 7. Private storage for CVs (candidate and admin only)
insert into storage.buckets (id, name, public) values ('candidate-cvs', 'candidate-cvs', false) on conflict (id) do nothing;
drop policy if exists cvs_insert on storage.objects;
create policy cvs_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'candidate-cvs' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists cvs_read on storage.objects;
create policy cvs_read on storage.objects for select to authenticated
  using (bucket_id = 'candidate-cvs' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

-- ===== v2 =====
-- Aama Care portal v2: CV sharing, application limit, auto-expiry, automatic emails
-- Run AFTER supabase-portal.sql and supabase-candidates.sql, once. Safe to re-run.

-- 1. Candidates choose whether employers may see their CV
alter table public.candidates add column if not exists cv_share_consent boolean not null default false;

-- 2. Applications: profile must be complete, max 3 open applications, vacancy must not be past its deadline
create or replace function public.guard_application() returns trigger
language plpgsql security definer set search_path = public as $$
declare cand record; n int;
begin
  new.updated_at := now();
  if public.is_admin() or current_setting('app.rpc', true) = '1' then return new; end if;
  if tg_op <> 'INSERT' then raise exception 'Not allowed.'; end if;
  if not exists (select 1 from public.vacancies v where v.id = new.vacancy_id and v.status = 'approved' and v.visibility = 'public'
                 and (v.deadline is null or v.deadline >= current_date)) then
    raise exception 'This vacancy is not open for applications.';
  end if;
  select * into cand from public.candidates c where c.id = new.candidate_id and c.user_id = auth.uid();
  if not found or not cand.share_consent then
    raise exception 'Please complete your profile and agree to share it with employers.';
  end if;
  if coalesce(trim(cand.skills), '') = '' or cand.experience_years is null or coalesce(trim(cand.languages), '') = '' then
    raise exception 'Please complete your profile (skills, experience and languages) before applying.';
  end if;
  select count(*) into n from public.applications a
   where a.candidate_id = new.candidate_id and a.stage in ('applied','screened','shortlisted','interview','offer');
  if n >= 3 then
    raise exception 'You can have up to 3 open applications at a time. Withdraw one or wait for a decision before applying again.';
  end if;
  new.stage := 'applied'; new.internal_note := null; new.employer_decision := null; new.employer_note := null;
  return new;
end $$;

-- 3. Public vacancies disappear by themselves after their deadline
create or replace view public.public_vacancies as
select v.id, v.title, v.type, v.country, v.city, v.openings, v.start_date, v.deadline, v.contract_months,
       v.description, v.responsibilities, v.schedule, v.skills, v.min_experience_years, v.education, v.languages,
       v.salary_min, v.salary_max, v.currency, v.salary_period, v.accommodation, v.food, v.transport,
       v.ticket_paid_by, v.visa_paid_by, v.hiring_route, v.published_at,
       o.name as org_name, o.country as org_country
from public.vacancies v join public.organizations o on o.id = v.org_id
where v.status = 'approved' and v.visibility = 'public' and o.status = 'verified'
  and (v.deadline is null or v.deadline >= current_date);
grant select on public.public_vacancies to anon, authenticated;

-- 4. Employers see the CV of shortlisted candidates who agreed to share it (never phone or email fields)
create or replace view public.employer_applications as
select a.id as application_id, a.vacancy_id, a.stage, a.employer_decision, a.employer_note,
       c.full_name, c.current_city, c.experience_years, c.skills, c.languages, c.has_certificate,
       case when c.cv_share_consent then c.cv_path end as cv_path
from public.applications a
join public.candidates c on c.id = a.candidate_id
join public.vacancies v on v.id = a.vacancy_id
join public.organizations o on o.id = v.org_id
where o.owner_id = auth.uid() and a.stage in ('shortlisted','interview','offer','placed');
grant select on public.employer_applications to authenticated;

-- Helper runs with owner rights, because employers cannot read the candidates table directly.
create or replace function public.employer_can_view_cv(p_path text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.candidates c
    join public.applications a on a.candidate_id = c.id
    join public.vacancies v on v.id = a.vacancy_id
    join public.organizations o on o.id = v.org_id
    where c.cv_path = p_path and c.cv_share_consent and o.owner_id = auth.uid()
      and a.stage in ('shortlisted','interview','offer','placed'));
$$;
drop policy if exists cvs_employer_read on storage.objects;
create policy cvs_employer_read on storage.objects for select to authenticated
  using (bucket_id = 'candidate-cvs' and public.employer_can_view_cv(name));

-- 5. Settings and automatic emails through Resend
create table if not exists public.app_settings (key text primary key, value text);
alter table public.app_settings enable row level security;   -- no policies: only the database itself reads it
insert into public.app_settings (key, value) values
  ('admin_email', 'aamacarepvtltd@gmail.com'),
  ('from_email', 'Aama Care <onboarding@resend.dev>'),
  ('site_url', 'https://aamacare-website.recruitlygroup.workers.dev')
on conflict (key) do nothing;

create or replace function public.esc_html(t text) returns text language sql immutable as $$
  select replace(replace(replace(replace(coalesce(t,''),'&','&amp;'),'<','&lt;'),'>','&gt;'),'"','&quot;')
$$;

create or replace function public.setting(k text) returns text language sql stable security definer set search_path = public as $$
  select value from public.app_settings where key = k
$$;

-- Sends one email through Resend. Never raises an error: if the key is missing or Resend fails, nothing breaks.
create or replace function public.send_email(p_to text, p_subject text, p_html text) returns void
language plpgsql security definer set search_path = public as $$
declare k text; f text;
begin
  if p_to is null or p_to = '' then return; end if;
  select decrypted_secret into k from vault.decrypted_secrets where name = 'resend_api_key' limit 1;
  if k is null then return; end if;
  f := public.setting('from_email');
  perform net.http_post(
    url := 'https://api.resend.com/emails',
    headers := jsonb_build_object('Authorization', 'Bearer ' || k, 'Content-Type', 'application/json'),
    body := jsonb_build_object('from', f, 'to', jsonb_build_array(p_to), 'subject', p_subject, 'html', p_html));
exception when others then
  return;
end $$;
revoke all on function public.send_email(text, text, text) from public, anon, authenticated;
revoke all on function public.setting(text) from public, anon, authenticated;

create or replace function public.mail_wrap(p_title text, p_body text, p_link text, p_button text) returns text
language sql stable security definer set search_path = public as $$
  select '<div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;color:#1f2a5c">'
      || '<h2>' || public.esc_html(p_title) || '</h2><p>' || p_body || '</p>'
      || case when p_link is not null then '<p><a href="' || public.setting('site_url') || p_link || '" style="background:#f5a623;color:#1f2a5c;padding:10px 18px;border-radius:99px;text-decoration:none;font-weight:bold">' || public.esc_html(p_button) || '</a></p>' else '' end
      || '<p style="font-size:12px;color:#666">Aama Care. Candidates never pay a recruitment or placement fee.</p></div>'
$$;
revoke all on function public.mail_wrap(text, text, text, text) from public, anon, authenticated;

create or replace function public.notify_application() returns trigger
language plpgsql security definer set search_path = public as $$
declare cand record; vac record; cand_mail text; label text;
begin
  select * into cand from public.candidates where id = new.candidate_id;
  select v.title, o.name as org_name, u.email as owner_email into vac
    from public.vacancies v join public.organizations o on o.id = v.org_id join auth.users u on u.id = o.owner_id
    where v.id = new.vacancy_id;
  cand_mail := coalesce(nullif(cand.email, ''), (select email from auth.users where id = cand.user_id));
  if tg_op = 'INSERT' then
    perform public.send_email(public.setting('admin_email'), 'New application: ' || vac.title,
      public.mail_wrap('New application', public.esc_html(cand.full_name) || ' applied for ' || public.esc_html(vac.title) || ' at ' || public.esc_html(vac.org_name) || '.', '/portal/admin/', 'Open admin'));
    perform public.send_email(cand_mail, 'We received your application',
      public.mail_wrap('Application received', 'Thank you. We received your application for ' || public.esc_html(vac.title) || '. We will email you when something changes.', '/my-applications/', 'See my applications'));
  elsif new.stage is distinct from old.stage and new.stage <> 'withdrawn' then
    label := case new.stage when 'screened' then 'Our team is reviewing your application' when 'shortlisted' then 'You were shortlisted and your profile was shared with the employer'
      when 'interview' then 'You moved to the interview stage' when 'offer' then 'You reached the offer stage' when 'placed' then 'Congratulations, you were placed'
      when 'rejected' then 'You were not selected this time' else new.stage end;
    perform public.send_email(cand_mail, 'Update on your application: ' || vac.title,
      public.mail_wrap('Application update', public.esc_html(label) || ' for ' || public.esc_html(vac.title) || '.', '/my-applications/', 'See my applications'));
    if new.stage = 'shortlisted' then
      perform public.send_email(vac.owner_email, 'New shortlisted candidate for ' || vac.title,
        public.mail_wrap('New shortlisted candidate', 'We shortlisted a candidate for ' || public.esc_html(vac.title) || '. Open your dashboard to review the profile.', '/portal/employer/', 'Open my dashboard'));
    end if;
  end if;
  return new;
end $$;
drop trigger if exists notify_application_trg on public.applications;
create trigger notify_application_trg after insert or update on public.applications for each row execute function public.notify_application();

create or replace function public.notify_vacancy() returns trigger
language plpgsql security definer set search_path = public as $$
declare owner_mail text;
begin
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then return new; end if;
  select u.email into owner_mail from public.organizations o join auth.users u on u.id = o.owner_id where o.id = new.org_id;
  if new.status = 'pending_review' then
    perform public.send_email(public.setting('admin_email'), 'Vacancy waiting for review: ' || new.title,
      public.mail_wrap('Vacancy to review', public.esc_html(new.title) || ' is waiting for your review.', '/portal/admin/', 'Open admin'));
  elsif new.status in ('approved','changes_requested','rejected') then
    perform public.send_email(owner_mail, 'Your vacancy: ' || new.title,
      public.mail_wrap('Vacancy ' || replace(new.status, '_', ' '),
        public.esc_html(new.title) || ' was ' || replace(new.status, '_', ' ') || '.' || case when new.admin_note is not null then ' Note from our team: ' || public.esc_html(new.admin_note) else '' end,
        '/portal/employer/', 'Open my dashboard'));
  end if;
  return new;
end $$;
drop trigger if exists notify_vacancy_trg on public.vacancies;
create trigger notify_vacancy_trg after insert or update on public.vacancies for each row execute function public.notify_vacancy();

create or replace function public.notify_org() returns trigger
language plpgsql security definer set search_path = public as $$
declare owner_mail text;
begin
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then return new; end if;
  select email into owner_mail from auth.users where id = new.owner_id;
  if new.status = 'pending' then
    perform public.send_email(public.setting('admin_email'), 'Employer waiting for verification: ' || new.name,
      public.mail_wrap('Employer to verify', public.esc_html(new.name) || ' (' || public.esc_html(new.country) || ') is waiting for verification.', '/portal/admin/', 'Open admin'));
  elsif new.status in ('verified','changes_requested','rejected') then
    perform public.send_email(owner_mail, 'Your company on Aama Care',
      public.mail_wrap('Company ' || replace(new.status, '_', ' '),
        public.esc_html(new.name) || ' was ' || replace(new.status, '_', ' ') || '.' || case when new.admin_note is not null then ' Note from our team: ' || public.esc_html(new.admin_note) else '' end,
        '/portal/employer/', 'Open my dashboard'));
  end if;
  return new;
end $$;
drop trigger if exists notify_org_trg on public.organizations;
create trigger notify_org_trg after insert or update on public.organizations for each row execute function public.notify_org();

-- 6. TO TURN EMAILS ON (do this in the SQL Editor, never in chat):
--    select vault.create_secret('PASTE_YOUR_RESEND_KEY_HERE', 'resend_api_key');
--    Then, once your domain is verified in Resend, set the sender:
--    update public.app_settings set value = 'Aama Care <no-reply@yourdomain.com>' where key = 'from_email';
--    and set the site address:
--    update public.app_settings set value = 'https://aamacare.com' where key = 'site_url';
