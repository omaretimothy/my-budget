-- My Budget: database setup.
-- Run once in Supabase: SQL Editor -> New query -> paste all of this -> Run.

-- 1. Your budget (income, savings, fixed and variable expenses). One row per person.
create table if not exists public.settings (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 2. Each month's saved plan and any adjustments ("salary came in lower", etc.).
create table if not exists public.months (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  month      text not null check (month ~ '^\d{4}-\d{2}$'),   -- e.g. 2027-01
  plan       jsonb,
  adj        jsonb,
  welcomed   boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, month)
);

-- 3. Every expense and income you record. Built for querying and reports.
create table if not exists public.entries (
  id         text primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  month      text not null,                 -- e.g. 2027-01
  date       date not null,
  kind       text not null check (kind in ('expense','income','transfer','saving')),
  amount     numeric(14,2) not null check (amount >= 0),
  category   text,                          -- budget item, e.g. Food & groceries
  note       text,                          -- who you paid, e.g. Magunas Kisii Sokoni
  ref_code   text,                          -- M-Pesa or bank reference
  bill_id    text,                          -- set when it pays a fixed expense
  income_id  text,                          -- set when it is one of your income sources
  raw        jsonb not null,                -- the full entry as the app stores it
  created_at timestamptz not null default now()
);
create index if not exists entries_user_date on public.entries (user_id, date);
create index if not exists entries_user_category on public.entries (user_id, category);

-- Only you can see and change your own rows.
alter table public.settings enable row level security;
alter table public.months   enable row level security;
alter table public.entries  enable row level security;

drop policy if exists "own settings" on public.settings;
create policy "own settings" on public.settings for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own months" on public.months;
create policy "own months" on public.months for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own entries" on public.entries;
create policy "own entries" on public.entries for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Ready-made views for analysis (they respect the same privacy rules).
create or replace view public.spending_by_month_category with (security_invoker = on) as
  select user_id, month, coalesce(category, 'Uncategorised') as category,
         sum(amount) as total, count(*) as entries
  from public.entries
  where kind = 'expense'
  group by user_id, month, coalesce(category, 'Uncategorised');

create or replace view public.monthly_totals with (security_invoker = on) as
  select user_id, month,
         sum(amount) filter (where kind = 'expense') as spent,
         sum(amount) filter (where kind = 'income')  as income_recorded,
         sum(amount) filter (where kind = 'expense' and category ilike '%transaction%') as transaction_costs
  from public.entries
  group by user_id, month;
