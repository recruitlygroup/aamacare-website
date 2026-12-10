\set ON_ERROR_STOP off
grant all on all tables in schema public to authenticated;
insert into auth.users(id,email) values ('11111111-1111-1111-1111-111111111111','emp@x.com'),('22222222-2222-2222-2222-222222222222','adm@x.com'),('33333333-3333-3333-3333-333333333333','cand@x.com');
update profiles set role='admin' where email='adm@x.com';
alter table organizations disable trigger guard_org_trg; alter table vacancies disable trigger guard_vacancy_trg;
insert into organizations(owner_id,name,country,status) values ('11111111-1111-1111-1111-111111111111','Acme <b>Care</b>','Bulgaria','verified');
insert into vacancies(org_id,created_by,title,status,visibility,no_fee_declaration,deadline)
 select id,owner_id,'Job '||g,'approved','public',true,case when g=5 then current_date-1 else current_date+10 end from organizations, generate_series(1,5) g;
select id as v1 from vacancies where title='Job 1' \gset
select id as v2 from vacancies where title='Job 2' \gset
select id as v3 from vacancies where title='Job 3' \gset
select id as v4 from vacancies where title='Job 4' \gset
select id as v5 from vacancies where title='Job 5' \gset
alter table organizations enable trigger guard_org_trg; alter table vacancies enable trigger guard_vacancy_trg;
select 'X0 expired vacancy hidden from public view (expect 4)' as t, count(*) from public_vacancies;
-- emails off: no key
set role authenticated; set request.jwt.claim.sub='33333333-3333-3333-3333-333333333333';
insert into candidates(user_id,full_name,phone,email,share_consent) values ('33333333-3333-3333-3333-333333333333','Sita <script>x</script>','98','cand@x.com',true);
insert into applications(vacancy_id,candidate_id) select :'v1'::uuid, id from candidates;
select 'V1 incomplete profile blocked (expect 0)' as t, count(*) from my_applications;
update candidates set skills='care', experience_years=2, languages='English';
insert into applications(vacancy_id,candidate_id) select :'v5'::uuid, id from candidates;
select 'V2 expired vacancy blocked (expect 0)' as t, count(*) from my_applications;
reset role;
select 'M0 no emails when key missing (expect 0)' as t, count(*) from net.log;
insert into vault.decrypted_secrets values ('resend_api_key','re_test');
set role authenticated; set request.jwt.claim.sub='33333333-3333-3333-3333-333333333333';
insert into applications(vacancy_id,candidate_id) select :'v1'::uuid, id from candidates;
insert into applications(vacancy_id,candidate_id) select :'v2'::uuid, id from candidates;
insert into applications(vacancy_id,candidate_id) select :'v3'::uuid, id from candidates;
insert into applications(vacancy_id,candidate_id) select :'v4'::uuid, id from candidates;
select 'L1 limit of 3 open applications (expect 3)' as t, count(*) from my_applications;
reset role;
select 'M1 emails: 3 apps x (admin+candidate) = 6' as t, count(*) from net.log;
select 'M2 html escaped' as t, count(*) filter (where body->>'html' like '%<script>%') as raw_script, count(*) filter (where body->>'html' like '%&lt;script&gt;%') as escaped from net.log;
-- admin shortlists
set role authenticated; set request.jwt.claim.sub='22222222-2222-2222-2222-222222222222';
update applications set stage='shortlisted' where vacancy_id=:'v1'::uuid;
reset role;
select 'M3 shortlist mails to candidate and employer' as t, count(*) filter (where body->'to'->>0='cand@x.com') as to_cand, count(*) filter (where body->'to'->>0='emp@x.com') as to_emp from net.log where body->>'subject' like '%shortlisted%' or body->>'subject' like 'Update on%';
select 'M4 recipients' as t, body->>'subject', body->'to'->>0 from net.log order by 2 desc limit 20;
-- withdraw frees a slot
set role authenticated; set request.jwt.claim.sub='33333333-3333-3333-3333-333333333333';
select withdraw_application(id) from my_applications where vacancy_id=:'v2'::uuid;
insert into applications(vacancy_id,candidate_id) select :'v4'::uuid, id from candidates;
select 'L2 withdrawal does not email, count stays 4 incl withdrawn' as t, count(*) from my_applications;
-- send_email must not be callable by users (expect permission denied)
select public.send_email('a@b.c','x','y');
reset role;
-- CV visibility
insert into storage.objects(bucket_id,name) values ('candidate-cvs','33333333-3333-3333-3333-333333333333/cv.pdf'),('candidate-cvs','other/x.pdf');
update candidates set cv_path='33333333-3333-3333-3333-333333333333/cv.pdf', cv_share_consent=false;
set role authenticated; set request.jwt.claim.sub='11111111-1111-1111-1111-111111111111';
select 'S1 no consent: cv hidden (expect path_null=t, visible_objects=0)' as t, (select cv_path is null from employer_applications limit 1) as path_null, (select count(*) from storage.objects) as visible_objects;
reset role; update candidates set cv_share_consent=true;
set role authenticated; set request.jwt.claim.sub='11111111-1111-1111-1111-111111111111';
select 'S2 consent: only that CV visible (expect 1)' as t, (select cv_path from employer_applications limit 1) as path, (select count(*) from storage.objects) as visible_objects;
set request.jwt.claim.sub='99999999-9999-9999-9999-999999999999';
select 'S3 stranger sees none (expect 0)' as t, count(*) from storage.objects;
