# ÀRÀ — Maison de parfum, Lagos

The Flutter front end for ÀRÀ, a luxury perfume shopping app for Lagos, Accra and Nairobi. It is built from the approved design canvas **ÀRÀ — App Screens v1**.

The app uses only the Flutter SDK. Icons, the bottle, the wax seal, the adire pattern, the map and all seven signature animations are drawn in code. The two fonts, Bodoni Moda and Manrope, are bundled under the SIL Open Font License, so the app works offline.

All data is mock data held in `AppState`. No back end is connected.

## Run it

You need Flutter 3.44 or newer (Dart 3.12+).

```bash
cd ara_app
flutter create --platforms=android,ios,web --org com.ara .   # adds the platform folders; keeps lib/ and test/
flutter pub get
flutter analyze
flutter test
flutter run -d chrome        # quickest way to click through every screen
flutter run                  # on a connected Android phone or emulator
```

When you first run it in Chrome, go to **Me › Settings › Design QA gallery**. From there you can open any screen or state directly, browse the icon set, and replay each animation in the motion lab.

## What's where

| Folder | What it holds |
| --- | --- |
| `lib/theme/` | Colours, type (with variable-font axes), radii, and motion tokens (durations, curves, springs) |
| `lib/data/` | Cities, prices and currency formatting; the six scents with their notes and heat guide |
| `lib/state/app_state.dart` | Bag, credits, gift, delivery, payment, orders, certificates, wishlist, alerts, finder and QA flags |
| `lib/ui/icons/` | The ÀRÀ Seal icon set: 37 glyphs plus 16 utility glyphs, generated from `tool/icons.json` |
| `lib/ui/art/` | Wax seal, bottle (front, back and side), adire pattern, tracking map |
| `lib/ui/widgets/kit.dart` | Buttons, chips, rows, switches, cards, top bar, sticky bars, fields |
| `lib/motion/` | Press spring, page transitions, the seven signature animations, skeleton shimmer |
| `lib/features/` | All 30 screens and the four states, grouped as on the canvas |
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
| 06 | Bottle turn: a four-faced 3D prism you drag; it springs to a face (300/22) | `BottleTurn` | Face changes without spring |
| 07 | Countdown: ring for the 30-minute transfer window; turns laterite in the last 2 minutes | `CountdownRing` | Number only |

Every tap target also has a small press spring (520/28). Pages use a fade-and-rise transition.

Reduce motion follows the phone's setting, and can also be turned on in **Settings › Reduce motion**.

## Placeholders to replace

- **Prices, fees and thresholds:** set in `lib/data/city.dart`.
- **Ratings and reviews:** samples, in `catalog.dart`. Real reviews must come only from verified buyers.
- **Weather line:** `todayFor()` in `maison.dart`.
- **Rider, hand-over code, bank details and phone numbers:** sample values.
- **Serials:** the verification demo accepts `AR7K-Q2M9` (genuine) and `AR3P-X8L1` (seen elsewhere).
- **Brand name:** ÀRÀ still needs a trademark search in Nigeria, Ghana and Kenya.

## Not built yet (front end only)

- **Camera:** scanning is simulated. Add a barcode/camera package in `SealScanScreen`.
- **Payments:** card, transfer, MoMo and M-Pesa screens are UI only. Connect the payment partner's SDK or hosted checkout.
- **Back end:** sign-in, the catalogue, orders, tracking, certificates and alerts are all mocked in `AppState`.

## Checks run before hand-off

These checks ran in an environment that has no Flutter SDK:

- Every Dart file was parsed with tree-sitter (no syntax errors).
- Imports and symbol references were checked by script.

The code has **not been compiled here**. Run `flutter analyze` and `flutter test` first. The tests load the real fonts and render every screen at 390 × 844 in all three cities, so a layout overflow fails a test.

## Regenerating icons

```bash
pip install svg.path
python3 tool/gen_icons.py      # rewrites lib/ui/icons/ara_glyphs.g.dart and design/icons/*.svg
```
