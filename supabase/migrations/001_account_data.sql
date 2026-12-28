-- Dinati 2.0: account-scoped cloud data.
-- Run in a new Supabase project. Never expose the service_role key in the client.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  local_id integer,
  name text not null,
  phone text not null default '',
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(owner_id, local_id)
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  customer_id uuid not null references public.customers(id) on delete cascade,
  local_id integer,
  kind text not null check (kind in ('debt', 'payment')),
  amount_minor bigint not null check (amount_minor > 0),
  currency text not null,
  description text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(owner_id, local_id)
);

create index if not exists customers_owner_name_idx
  on public.customers(owner_id, name);
create index if not exists transactions_owner_created_idx
  on public.transactions(owner_id, created_at desc);
create index if not exists transactions_customer_idx
  on public.transactions(customer_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.customers enable row level security;
alter table public.transactions enable row level security;

create policy "profiles_select_own" on public.profiles
  for select using (id = auth.uid());
create policy "profiles_insert_own" on public.profiles
  for insert with check (id = auth.uid());
create policy "profiles_update_own" on public.profiles
  for update using (id = auth.uid()) with check (id = auth.uid());

create policy "customers_select_own" on public.customers
  for select using (owner_id = auth.uid());
create policy "customers_insert_own" on public.customers
  for insert with check (owner_id = auth.uid());
create policy "customers_update_own" on public.customers
  for update using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "customers_delete_own" on public.customers
  for delete using (owner_id = auth.uid());

create policy "transactions_select_own" on public.transactions
  for select using (
    owner_id = auth.uid()
    and exists (
      select 1 from public.customers c
      where c.id = customer_id and c.owner_id = auth.uid()
    )
  );
create policy "transactions_insert_own" on public.transactions
  for insert with check (
    owner_id = auth.uid()
    and exists (
      select 1 from public.customers c
      where c.id = customer_id and c.owner_id = auth.uid()
    )
  );
create policy "transactions_update_own" on public.transactions
  for update using (owner_id = auth.uid())
  with check (
    owner_id = auth.uid()
    and exists (
      select 1 from public.customers c
      where c.id = customer_id and c.owner_id = auth.uid()
    )
  );
create policy "transactions_delete_own" on public.transactions
  for delete using (owner_id = auth.uid());

-- Create a profile automatically for each newly registered user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
