# Aama Care portal: how it works and how to fix it

## What it is
A static Astro site plus a small portal that talks directly to Supabase (database, sign-in, file storage). There is no server of our own.

| Who | Pages | Purpose |
|---|---|---|
| Employer | `/portal/`, `/portal/employer/`, `/portal/employer/vacancy/` | Sign in, company profile, post vacancies, see shortlisted candidates and their CVs |
| Admin | `/portal/admin/` | Verify employers, approve vacancies, run the applications pipeline |
| Candidate | `/vacancies/`, `/vacancies/view/`, `/apply/`, `/my-applications/` | Browse, apply (max 3 open), track status |

Code: `src/pages/portal`, `src/pages/vacancies`, `src/pages/apply`, `src/pages/my-applications`, shared helper `src/lib/portal.ts`.

## Database (run once, in order, in Supabase SQL Editor)
1. `supabase-leads.sql` (enquiry forms)
2. `supabase-portal.sql` (employers, vacancies, admin)
3. `supabase-candidates.sql` (candidates, applications)
4. `supabase-v2.sql` (CV sharing, 3-application limit, deadlines, emails)

All scripts are safe to re-run. Make an admin: `update public.profiles set role = 'admin' where email = '...';`

## Rules the database enforces (not the browser)
- Employers cannot verify themselves, approve vacancies, or publish. Only admins can.
- A vacancy needs a verified employer and the no-recruitment-fee tick before review.
- Vacancies disappear from public pages after their deadline.
- A candidate needs skills, experience, languages and consent, and can have at most 3 open applications.
- Employers see only shortlisted candidates, never phone or email. A CV is visible only if the candidate agreed.
- Emails never block anything: if Resend is not set up, they are silently skipped.

## Emails (Resend)
In the SQL Editor (never in chat): `select vault.create_secret('re_...', 'resend_api_key');`
Settings live in `public.app_settings` (`admin_email`, `from_email`, `site_url`). Change them with `update`.
The default sender `onboarding@resend.dev` only delivers to the Resend account owner. Verify the domain in Resend and set `from_email` to an address on it.
Sign-in links use Supabase's own email: set Resend as custom SMTP (Authentication > Emails > SMTP Settings).

## Supabase settings to check
- Authentication > URL Configuration: Site URL and redirect URLs must include `/portal/`, `/apply/` and `/my-applications/` on the live domain.
- Authentication > Emails: custom SMTP on (otherwise only about 2 sign-in emails per hour).

## Tests (run these after ANY change to the portal or SQL)
```bash
npm run build
python3 tests/browser/portal_test.py     # whole flow against a fake Supabase; every line must say PASS
sudo bash tests/db/run.sh                # real Postgres 16: rules above; read the lines marked "expect"
```
The browser test needs `playwright` and Google Chrome. The database test needs the `postgresql-16` server binaries.
These tests cannot reach the real Supabase project. After a SQL change, also try the flow once with real test emails.

## Common problems
- "Could not send the link": check Supabase redirect URLs and SMTP settings.
- Employer cannot submit a vacancy: the company is not verified yet, or the fee box is not ticked.
- Candidate cannot apply: profile incomplete, no consent, already 3 open applications, or the vacancy is past its deadline. The error text says which.
- Nothing shows on `/vacancies/`: the vacancy must be approved AND public AND its employer verified AND not past deadline.
- Emails not arriving: key missing in Vault, sender domain not verified, or check Resend's dashboard logs.
