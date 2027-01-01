# ÀRÀ — Maison de parfum, Lagos

A luxury perfume shopping app for Lagos, Accra and Nairobi, built with Flutter for Android, iPhone and the web. **Try it: https://ara-ten-indol.vercel.app** (demo logins are on the sign-in screen)

Customers sign in, order and follow their delivery. The owner sees new orders and moves them along. Supabase holds the accounts, catalogue and orders.

ÀRÀ is a concept brand and a portfolio demo. Payments are simulated: no money is taken and no card details are asked for.

## Run it

Built with **Flutter 3.50.3** (Dart 3.14.3). Use this version.

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=config/app.json   # with the live back end
flutter run -d chrome                                           # sample data only, no back end
```

`config/app.json` holds the Supabase address, the publishable key and the public demo logins. All of these are safe to publish: the database's access rules protect the data. The Supabase secret key is never needed by the app and must never be added to this repository.

Without the config file, **Me › Settings › Design QA gallery** opens every screen and state directly.

## Check it

```bash
flutter analyze
flutter test
cd supabase/tests && npm ci && npm test   # the database's access rules, with two users
```

## Build it

```bash
flutter build web --release --dart-define-from-file=config/app.json
flutter build apk --release --dart-define-from-file=config/app.json
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. It is signed with the debug key, which is fine for a demo but not for the Play Store.

## Database

1. Run the files in `supabase/migrations/` in order on a new Supabase project.
2. Run `supabase/scripts/reset_demo.sql` to create the two demo logins and their sample orders.
3. In **Authentication › URL Configuration**, set the Site URL to the live web address.

The live project's migrations were applied through the Supabase connector, so its history has different version numbers. Don't run `supabase db push` against it.

**Reset the demo data:** run `supabase/scripts/reset_demo.sql` again in the Supabase SQL editor.

Everyone who signs up is a customer, and nobody can change their own role. The demo owner sees demo orders only, so real visitors' details stay private. Free Supabase projects pause after a period without use; open the Supabase dashboard to restore one.

## What's where

| Folder | What it holds |
| --- | --- |
| `lib/theme/` | Colours, type (with variable-font axes), radii, and motion tokens (durations, curves, springs) |
| `lib/data/` | Cities, prices and currency formatting; the six scents with their notes and heat guide |
| `lib/services/` | The only code that talks to Supabase: one service each for sign-in, catalogue, orders and the business view |
| `supabase/` | Tables, access rules, catalogue, demo reset script and database tests |
| `lib/state/app_state.dart` | Bag, credits, gift, delivery, payment, orders, certificates, wishlist, alerts, finder and QA flags |
| `lib/ui/icons/` | The ÀRÀ Seal icon set: 37 glyphs plus 16 utility glyphs, generated from `tool/icons.json` |
| `lib/ui/art/` | Wax seal, bottle image, adire pattern, tracking map |
| `lib/ui/widgets/kit.dart` | Buttons, chips, rows, switches, cards, top bar, sticky bars, fields |
| `lib/motion/` | Press spring, page transitions, the seven signature animations, skeleton shimmer |
| `lib/features/` | Every screen and state, grouped as on the canvas; the owner's order screens are in `business/` |
| `design/icons/` | Every glyph as an SVG, for designers |

## Canvas → code

| Canvas row | Screens | File |
| --- | --- | --- |
| Arrival & Maison | Splash, Welcome & city, Sign in, Maison home, Story | `arrival.dart`, `maison.dart` |
| Shop | Collection, Filters, Search, Product, Notes & materials, Reviews, Discovery set, Scent Finder, Finder results | `shop.dart`, `product.dart`, `discover.dart` |
| Verify | Seal scan, Verified certificate, Verify by code | `verify.dart` |
| Bag & checkout | Bag, Gift wrap & note, Delivery, Payment, Pay by transfer, Approve on phone, Order review, Order confirmed | `bag.dart`, `checkout.dart` |
| Me | Order tracking, Me, Orders & returns, Wishlist & alerts, Settings | `me.dart` |
| States | Empty bag, Loading, Offline, Payment window closed | `states.dart` |

## Signature motion

| # | Moment | Widget | Reduce motion |
| --- | --- | --- | --- |
| 01 | Seal: presses in (1100 ms emphasized) and a brass glint runs across; stamps shut on Order confirmed | `SealReveal` | Seal shown still |
| 02 | Mist: six droplets fly into the bag (700 ms, 40 ms stagger), then the badge pops (spring 340/16) | `MistFlight`, `BagBadge` | Count changes, no particles |
| 03 | Note rise: top, heart and base notes rise in turn (420 ms, 80 ms stagger) | `RiseIn` | 160 ms fade |
| 04 | Heat shimmer: a heat haze whose strength follows the temperature | `HeatShimmer` | Static |
| 05 | Verify sweep: a ring sweeps the seal; on a match a tick stamps in with a haptic | `VerifySweep` | Still ring, tick appears |
| 06 | Bottle turn: rendered views of a full turn that you drag through; it springs to a face (300/22) | `BottleTurn` | Face changes without spring |
| 07 | Countdown: ring for the 30-minute transfer window; turns laterite in the last 2 minutes | `CountdownRing` | Number only |

Every tap target also has a small press spring (520/28). Pages use a fade-and-rise transition.

Reduce motion follows the phone's setting, and can also be turned on in **Settings › Reduce motion**.

## Pictures

- **Bottles** (`assets/bottles/`) were rendered for this project, so no other brand's product is shown. Replace them with studio photos under the same names and the whole app follows.
- **Photos** (`assets/photos/`) are free for commercial use. Photographers, licences and sources are in `assets/photos/CREDITS.md`, and in the app under **Settings › Photo credits**.
- **₦ and ₵:** Bodoni Moda and Manrope don't have these signs, so two very small fonts add them (`AraSymbols`, made from Inter, and `AraSymbolsSerif`, made from Bodoni Moda).

## Before real customers use it

- **Payments** are simulated. Connect a payment provider.
- **Forgotten passwords** can't be reset yet. That needs an email service (SMTP) connected in Supabase.
- **Supabase** pauses free projects after about a week without use. A paid plan doesn't pause.
- **Bag, wishlist and certificates** are kept on the device, not in the account.

## Placeholders to replace

- **Prices:** in the database's `items` table. Fees and thresholds are in `lib/data/city.dart` and the first migration.
- **Ratings and reviews:** samples, in `catalog.dart`. Real reviews must come only from verified buyers.
- **Weather line:** `todayFor()` in `maison.dart`.
- **Rider, hand-over code, bank details and phone numbers:** sample values.
- **Serials:** the verification demo accepts `AR7K-Q2M9` (genuine) and `AR3P-X8L1` (seen elsewhere).
- **Brand name:** ÀRÀ still needs a trademark search in Nigeria, Ghana and Kenya.

## Simulated in this demo

- **Payments:** the card, transfer, MoMo and M-Pesa screens take no money.
- **Seal scanning:** the camera scan is simulated and certificates are kept on the device.
- **Rider and map:** sample values.

## Regenerating icons

```bash
pip install pillow
python tool/gen_app_icons.py     # favicon, home screen and phone app icons

pip install svg.path
python3 tool/gen_icons.py      # rewrites lib/ui/icons/ara_glyphs.g.dart and design/icons/*.svg
```
