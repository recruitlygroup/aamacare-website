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
