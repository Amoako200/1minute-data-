-- 1MINUTE DATA - Supabase Schema
-- Run in Supabase SQL editor

create extension if not exists "uuid-ossp";

-- users (auth handled by Supabase auth; mirror profile)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text unique,
  email text,
  role text not null default 'customer' check (role in ('customer','agent','admin')),
  avatar_url text,
  is_suspended boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.networks (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  slug text unique not null,
  logo_url text,
  is_active boolean default true,
  created_at timestamptz default now()
);

create table if not exists public.bundles (
  id uuid primary key default uuid_generate_v4(),
  network_id uuid references public.networks(id) on delete cascade,
  name text not null,
  data_size text not null,
  price numeric(12,2) not null,
  supplier_cost numeric(12,2) default 0,
  validity text,
  is_active boolean default true,
  is_featured boolean default false,
  is_promo boolean default false,
  no_expiry boolean default false,
  stock_status text default 'available',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.orders (
  id uuid primary key default uuid_generate_v4(),
  order_code text unique not null,
  user_id uuid references public.profiles(id),
  recipient_phone text not null,
  network_id uuid references public.networks(id),
  bundle_id uuid references public.bundles(id),
  amount numeric(12,2) not null,
  payment_reference text,
  payment_status text default 'pending' check (payment_status in ('pending','paid','failed','refunded')),
  delivery_status text default 'pending' check (delivery_status in ('pending','processing','successful','failed')),
  supplier_reference text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.payments (
  id uuid primary key default uuid_generate_v4(),
  order_id uuid references public.orders(id) on delete cascade,
  reference text unique not null,
  amount numeric(12,2) not null,
  channel text,
  status text default 'pending',
  raw_response jsonb,
  verified_at timestamptz,
  created_at timestamptz default now()
);

create table if not exists public.transactions (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references public.profiles(id),
  order_id uuid references public.orders(id),
  type text,
  amount numeric(12,2),
  description text,
  created_at timestamptz default now()
);

create table if not exists public.agents (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references public.profiles(id) on delete cascade,
  referral_code text unique not null,
  commission_rate numeric(5,2) default 5.00,
  is_approved boolean default false,
  is_suspended boolean default false,
  created_at timestamptz default now()
);

create table if not exists public.referrals (
  id uuid primary key default uuid_generate_v4(),
  agent_id uuid references public.agents(id) on delete cascade,
  referred_user_id uuid references public.profiles(id),
  created_at timestamptz default now(),
  unique(agent_id, referred_user_id)
);

create table if not exists public.commissions (
  id uuid primary key default uuid_generate_v4(),
  agent_id uuid references public.agents(id) on delete cascade,
  order_id uuid references public.orders(id),
  amount numeric(12,2) not null,
  status text default 'pending' check (status in ('pending','approved','paid')),
  created_at timestamptz default now()
);

create table if not exists public.withdrawals (
  id uuid primary key default uuid_generate_v4(),
  agent_id uuid references public.agents(id) on delete cascade,
  amount numeric(12,2) not null,
  status text default 'pending' check (status in ('pending','approved','rejected','paid')),
  note text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.admin_settings (
  key text primary key,
  value text,
  updated_at timestamptz default now()
);

create table if not exists public.announcements (
  id uuid primary key default uuid_generate_v4(),
  title text,
  body text,
  is_active boolean default true,
  created_at timestamptz default now()
);

create table if not exists public.support_messages (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references public.profiles(id),
  subject text,
  message text,
  status text default 'open',
  created_at timestamptz default now()
);

-- indexes
create index if not exists idx_bundles_network on public.bundles(network_id);
create index if not exists idx_orders_user on public.orders(user_id);
create index if not exists idx_orders_code on public.orders(order_code);
create index if not exists idx_payments_ref on public.payments(reference);
create index if not exists idx_commissions_agent on public.commissions(agent_id);

-- seed networks
insert into public.networks (name, slug) values
  ('MTN Ghana','mtn'),('Telecel Ghana','telecel'),('AirtelTigo Ghana','airteltigo')
on conflict (slug) do nothing;
