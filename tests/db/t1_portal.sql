\set ON_ERROR_STOP off
grant all on all tables in schema public to authenticated; grant usage on all sequences in schema public to authenticated;
insert into auth.users(id,email) values ('11111111-1111-1111-1111-111111111111','emp@x.com'),('22222222-2222-2222-2222-222222222222','adm@x.com'),('33333333-3333-3333-3333-333333333333','other@x.com');
update profiles set role='admin' where email='adm@x.com';
-- employer
set role authenticated; set request.jwt.claim.sub='11111111-1111-1111-1111-111111111111';
insert into organizations(owner_id,name,country,status) values ('11111111-1111-1111-1111-111111111111','Acme','Bulgaria','verified');
select 'T1 org forced pending' as t, status from organizations;
update organizations set status='verified' where owner_id='11111111-1111-1111-1111-111111111111';
select 'T2 employer cannot self-verify' as t, status from organizations;
insert into vacancies(org_id,created_by,title,status,visibility,no_fee_declaration) select id,owner_id,'Job','approved','public',true from organizations;
select 'T3 insert coerced' as t, status, visibility from vacancies;
update vacancies set status='pending_review';
select 'T4 submit blocked while org unverified (expect draft)' as t, status from vacancies;
-- admin verifies
reset role; set role authenticated; set request.jwt.claim.sub='22222222-2222-2222-2222-222222222222';
update organizations set status='verified';
select 'T5 admin verified' as t, status from organizations;
-- employer again
reset role; set role authenticated; set request.jwt.claim.sub='11111111-1111-1111-1111-111111111111';
update vacancies set status='pending_review', no_fee_declaration=false;
select 'T6 needs declaration (expect draft)' as t, status from vacancies;
update vacancies set status='pending_review', no_fee_declaration=true;
select 'T7 submitted' as t, status from vacancies;
update vacancies set status='approved', visibility='public', admin_note='hi';
select 'T8 cannot self-approve' as t, status, visibility, admin_note from vacancies;
-- other employer sees nothing
reset role; set role authenticated; set request.jwt.claim.sub='33333333-3333-3333-3333-333333333333';
select 'T9 other employer sees count' as t, count(*) from vacancies;
-- anon
reset role; set role anon;
select 'T10 anon view before approval' as t, count(*) from public_vacancies;
select 'T11 anon table' as t; select count(*) from vacancies;
-- admin approves
reset role; set role authenticated; set request.jwt.claim.sub='22222222-2222-2222-2222-222222222222';
update vacancies set status='approved', visibility='public';
select 'T12 admin approved published_at set' as t, status, visibility, published_at is not null as pub from vacancies;
reset role; set role anon;
select 'T13 anon sees' as t, count(*) from public_vacancies;
select 'T14 anon view cols leak?' as t, count(*) filter (where column_name in ('admin_note','created_by','org_id')) from information_schema.columns where table_name='public_vacancies';
-- employer edits approved: frozen title, can close
reset role; set role authenticated; set request.jwt.claim.sub='11111111-1111-1111-1111-111111111111';
update vacancies set title='Changed', status='closed';
select 'T15 close ok, title frozen' as t, status, title from vacancies;
reset role; select 'T16 audit rows' as t, count(*) from audit_log;
