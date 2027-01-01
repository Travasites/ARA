---
name: ara-design-guide
description: Use before changing any screen, wording, image, font, colour, animation or feature in the ÀRÀ perfume app, or when reviewing or scoring it.
---

# ÀRÀ design guide

ÀRÀ is a concept luxury perfume house from Lagos, built in Flutter for web and Android. It is also a portfolio demo. Improve the existing design; don't redesign it unless the owner asks.

First check the current code and live app. This guide records a review made on 1 January 2027, and some findings may already be fixed.

## Serve two audiences

**Perfume shoppers:** young professionals in Lagos, Accra and Nairobi who treat scent as an affordable luxury. This picture comes from published sources about Nigeria, not interviews. Every shopping change should help answer one of these:

1. Will it last in this heat? "Suits the heat" and "lasts in the heat" are different questions.
2. Is it real?
3. Will I like it before I pay for a full bottle?
4. Is it worth the price?
5. Will checkout surprise me with fees or a forced account?

**First-time founders who can't code:** they judge the developer by what looks finished. Keep the demo login and the business view easy to find. Placeholder text, repeated content and dead buttons make the whole app look unfinished.

If the two conflict, keep the shop believable for shoppers and explain the demo outside the shopping flow.

## Design rules

- **Headings:** Bodoni Moda, through `AraType.serif`. Use the sturdier cut: `opsz` 11 under 36 px and 18 from 36 px up. Matching `opsz` to the font size makes the thin strokes vanish.
- **Everything else:** Manrope. Use at least 13 px for prices, delivery and payment details.
- **Currency:** neither font has ₦ or ₵, so the small bundled fonts `AraSymbols` and `AraSymbolsSerif` supply them as fallbacks. Always style text through `AraType` so the fallback applies, check every new price on a device, and set amounts in Manrope.
- **Colours:** indigo, ivory and laterite lead; brass is an accent. Plain brass on ivory is only 2.5:1, so use the darker brass for text, stars and meaningful icons. Text needs 4.5:1 and meaningful graphics 3:1.
- **Icons:** use the ÀRÀ Seal set. Show ratings with filled stars. Label every tab, including Verify.
- **Layout:** keep the five fixed tabs. Nothing may cover the bottle on a product card.
- **Images:** real photos in one style and light, with rights for commercial use recorded in `assets/photos/CREDITS.md`. Include one that shows the bottle's size in a hand. Pinterest is for ideas only.
- **Motion:** short and purposeful, with a still version when reduced motion is on.
- **Wording:** calm, short and specific. Avoid coupon language.

## Keep it honest

- Label sample reviews and ratings as samples. Never call them "Verified buyer". Match each review to its scent.
- Don't show fixed values as live, such as weather, delivery times or stock.
- Say clearly that payments are simulated.
- Ship no bracketed placeholders and no buttons that only describe a future app.

## Before calling a change done

1. Look at it at 360, 390 and 1440 px wide, with long names and large text.
2. Check loading, empty, error and offline states.
3. Complete a demo order as a customer, then find it in the business view.
4. Run `flutter analyze` and `flutter test`.
5. Report what was checked, what was not, and which points are design judgment.
