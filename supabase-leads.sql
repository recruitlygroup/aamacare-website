-- Aama Care leads table. Run once in Supabase > SQL Editor.
create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  form text not null check (form in ('family','employer','student')),
  name text not null check (char_length(name) between 1 and 200),
  phone text not null check (char_length(phone) between 3 and 40),
  email text check (email is null or char_length(email) <= 200),
  page text check (page is null or char_length(page) <= 500),
  details jsonb not null default '{}'::jsonb check (pg_column_size(details) < 5000),
  status text not null default 'new' check (status in ('new','called','qualified','placed','closed')),
  notes text
);

alter table public.leads enable row level security;

-- The website (public key) may ONLY insert. It cannot read, change or delete leads.
drop policy if exists "website can submit leads" on public.leads;
create policy "website can submit leads" on public.leads
  for insert to anon, authenticated
  with check (status = 'new' and notes is null);

-- You read and manage leads inside the Supabase dashboard (Table Editor), which bypasses these rules.
