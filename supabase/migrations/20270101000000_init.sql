-- ÀRÀ: tables, access rules and ordering functions.
-- Rebuild from nothing: run this file, then 20270101000100_catalogue.sql,
-- then scripts/reset_demo.sql (see README).

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

-- ───────────── Tables ─────────────

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '' check (char_length(full_name) <= 80),
  phone text not null default '' check (char_length(phone) <= 30),
  address text not null default '' check (char_length(address) <= 300),
  landmark text not null default '' check (char_length(landmark) <= 120),
  role text not null default 'customer' check (role in ('customer', 'owner')),
  -- Shared accounts anyone can open from the sign-in screen.
  is_demo boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.cities (
  id text primary key check (id in ('lagos', 'accra', 'nairobi')),
  currency text not null,
  free_delivery_over integer not null check (free_delivery_over >= 0),
  delivery_fee integer not null check (delivery_fee >= 0),
  paid_wrap integer not null check (paid_wrap >= 0)
);

create table public.items (
  id text primary key,
  scent_id text,
  name text not null,
  volume_ml integer,
  price_lagos integer not null check (price_lagos >= 0),
  price_accra integer not null check (price_accra >= 0),
  price_nairobi integer not null check (price_nairobi >= 0),
  photo_url text,
  available boolean not null default true,
  sort integer not null default 0,
  -- A bottle has a scent and a size; the discovery set has neither.
  check ((scent_id is null) = (volume_ml is null))
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  number bigint generated always as identity (start with 10482) unique,
  -- Made by the app, so a retry after a lost connection can't order twice.
  client_ref uuid not null,
  customer_id uuid not null references public.profiles (id) on delete cascade,
  customer_name text not null,
  customer_phone text not null default '',
  is_demo boolean not null default false,
  city text not null references public.cities (id),
  status text not null default 'confirmed' check (status in ('confirmed', 'packed', 'with_rider', 'delivered')),
  subtotal integer not null,
  credit integer not null default 0,
  delivery_fee integer not null default 0,
  wrap_fee integer not null default 0,
  total integer not null check (total >= 0),
  slot text not null check (slot in ('fastest', 'morning', 'afternoon', 'collect')),
  address text not null,
  landmark text not null default '',
  rider_note text not null default '',
  gift jsonb,
  payment_method text not null,
  hand_over_code text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  delivered_at timestamptz,
  return_requested_at timestamptz,
  return_reason text,
  unique (customer_id, client_ref)
);
create index orders_customer_created_idx on public.orders (customer_id, created_at desc);
create index orders_created_idx on public.orders (created_at desc);
create index orders_city_idx on public.orders (city);

create table public.order_items (
  id bigint generated always as identity primary key,
  order_id uuid not null references public.orders (id) on delete cascade,
  item_id text not null references public.items (id),
  name text not null,
  quantity integer not null check (quantity between 1 and 9),
  unit_price integer not null check (unit_price >= 0),
  picks text[] not null default '{}'
);
create index order_items_order_idx on public.order_items (order_id);
create index order_items_item_idx on public.order_items (item_id);

create table public.sample_credits (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles (id) on delete cascade,
  -- null means any full bottle (from a discovery set).
  scent_id text,
  label text not null,
  from_order_id uuid not null references public.orders (id) on delete cascade,
  used_order_id uuid references public.orders (id) on delete set null,
  expires_at timestamptz not null
);
create index sample_credits_customer_idx on public.sample_credits (customer_id) where used_order_id is null;
create index sample_credits_from_idx on public.sample_credits (from_order_id);
create index sample_credits_used_idx on public.sample_credits (used_order_id);

-- ───────────── Who is asking ─────────────

-- A real owner manages every order. The shared demo owner manages only demo
-- orders, so nobody can open the demo and read a real visitor's details.
create function private.can_manage(order_is_demo boolean) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'owner' and (not p.is_demo or order_is_demo)
  );
$$;

create function private.is_full_owner() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'owner' and not p.is_demo
  );
$$;

revoke all on function private.can_manage(boolean), private.is_full_owner() from public, anon;
grant execute on function private.can_manage(boolean), private.is_full_owner() to authenticated;

-- ───────────── Row Level Security ─────────────

alter table public.profiles enable row level security;
alter table public.cities enable row level security;
alter table public.items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.sample_credits enable row level security;

revoke all on public.profiles, public.cities, public.items, public.orders, public.order_items, public.sample_credits from anon, authenticated;

-- profiles: each person reads and edits their own. Role and is_demo have no
-- update grant, so nobody can change them from the app.
grant select on public.profiles to authenticated;
grant update (full_name, phone, address, landmark) on public.profiles to authenticated;
create policy "read own profile" on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy "edit own profile" on public.profiles for update to authenticated
  using (id = (select auth.uid()) and not is_demo) with check (id = (select auth.uid()) and not is_demo);

-- cities and items: everyone reads; only the real owner changes them.
grant select on public.cities, public.items to anon, authenticated;
grant insert, update, delete on public.cities, public.items to authenticated;
create policy "everyone reads cities" on public.cities for select to anon, authenticated using (true);
create policy "owner adds cities" on public.cities for insert to authenticated with check ((select private.is_full_owner()));
create policy "owner edits cities" on public.cities for update to authenticated using ((select private.is_full_owner())) with check ((select private.is_full_owner()));
create policy "owner removes cities" on public.cities for delete to authenticated using ((select private.is_full_owner()));
create policy "everyone reads items" on public.items for select to anon, authenticated using (true);
create policy "owner adds items" on public.items for insert to authenticated with check ((select private.is_full_owner()));
create policy "owner edits items" on public.items for update to authenticated using ((select private.is_full_owner())) with check ((select private.is_full_owner()));
create policy "owner removes items" on public.items for delete to authenticated using ((select private.is_full_owner()));

-- orders: customers read their own; the owner reads all and changes only the
-- status. New orders come only through place_order(), which sets the prices.
grant select on public.orders, public.order_items, public.sample_credits to authenticated;
grant update (status) on public.orders to authenticated;
create policy "read own or managed orders" on public.orders for select to authenticated
  using (customer_id = (select auth.uid()) or private.can_manage(is_demo));
create policy "owner updates status" on public.orders for update to authenticated
  using (private.can_manage(is_demo)) with check (private.can_manage(is_demo));

create policy "read items of visible orders" on public.order_items for select to authenticated
  using (exists (select 1 from public.orders o where o.id = order_id));

create policy "read own credits" on public.sample_credits for select to authenticated using (customer_id = (select auth.uid()));

-- ───────────── Triggers ─────────────

create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, left(coalesce(new.raw_user_meta_data ->> 'full_name', ''), 80));
  return new;
end;
$$;
create trigger ara_new_user after insert on auth.users for each row execute function private.handle_new_user();

-- The demo password is public, so stop visitors from changing it.
create function private.protect_demo_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if coalesce(current_setting('ara.demo_reset', true), '') <> 'on'
     and (new.encrypted_password is distinct from old.encrypted_password or new.email is distinct from old.email)
     and exists (select 1 from public.profiles p where p.id = old.id and p.is_demo) then
    raise exception 'demo_locked';
  end if;
  return new;
end;
$$;
create trigger ara_protect_demo before update on auth.users for each row execute function private.protect_demo_user();

-- Orders only move forward, one stage at a time.
create function private.check_status() returns trigger
language plpgsql set search_path = '' as $$
declare
  stages constant text[] := array['confirmed', 'packed', 'with_rider', 'delivered'];
begin
  if new.status is distinct from old.status then
    if array_position(stages, new.status) <> array_position(stages, old.status) + 1 then
      raise exception 'bad_status_change';
    end if;
    if new.status = 'delivered' then new.delivered_at := now(); end if;
  end if;
  new.updated_at := now();
  return new;
end;
$$;
create trigger ara_order_status before update on public.orders for each row execute function private.check_status();

-- ───────────── Functions the app calls ─────────────

-- Places an order for the signed-in customer. Prices, credits and fees are
-- worked out here, never taken from the app. p_lines looks like:
-- [{"item_id": "eko-50", "quantity": 1, "picks": []}]
create function public.place_order(
  p_client_ref uuid, p_city text, p_lines jsonb, p_slot text, p_address text, p_landmark text,
  p_rider_note text, p_gift jsonb, p_payment_method text, p_expected_total integer
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me public.profiles;
  c public.cities;
  line record;
  it public.items;
  new_id uuid;
  price integer;
  v_subtotal integer := 0;
  v_credit integer := 0;
  v_delivery integer;
  v_wrap integer := 0;
  v_total integer;
  full_scents text[] := '{}';
  credit_ids uuid[] := '{}';
  cr record;
begin
  -- Locks the profile so two orders at once can't spend the same credit.
  select * into me from public.profiles where id = auth.uid() for update;
  if me.id is null then raise exception 'not_signed_in'; end if;

  select id into new_id from public.orders where customer_id = me.id and client_ref = p_client_ref;
  if new_id is not null then return new_id; end if;

  if (select count(*) from public.orders where customer_id = me.id and created_at > now() - interval '1 hour') >= 30 then
    raise exception 'too_many_orders';
  end if;
  select * into c from public.cities where id = p_city;
  if c.id is null then raise exception 'bad_order'; end if;
  if p_lines is null or jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) not between 1 and 40 then
    raise exception 'empty_bag';
  end if;
  if not me.is_demo and p_slot <> 'collect' and char_length(trim(coalesce(p_address, ''))) < 5 then
    raise exception 'address_needed';
  end if;

  new_id := gen_random_uuid();
  insert into public.orders (id, client_ref, customer_id, customer_name, customer_phone, is_demo, city, subtotal, total,
                             slot, address, landmark, rider_note, gift, payment_method, hand_over_code)
  values (new_id, p_client_ref, me.id, coalesce(nullif(me.full_name, ''), 'Customer'), me.phone, me.is_demo, c.id, 0, 0, p_slot,
          -- The demo account is shared, so nothing a visitor types there is kept.
          case when me.is_demo then me.address else left(trim(coalesce(p_address, '')), 300) end,
          case when me.is_demo then me.landmark else left(trim(coalesce(p_landmark, '')), 120) end,
          case when me.is_demo then '' else left(trim(coalesce(p_rider_note, '')), 300) end,
          case when p_gift is null then null else jsonb_build_object(
            'wrap', left(coalesce(p_gift ->> 'wrap', 'adire'), 20),
            'note', case when me.is_demo then '' else left(coalesce(p_gift ->> 'note', ''), 300) end,
            'hide_prices', coalesce((p_gift ->> 'hide_prices')::boolean, true)) end,
          left(coalesce(p_payment_method, ''), 60),
          lpad(floor(random() * 10000)::int::text, 4, '0'));

  for line in select * from jsonb_to_recordset(p_lines) as l (item_id text, quantity integer, picks text[]) loop
    select * into it from public.items where id = line.item_id;
    if it.id is null or line.quantity is null or line.quantity not between 1 and 9 then raise exception 'bad_order'; end if;
    if not it.available then raise exception 'sold_out'; end if;
    price := case c.id when 'lagos' then it.price_lagos when 'accra' then it.price_accra else it.price_nairobi end;
    v_subtotal := v_subtotal + price * line.quantity;
    if it.volume_ml >= 50 then full_scents := full_scents || it.scent_id; end if;
    insert into public.order_items (order_id, item_id, name, quantity, unit_price, picks)
    values (new_id, it.id, it.name, line.quantity, price,
            case when it.scent_id is null then coalesce(line.picks[1:6], '{}') else '{}' end);
  end loop;

  -- Each credit needs a full bottle it can sit on.
  if cardinality(full_scents) > 0 then
    for cr in
      select s.id, case c.id when 'lagos' then i.price_lagos when 'accra' then i.price_accra else i.price_nairobi end as value
      from public.sample_credits s
      join public.items i on i.id = case when s.scent_id is null then 'discovery-set' else s.scent_id || '-2' end
      where s.customer_id = me.id and s.used_order_id is null and s.expires_at > now()
        and (s.scent_id is null or s.scent_id = any (full_scents))
    loop
      v_credit := v_credit + cr.value;
      credit_ids := credit_ids || cr.id;
    end loop;
    v_credit := least(v_credit, v_subtotal);
  end if;

  v_delivery := case when p_slot = 'collect' or v_subtotal - v_credit >= c.free_delivery_over then 0 else c.delivery_fee end;
  if p_gift is not null and coalesce(p_gift ->> 'wrap', 'adire') <> 'adire' then v_wrap := c.paid_wrap; end if;
  v_total := v_subtotal - v_credit + v_delivery + v_wrap;
  if p_expected_total is distinct from v_total then raise exception 'price_changed'; end if;

  update public.orders set subtotal = v_subtotal, credit = v_credit, delivery_fee = v_delivery, wrap_fee = v_wrap, total = v_total where id = new_id;
  update public.sample_credits set used_order_id = new_id where id = any (credit_ids);
  insert into public.sample_credits (customer_id, scent_id, label, from_order_id, expires_at)
  select me.id, i.scent_id, case when i.scent_id is null then 'Discovery set credit' else i.name || ' credit' end, new_id, now() + interval '30 days'
  from public.order_items oi join public.items i on i.id = oi.item_id
  where oi.order_id = new_id and (i.scent_id is null or i.volume_ml = 2);
  return new_id;
end;
$$;

-- Books a return: own order, delivered in the last 14 days, with a full bottle.
create function public.request_return(p_order_id uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.orders o set return_requested_at = now(), return_reason = left(p_reason, 80)
  where o.id = p_order_id and o.customer_id = auth.uid() and o.status = 'delivered' and o.return_requested_at is null
    and o.delivered_at > now() - interval '14 days'
    and exists (select 1 from public.order_items oi join public.items i on i.id = oi.item_id where oi.order_id = o.id and i.volume_ml >= 50);
  if not found then raise exception 'cannot_return'; end if;
end;
$$;

-- Deletes the signed-in person's account and everything that belongs to it.
create function public.delete_account() returns void
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.profiles where id = auth.uid() and is_demo) then raise exception 'demo_locked'; end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.place_order(uuid, text, jsonb, text, text, text, text, jsonb, text, integer) from public, anon;
revoke all on function public.request_return(uuid, text) from public, anon;
revoke all on function public.delete_account() from public, anon;
grant execute on function public.place_order(uuid, text, jsonb, text, text, text, text, jsonb, text, integer) to authenticated;
grant execute on function public.request_return(uuid, text) to authenticated;
grant execute on function public.delete_account() to authenticated;

-- Live updates for the tracking and business screens. RLS still applies.
alter publication supabase_realtime add table public.orders;
