-- RLS Policies for 1MINUTE DATA

alter table public.profiles enable row level security;
alter table public.networks enable row level security;
alter table public.bundles enable row level security;
alter table public.orders enable row level security;
alter table public.payments enable row level security;
alter table public.transactions enable row level security;
alter table public.agents enable row level security;
alter table public.referrals enable row level security;
alter table public.commissions enable row level security;
alter table public.withdrawals enable row level security;
alter table public.admin_settings enable row level security;
alter table public.announcements enable row level security;
alter table public.support_messages enable row level security;

-- helper: is admin
create or replace function public.is_admin() returns boolean language sql security definer as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

-- networks & bundles readable by all
create policy "networks read" on public.networks for select using (true);
create policy "bundles read" on public.bundles for select using (true);

-- profiles: own row
create policy "profile own read" on public.profiles for select using (auth.uid() = id or public.is_admin());
create policy "profile own update" on public.profiles for update using (auth.uid() = id);

-- orders: own
create policy "orders own read" on public.orders for select using (auth.uid() = user_id or public.is_admin());
create policy "orders own insert" on public.orders for insert with check (auth.uid() = user_id);

-- payments own
create policy "payments own read" on public.payments for select using (exists (select 1 from public.orders o where o.id = payments.order_id and (o.user_id = auth.uid() or public.is_admin())));

-- agents
create policy "agents own read" on public.agents for select using (auth.uid() = user_id or public.is_admin());

-- commissions/withdrawals own
create policy "commissions own read" on public.commissions for select using (exists (select 1 from public.agents a where a.id = commissions.agent_id and a.user_id = auth.uid()) or public.is_admin());
create policy "withdrawals own read" on public.withdrawals for select using (exists (select 1 from public.agents a where a.id = withdrawals.agent_id and a.user_id = auth.uid()) or public.is_admin());
create policy "withdrawals own insert" on public.withdrawals for insert with check (exists (select 1 from public.agents a where a.id = agent_id and a.user_id = auth.uid()));

-- admin settings readable by all, writable by admin
create policy "settings read" on public.admin_settings for select using (true);
create policy "settings admin write" on public.admin_settings for all using (public.is_admin());

-- announcements readable by all
create policy "announcements read" on public.announcements for select using (true);
create policy "announcements admin write" on public.announcements for all using (public.is_admin());

-- support messages
create policy "support own" on public.support_messages for all using (auth.uid() = user_id or public.is_admin());
