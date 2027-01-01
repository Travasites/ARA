-- The starting catalogue. Prices are placeholders, the same as in lib/data/city.dart.
insert into public.cities (id, currency, free_delivery_over, delivery_fee, paid_wrap) values
  ('lagos', 'NGN', 100000, 3500, 3500),
  ('accra', 'GHS', 900, 35, 35),
  ('nairobi', 'KES', 8500, 300, 320);

insert into public.items (id, scent_id, name, volume_ml, price_lagos, price_accra, price_nairobi, sort)
select s.id || '-' || v.ml, s.id, s.name || ' ' || v.ml || ' ml', v.ml, v.lagos, v.accra, v.nairobi, s.sort * 10 + v.sort
from (values ('eko', 'Èkó Dusk', 1), ('zobo', 'Zobo Silk', 2), ('harbour', 'Harbour Salt', 3), ('rain', 'Nairobi Rain', 4),
             ('kola', 'Kola Velvet', 5), ('shea', 'Shea Bloom', 6)) as s (id, name, sort)
cross join (values (2, 9500, 90, 850, 1), (10, 38000, 350, 3300, 2), (50, 145000, 1350, 12500, 3), (100, 220000, 2050, 19000, 4)) as v (ml, lagos, accra, nairobi, sort);

insert into public.items (id, name, price_lagos, price_accra, price_nairobi, sort) values ('discovery-set', 'Discovery set', 48000, 450, 4200, 100);

-- Matches the sold-out size in the design.
update public.items set available = false where id = 'shea-100';
