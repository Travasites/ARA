-- Resets the shared demo accounts and their sample orders. Safe to run any time,
-- as often as you like: it never touches real customers. Run it in the Supabase
-- SQL editor. It also creates the demo accounts the first time.
--
-- The demo password is public on purpose: the app signs visitors in with it.
-- It must match config/app.json.

begin;
set local ara.demo_reset = 'on';

create temporary table demo_people (id uuid, email text, full_name text, phone text, address text, landmark text, role text, can_log_in boolean) on commit drop;
insert into demo_people values
  ('d0000000-0000-4000-8000-000000000001', 'demo.customer@example.com', 'Tolu A.', '+234 803 000 0000', E'Flat 4B, 12 Palm Grove Close\nLekki Phase 1, Lagos', 'Blue gate after the pharmacy', 'customer', true),
  ('d0000000-0000-4000-8000-000000000002', 'demo.owner@example.com', 'Maison owner', '', '', '', 'owner', true),
  ('d0000000-0000-4000-8000-000000000003', 'demo.ada@example.com', 'Ada Okafor', '+234 803 000 0001', E'8 Banana Crescent\nIkoyi, Lagos', 'Opposite the tennis club', 'customer', false),
  ('d0000000-0000-4000-8000-000000000004', 'demo.kwame@example.com', 'Kwame Mensah', '+233 24 000 0001', E'House 7, Orchid Lane\nEast Legon, Accra', 'Next to the bakery', 'customer', false),
  ('d0000000-0000-4000-8000-000000000005', 'demo.wanjiru@example.com', 'Wanjiru Kamau', '+254 712 000 001', E'Apartment 12, Jacaranda Court\nWestlands, Nairobi', 'Green gate', 'customer', false);

insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
                        created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated', email,
       extensions.crypt(case when can_log_in then 'ara-demo-2027' else gen_random_uuid()::text end, extensions.gen_salt('bf')), now(),
       '{"provider":"email","providers":["email"]}', jsonb_build_object('full_name', full_name), now(), now(), '', '', '', ''
from demo_people
on conflict (id) do update set email = excluded.email, encrypted_password = excluded.encrypted_password, updated_at = now();

insert into auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select id::text, id, jsonb_build_object('sub', id::text, 'email', email, 'email_verified', true), 'email', now(), now(), now()
from demo_people
on conflict (provider_id, provider) do nothing;

update public.profiles p set full_name = d.full_name, phone = d.phone, address = d.address, landmark = d.landmark, role = d.role, is_demo = true
from demo_people d where d.id = p.id;

delete from public.orders where customer_id in (select id from demo_people);

create temporary table demo_orders (k integer, person integer, city text, status text, age interval, slot text, pay text, item text, qty integer) on commit drop;
insert into demo_orders values
  (1, 1, 'lagos', 'with_rider', '3 hours', 'fastest', 'Bank transfer', 'eko-50', 1),
  (1, 1, 'lagos', 'with_rider', '3 hours', 'fastest', 'Bank transfer', 'discovery-set', 1),
  (2, 1, 'lagos', 'delivered', '6 days', 'morning', 'Card', 'harbour-100', 1),
  (3, 1, 'lagos', 'delivered', '40 days', 'afternoon', 'Bank transfer', 'zobo-50', 1),
  (4, 3, 'lagos', 'confirmed', '12 minutes', 'fastest', 'Bank transfer', 'kola-50', 2),
  (5, 4, 'accra', 'confirmed', '50 minutes', 'morning', 'MTN MoMo', 'rain-100', 1),
  (5, 4, 'accra', 'confirmed', '50 minutes', 'morning', 'MTN MoMo', 'eko-10', 1),
  (6, 5, 'nairobi', 'packed', '5 hours', 'fastest', 'M-Pesa', 'rain-50', 1),
  (7, 3, 'lagos', 'packed', '6 hours', 'collect', 'USSD', 'discovery-set', 2),
  (8, 5, 'nairobi', 'delivered', '2 days', 'afternoon', 'M-Pesa', 'zobo-10', 3),
  (9, 4, 'accra', 'delivered', '4 days', 'morning', 'Card', 'shea-50', 1);

create temporary table demo_made on commit drop as
select k, gen_random_uuid() as id, max(person) as person, max(city) as city, max(status) as status, max(age) as age, max(slot) as slot, max(pay) as pay
from demo_orders group by k;

insert into public.orders (id, client_ref, customer_id, customer_name, customer_phone, is_demo, city, status, subtotal, delivery_fee, total,
                           slot, address, landmark, payment_method, hand_over_code, created_at, delivered_at)
select m.id, gen_random_uuid(), p.id, p.full_name, p.phone, true, m.city, m.status, s.subtotal, f.fee, s.subtotal + f.fee,
       m.slot, p.address, p.landmark, m.pay, lpad((1000 + m.k * 731)::text, 4, '0'), now() - m.age,
       case when m.status = 'delivered' then now() - m.age + interval '6 hours' end
from demo_made m
join public.profiles p on p.id = ('d0000000-0000-4000-8000-00000000000' || m.person)::uuid
join public.cities c on c.id = m.city
cross join lateral (
  select sum(o.qty * case m.city when 'lagos' then i.price_lagos when 'accra' then i.price_accra else i.price_nairobi end)::integer as subtotal
  from demo_orders o join public.items i on i.id = o.item where o.k = m.k) s
cross join lateral (select case when m.slot = 'collect' or s.subtotal >= c.free_delivery_over then 0 else c.delivery_fee end as fee) f
order by m.age desc;

insert into public.order_items (order_id, item_id, name, quantity, unit_price, picks)
select m.id, i.id, i.name, o.qty, case m.city when 'lagos' then i.price_lagos when 'accra' then i.price_accra else i.price_nairobi end,
       case when i.id = 'discovery-set' then array['eko', 'zobo', 'harbour', 'rain', 'kola', 'shea'] else '{}' end
from demo_orders o join demo_made m on m.k = o.k join public.items i on i.id = o.item;

insert into public.sample_credits (customer_id, scent_id, label, from_order_id, expires_at)
select 'd0000000-0000-4000-8000-000000000001', null, 'Discovery set credit', id, now() + interval '30 days' from demo_made where k = 1;

commit;
