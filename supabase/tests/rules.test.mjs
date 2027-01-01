// Tests the real migrations and the demo reset on a throwaway Postgres (PGlite).
// Run: npm install && npm test   (in this folder)
import { PGlite } from '@electric-sql/pglite';
import { readFileSync, readdirSync } from 'node:fs';
import { test, before } from 'node:test';
import assert from 'node:assert/strict';

const root = new URL('..', import.meta.url);
const sql = (p) => readFileSync(new URL(p, root), 'utf8');
const A = 'aaaaaaaa-0000-4000-8000-000000000001', B = 'bbbbbbbb-0000-4000-8000-000000000002', OWNER = 'cccccccc-0000-4000-8000-000000000003';
const DEMO = 'd0000000-0000-4000-8000-000000000001', DEMO_OWNER = 'd0000000-0000-4000-8000-000000000002';
let db;

/** Runs a query the way the app would: as this user, under Row Level Security. */
const as = (uid, q, params = []) => db.transaction(async (tx) => {
  await tx.query("select set_config('request.jwt.claim.sub', $1, true)", [uid ?? '']);
  await tx.exec(`set local role ${uid ? 'authenticated' : 'anon'}`);
  return (await tx.query(q, params)).rows;
});
const order = (uid, { ref = crypto.randomUUID(), city = 'lagos', lines, total, slot = 'fastest', gift = null }) =>
  as(uid, 'select public.place_order($1,$2,$3::jsonb,$4,$5,$6,$7,$8::jsonb,$9,$10) as id',
    [ref, city, JSON.stringify(lines), slot, '1 Test Street, Lagos', '', 'gate', gift && JSON.stringify(gift), 'Card', total]).then((r) => r[0].id);
const denied = (p, re = /permission denied|row-level security/) => assert.rejects(p, re);
const eko50 = [{ item_id: 'eko-50', quantity: 1 }];

before(async () => {
  db = new PGlite();
  await db.exec(`
    create role anon; create role authenticated;
    create schema auth; create schema extensions;
    grant usage on schema auth to anon, authenticated;
    create table auth.users (instance_id uuid, id uuid primary key, aud text, role text, email text unique, encrypted_password text, email_confirmed_at timestamptz,
      raw_app_meta_data jsonb, raw_user_meta_data jsonb, created_at timestamptz, updated_at timestamptz, confirmation_token text, recovery_token text, email_change_token_new text, email_change text);
    create table auth.identities (provider_id text, user_id uuid references auth.users on delete cascade, identity_data jsonb, provider text,
      last_sign_in_at timestamptz, created_at timestamptz, updated_at timestamptz, unique (provider_id, provider));
    create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
    create function extensions.gen_salt(text) returns text language sql as $$ select 'salt' $$;
    create function extensions.crypt(text, text) returns text language sql as $$ select md5($1 || $2) $$;
    create publication supabase_realtime;`);
  for (const f of readdirSync(new URL('migrations/', root)).sort()) await db.exec(sql(`migrations/${f}`));
  await db.exec(sql('scripts/reset_demo.sql'));
  for (const [id, name] of [[A, 'Ann'], [B, 'Ben'], [OWNER, 'Olu']])
    await db.query('insert into auth.users (id, email, raw_user_meta_data) values ($1, $2, $3)', [id, `${name}@example.com`, { full_name: name, role: 'owner' }]);
  await db.query("update public.profiles set role = 'owner' where id = $1", [OWNER]);
});

test('every public table has Row Level Security on', async () => {
  const { rows } = await db.query("select relname from pg_class where relnamespace = 'public'::regnamespace and relkind = 'r' and not relrowsecurity");
  assert.deepEqual(rows, []);
});

test('sign-up makes a customer, whatever role the app asks for', async () => {
  assert.deepEqual(await as(A, 'select full_name, role from public.profiles'), [{ full_name: 'Ann', role: 'customer' }]);
});

test('nobody can change their own role', async () => {
  await denied(as(A, "update public.profiles set role = 'owner' where id = $1", [A]));
  await denied(as(A, 'update public.profiles set is_demo = true where id = $1', [A]));
});

test('two customers never see each other', async () => {
  const id = await order(A, { lines: eko50, total: 145000 });
  assert.equal((await as(A, 'select id from public.orders')).length, 1);
  assert.equal((await as(A, 'select id from public.order_items')).length, 1);
  for (const t of ['orders', 'order_items', 'sample_credits']) assert.equal((await as(B, `select id from public.${t}`)).length, 0, t);
  assert.equal((await as(B, 'select id from public.profiles where id = $1', [A])).length, 0);
  assert.equal((await as(B, "update public.profiles set full_name = 'x' where id = $1 returning id", [A])).length, 0);
  assert.equal((await as(B, "update public.orders set status = 'packed' where id = $1 returning id", [id])).length, 0);
  await denied(as(B, 'select public.request_return($1, $2)', [id, 'x']), /cannot_return/);
});

test('signed-out visitors see the catalogue and nothing else', async () => {
  assert.equal((await as(null, 'select id from public.items')).length, 25);
  for (const t of ['orders', 'order_items', 'profiles', 'sample_credits']) await denied(as(null, `select * from public.${t}`));
  await denied(order(null, { lines: eko50, total: 145000 }));
});

test('customers cannot write orders or prices directly', async () => {
  await denied(as(A, 'insert into public.orders (client_ref) values (gen_random_uuid())'));
  await denied(as(A, 'update public.orders set total = 1'));
  await denied(as(A, 'delete from public.orders'));
  assert.equal((await as(A, 'update public.items set price_lagos = 1 returning id')).length, 0);
});

test('the server sets the price', async () => {
  await denied(order(A, { lines: eko50, total: 1 }), /price_changed/);
  await denied(order(A, { lines: [{ item_id: 'shea-100', quantity: 1 }], total: 220000 }), /sold_out/);
  await denied(order(A, { lines: [{ item_id: 'eko-50', quantity: -1 }], total: -145000 }), /bad_order/);
  await denied(order(A, { lines: [], total: 0 }), /empty_bag/);
  // 50 ml under the free-delivery line in no city: check fee and paid wrap in Accra with a sample.
  await order(A, { city: 'accra', lines: [{ item_id: 'zobo-2', quantity: 1 }], total: 90 + 35 + 35, gift: { wrap: 'ivory', note: 'hi' } });
});

test('a retry does not order twice', async () => {
  const ref = crypto.randomUUID();
  const one = await order(B, { ref, lines: eko50, total: 145000 });
  assert.equal(await order(B, { ref, lines: eko50, total: 145000 }), one);
});

test('a sample credit is used once, on the matching bottle', async () => {
  await order(B, { lines: [{ item_id: 'kola-2', quantity: 1 }], total: 9500 + 3500 });
  await order(B, { lines: eko50, total: 145000 }); // wrong scent: no credit
  await order(B, { lines: [{ item_id: 'kola-50', quantity: 1 }], total: 145000 - 9500 });
  await order(B, { lines: [{ item_id: 'kola-50', quantity: 1 }], total: 145000 });
});

test('the owner sees every order and moves status forward only', async () => {
  const id = await order(A, { lines: eko50, total: 145000 });
  assert.ok((await as(OWNER, 'select id from public.orders where id = $1', [id])).length);
  const set = (s) => as(OWNER, 'update public.orders set status = $1 where id = $2 returning status', [s, id]);
  await denied(set('delivered'), /bad_status_change/);
  for (const s of ['packed', 'with_rider', 'delivered']) assert.equal((await set(s))[0].status, s);
  await denied(set('packed'), /bad_status_change/);
  await denied(as(OWNER, 'update public.orders set total = 1 where id = $1', [id]));
  await as(A, 'select public.request_return($1, $2)', [id, 'Wrong size']);
  assert.equal((await as(OWNER, "update public.items set available = true where id = 'shea-100' returning id")).length, 1);
});

test('the demo owner sees demo orders only', async () => {
  const seen = await as(DEMO_OWNER, 'select is_demo from public.orders');
  assert.equal(seen.length, 9);
  assert.ok(seen.every((o) => o.is_demo));
  assert.equal((await as(DEMO_OWNER, 'update public.items set price_lagos = 1 returning id')).length, 0);
  assert.equal((await as(DEMO_OWNER, "update public.orders set status = 'packed' where not is_demo returning id")).length, 0);
});

test('the demo customer keeps nothing personal and cannot be locked', async () => {
  const id = await order(DEMO, { lines: [{ item_id: 'eko-50', quantity: 1 }], total: 145000 - 48000 + 3500, gift: { wrap: 'adire', note: 'secret' } });
  const [o] = await as(DEMO, 'select address, rider_note, gift from public.orders where id = $1', [id]);
  assert.match(o.address, /Palm Grove/);
  assert.equal(o.rider_note + o.gift.note, '');
  assert.equal((await as(DEMO, "update public.profiles set full_name = 'x' returning id")).length, 0);
  await denied(as(DEMO, 'select public.delete_account()'), /demo_locked/);
  await denied(db.query("update auth.users set encrypted_password = 'x' where id = $1", [DEMO]), /demo_locked/);
});

test('the reset restores the demo and leaves real customers alone', async () => {
  const count = async () => (await db.query('select count(*)::int n from public.orders where not is_demo')).rows[0].n;
  const real = await count();
  await db.exec(sql('scripts/reset_demo.sql'));
  assert.equal(await count(), real);
  assert.equal((await as(DEMO, 'select id from public.orders')).length, 3);
});

test('deleting an account removes its data', async () => {
  await as(B, 'select public.delete_account()');
  assert.equal((await db.query('select 1 from public.orders where customer_id = $1', [B])).rows.length, 0);
});
