\set ON_ERROR_STOP off
grant all on all tables in schema public to authenticated; grant usage on all sequences in schema public to authenticated;
insert into auth.users(id,email) values ('11111111-1111-1111-1111-111111111111','emp@x.com'),('22222222-2222-2222-2222-222222222222','adm@x.com'),('33333333-3333-3333-3333-333333333333','cand@x.com'),('44444444-4444-4444-4444-444444444444','cand2@x.com'),('55555555-5555-5555-5555-555555555555','emp2@x.com');
update profiles set role='admin' where email='adm@x.com';
alter table organizations disable trigger guard_org_trg; alter table vacancies disable trigger guard_vacancy_trg;
insert into organizations(owner_id,name,country,status) values ('11111111-1111-1111-1111-111111111111','Acme','Bulgaria','verified'),('55555555-5555-5555-5555-555555555555','Other','Bulgaria','verified');
insert into vacancies(org_id,created_by,title,status,visibility,no_fee_declaration) select id,owner_id,'Public job','approved','public',true from organizations where name='Acme';
insert into vacancies(org_id,created_by,title,status,visibility,no_fee_declaration) select id,owner_id,'Private job','approved','private',true from organizations where name='Acme';
select id as pubv from vacancies where title='Public job' \gset
select id as privv from vacancies where title='Private job' \gset
alter table organizations enable trigger guard_org_trg; alter table vacancies enable trigger guard_vacancy_trg;
-- candidate 1
set role authenticated; set request.jwt.claim.sub='33333333-3333-3333-3333-333333333333';
insert into candidates(user_id,full_name,phone,email,experience_years,skills,languages,share_consent) values ('99999999-9999-9999-9999-999999999999','Sita Rai','9800','cand@x.com',3,'elderly care','English',true);
select 'C1 user_id forced to caller' as t, user_id from candidates;
insert into applications(vacancy_id,candidate_id,stage,internal_note,employer_decision) select :'pubv'::uuid, c.id,'placed','secret','interested' from candidates c;
reset role; select 'C2 apply coerced (expect applied, null, null)' as t, stage, internal_note, employer_decision from applications; set role authenticated; set request.jwt.claim.sub='33333333-3333-3333-3333-333333333333';
insert into applications(vacancy_id,candidate_id) select :'pubv'::uuid, c.id from candidates c;
select 'C3 duplicate application blocked (expect 1)' as t, count(*) from my_applications;
insert into applications(vacancy_id,candidate_id) select :'privv'::uuid, c.id from candidates c;
select 'C4 private vacancy blocked (expect 1)' as t, count(*) from my_applications;
select 'C5 candidate direct read of applications (expect 0)' as t, count(*) from applications;
update applications set stage='offer';
select 'C6 candidate cannot update (expect applied)' as t, stage from my_applications;
-- candidate 2 without consent
reset role; set role authenticated; set request.jwt.claim.sub='44444444-4444-4444-4444-444444444444';
insert into candidates(user_id,full_name,phone,skills,experience_years,languages,share_consent) values ('44444444-4444-4444-4444-444444444444','No Consent','9811','care',1,'English',false);
insert into applications(vacancy_id,candidate_id) select :'pubv'::uuid, c.id from candidates c where c.full_name='No Consent';
select 'C7 no consent blocked (expect 0)' as t, count(*) from my_applications;
select 'C8 cannot read other candidate (expect 1 = self only)' as t, count(*) from candidates;
-- employer before shortlist
reset role; set role authenticated; set request.jwt.claim.sub='11111111-1111-1111-1111-111111111111';
select 'E1 employer sees none before shortlist' as t, count(*) from employer_applications;
select 'E2 employer cannot read candidates (expect 0)' as t, count(*) from candidates;
-- admin shortlists
reset role; set role authenticated; set request.jwt.claim.sub='22222222-2222-2222-2222-222222222222';
update applications set stage='shortlisted', internal_note='good';
select 'A1 admin sees candidates' as t, count(*) from candidates;
reset role; set role authenticated; set request.jwt.claim.sub='11111111-1111-1111-1111-111111111111';
select 'E3 employer sees shortlisted' as t, full_name, stage, has_certificate from employer_applications;
select 'E4 view has no phone/email/note columns (expect 0)' as t, count(*) filter (where column_name in ('phone','email','internal_note')) from information_schema.columns where table_name='employer_applications';
select employer_decide((select application_id from employer_applications limit 1),'interested','Please interview');
select 'E5 decision saved' as t, employer_decision, employer_note from employer_applications;
reset role; set role authenticated; set request.jwt.claim.sub='55555555-5555-5555-5555-555555555555';
select 'E6 other employer sees none' as t, count(*) from employer_applications;
select employer_decide((select id from applications limit 1),'not_suitable','x');
reset role; select 'E7 other employer could not change' as t, employer_decision from applications;
set role authenticated; set request.jwt.claim.sub='33333333-3333-3333-3333-333333333333';
select withdraw_application((select id from my_applications limit 1));
select 'W1 withdrawn' as t, stage from my_applications;
reset role; select 'L1 audit rows' as t, count(*) from audit_log where entity='applications';
