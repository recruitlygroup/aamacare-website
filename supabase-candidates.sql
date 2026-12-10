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
