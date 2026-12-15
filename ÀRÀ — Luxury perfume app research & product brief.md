# ÀRÀ — Luxury perfume app: research & product brief

Dec 9, 2026 · @PROF3550R

## Summary

ÀRÀ is an original luxury perfume house born in Lagos, and this is its shopping app for buyers in Lagos, Accra and Nairobi. It matches the polish of the best-rated shopping apps and adds answers to four questions buyers in these cities ask before paying:

1. **Is it real?** Every bottle carries a sealed serial the app can verify, and authenticity is promised on every product page.
2. **Will I like it?** 2 ml samples and a discovery set, with their price credited toward a full bottle.
3. **Can I pay my way?** Bank transfer to a one-time account (Nigeria), MTN MoMo (Ghana), M-Pesa (Kenya) and cards, priced in ₦, GH₵ and KSh with no surprise fees.
4. **Will it survive the heat?** Heat-safe packaging, a delivery date per city, and a heat guide for every scent.

Scope: Flutter front end only (iOS and Android), centred on shop and checkout. The brand, visuals, icons and copy are all original; competitors were studied for features and flows only.

## What the best shopping apps do

The highest-rated apps win on trust, try-before-you-buy and a calm, editorial feel, not on discount banners.

| App | App Store rating | What it does well | What ÀRÀ takes from it |
| --- | --- | --- | --- |
| [Sephora US](https://app.sensortower.com/api/ios/apps/393328150?country=US) | 4.86 from about 2.5M ratings | Membership card and recent orders in widgets, in-store booking, barcode scan for reviews ([listing](https://apps.apple.com/sg/app/id1152899196)) | Orders and member perks one tap away |
| [NET-A-PORTER](https://apps.appfollow.io/ios/net-a-porter-luxury-fashion/318597939?country=ca) | 4.9 from 1,924 ratings (Canada) | Expert curation and editorial stories around the product | Story-led product pages; a calm, magazine-like home |
| [FARFETCH](https://apps.apple.com/app/id906698760) | not shown | Membership rewards, 360° product viewer, paperless returns | 360° bottle view; simple returns |
| [Arvella Fragrance](https://apps.apple.com/app/id6759545719) | 4.9 from 723 ratings | Restock and new-arrival alerts; travel sizes and samples | Sample-first buying and restock alerts |
| [Scento](https://www.scento.com/blog/best-perfume-apps-2026) | 2.4K ratings | Decants with tracked delivery; 76% of paid decants sold were 2 ml (Oct 2025 – Sep 2026) | 2 ml as the default first purchase |
| [The Perfume Shop](https://apps.apple.com/gb/app/id1202206665) | not shown | In-app Fragrance Finder, store locator, reward card scanning | A short scent finder on the way to a bottle |

## Where perfume apps fall short

Perfume brands' own apps set a low bar: most are coupon catalogues, and reviews punish bugs, clutter and rigid returns.

| App | Rating | The weak spot |
| --- | --- | --- |
| [Abdul Samad Al Qurashi](https://apps.appfollow.io/ios/abdul-samad-al-qurashi-perfume/1237078433?country=us) | 4.1 from 1,867 ratings | A US review asks them to "fix the app" ([listing](https://apps.apple.com/us/app/id1237078433?l=en-us)); a UAE review calls the return policy rigid: no return once the outer wrap is opened ([listing](https://apps.apple.com/ae/app/id6475713814)) |
| [Arabian Oud](https://apps.apple.com/jo/app/id1236869089) | not shown | The listing sells discounts, coupons and notifications, not the scents or the house |
| [FragranceNet](https://chrome-stats.com/d/id1083740612) | 3.5 from 1,025 ratings | Discount store with a weak app experience |
| [Parfumo](https://apps.apple.com/app/id1220565521) | not shown | Huge database, but a reviewer calls the interface "horrendous" |
| [Sephora US](https://apple.co/2dp4pau) | 4.86 | Loyal users complain when the layout they learned is changed |

What ÀRÀ does instead: a fast, stable app with one navigation that never moves; stories and scent notes in place of coupon banners; returns rules stated before checkout, with sealed 2 ml samples so nobody has to open a full bottle to decide.

## Market realities: Lagos, Accra, Nairobi

Trust, price of entry, local payments and heat shape every screen.

**Counterfeits are the first worry.** NAFDAC uncovered fake cosmetics worth about ₦3 billion at Lagos's Trade Fair Complex in February 2026 ([Nairametrics](https://nairametrics.com/2026/02/23/nafdac-raids-trade-fair-complex-in-lagos-uncovers-n3bn-fake-cosmetics)), and some fakes now fool experienced sellers ([African Business](https://african.business/2026/05/trade-investment/real-of-fake-inside-nigerias-counterfeit-goods-crisis)). Lagos perfume stores lead with "100% authentic" for this reason ([Finelib directory](https://www.finelib.com/cities/lagos/business/beauty-services/cosmetics-stores/perfumes-and-fragrances)).

**Luxury is a small, fast-moving slice.** Statista puts 94% of Nigerian fragrance spending outside the luxury tier ([BellaNaija](https://www.bellanaija.com/?p=1782740)); the market is forecast to grow 7.2% a year to 2032 ([6Wresearch](https://www.6wresearch.com/industry-report/nigeria-perfume-market)). Niche retail is investing: Seinde Signature has 15 branches and an experiential Lagos store ([allAfrica](https://allafrica.com/stories/202605060575.html)), and Scentified opened at The Legend Hotel Lagos Airport in November 2026 ([allAfrica](https://allafrica.com/stories/202611120149.html)). African fragrance houses such as [Scent of Africa](https://scentofafrica.com/brand) (Ghana) and [Ilé Olomu](https://stele.nyc/collections/ile-olomu) (Nigeria) are gaining attention abroad, and Arabic-style perfumes have gone mainstream in Nigeria ([The Scents Store](https://www.thescentsstore.com/blogs/news-1/best-arabic-perfumes-nigeria)).

**Payments differ by country.** Paystack covers all three countries ([Mctaba](https://mctaba.com/learn/paystack/paystack-by-country-nigeria-ghana-south-africa-kenya-rwanda-cote-d-ivoire)).

| Country | Pay first with | Also offer | Note |
| --- | --- | --- | --- |
| Nigeria | Bank transfer to a one-time account | Verve/Mastercard/Visa cards, USSD ([Mctaba](https://mctaba.com/learn/nigeria/ecommerce-checkout-nigerian-market)) | Cash on delivery is shrinking, from 15% in 2023 to a forecast 9% by 2027 ([Intelpoint](https://intelpoint.co/?p=3566)) |
| Ghana | MTN MoMo (19.3M active users) | Cards; about half of buyers still prefer cash ([EasySell](https://easysellapp.com/blogs/wiki/ghana-ecommerce-mobile-money-cod-shopify-2026)) | Approve-on-phone prompt with PIN |
| Kenya | M-Pesa (STK push) | Cards ([Mctaba](https://mctaba.com/learn/studio/one-checkout-mpesa-momo-cards-africa)) | M-Pesa via Paystack costs 1.5% |

**Heat changes how perfume lasts.** Heat, light and humidity degrade perfume ([Scentbird](https://www.scentbird.com/blog/?p=36769)); heat speeds evaporation, and citrus, aquatic and green families suit hot weather ([Nykaa](https://www.nykaa.com/beauty-blog/why-perfume-doesnt-last-in-heat)). Lagos stores already compete on 24-hour city delivery ([The Scents Store](https://thescentsstore.com/blogs/news-1/why-baccarat-rouge-540-is-so-popular)).

## The ÀRÀ app

**ÀRÀ — Maison de parfum, Lagos.** *Àrà* is Yoruba for a wonder, a marvel, a show of flair. The house makes extraits and eaux de parfum composed for heat, built on African materials: alligator pepper, hibiscus, kola, Kenyan tea, Ghanaian cocoa, frankincense, vetiver and oud. Tagline: *Made for the heat. Worn as a wonder.*

The launch collection used in the designs (names, notes and prices are illustrative; the business sets the real ones):

| Scent | Family | Key notes | Wears best |
| --- | --- | --- | --- |
| Èkó Dusk | Spicy woody | Alligator pepper, bitter orange, vetiver, oud | Evenings, air-con |
| Zobo Silk | Floral musk | Hibiscus, pink pepper, white musk | Day heat |
| Harbour Salt | Fresh aquatic | Sea salt, neroli, cedar | Midday heat |
| Nairobi Rain | Green tea | Kenyan black tea, petrichor, frankincense | Rainy season |
| Kola Velvet | Amber gourmand | Kola nut, Ghanaian cocoa, tonka, amber | Nights out |
| Shea Bloom | White floral | Shea flower, tuberose, sandalwood | Weddings, day |

Sizes: 2 ml sample, 10 ml travel, 50 ml and 100 ml.

**How it beats the originals**

| Where others fall short | ÀRÀ's answer in the app |
| --- | --- |
| Fear of fakes; "100% authentic" is only a claim | **Seal & Verify**: a serial under every cap seal, a scan-to-verify screen, and a certificate on every order |
| Paying full price blind | **Sample first**: 2 ml samples and a 6-vial discovery set, credited in full toward a bottle within 30 days |
| Notes lists that say nothing about Lagos heat | **Heat guide** on every scent: day/night performance, the season it suits, how to store it |
| Card-first checkouts and surprise fees | **Local payments first** (transfer, MoMo, M-Pesa, then cards) and one all-in total in ₦, GH₵ or KSh before payment |
| Vague delivery | **City delivery promise**: Lagos same or next day with a time slot, Accra and Nairobi in 1–2 days, heat-safe packaging, live rider tracking, WhatsApp concierge |
| Coupon clutter, moving menus | **Calm luxury**: five fixed tabs, editorial stories, no banner spam, returns rules shown before checkout |
| Heavy apps on mid-range phones | **Light by design**: fast on mid-range Android, bag kept offline, a data-saver image mode |

## Pages for the front end

There are 30 pages, reached from five fixed tabs: **Maison** (home), **Shop**, **Verify** (the centre seal button), **Bag** and **Me**.

| # | Page | Tab | What it holds |
| --- | --- | --- | --- |
| 1 | Splash | — | Wax seal opens to reveal the ÀRÀ mark |
| 2 | Welcome & city | — | Pick Lagos, Accra or Nairobi, which sets the currency and delivery promise |
| 3 | Sign in | — | Phone number with a one-time code, or Apple/Google; browse as a guest |
| 4 | Maison home | Maison | Editorial hero, "Today in Lagos 33°C, wear Harbour Salt", collection rail, discovery-set banner |
| 5 | Story | Maison | Long-form story about a scent, its materials and the perfumer |
| 6 | Collection | Shop | Grid of scents with family, heat rating and "from ₦" sample price |
| 7 | Filters | Shop | Family, mood, heat, occasion, size, price |
| 8 | Search | Shop | Search by scent, note or mood; recent and popular searches |
| 9 | Product | Shop | 360° bottle, notes, heat guide, sizes 2 ml to 100 ml, authenticity promise, delivery date |
| 10 | Notes & materials | Shop | Top, heart and base notes, with where each material comes from |
| 11 | Reviews | Shop | Verified-buyer reviews with climate and longevity tags |
| 12 | Discovery set builder | Shop | Pick 6 vials; the price becomes credit toward a bottle |
| 13 | Scent Finder quiz | Shop | Five questions: moods, time of day, climate, notes to avoid |
| 14 | Finder results | Shop | Three matches with reasons, "try as a sample" first |
| 15 | Seal scan | Verify | Camera frames the serial under the cap seal |
| 16 | Verified certificate | Verify | Authentic result: batch, fill date, first scan; save to wallet |
| 17 | Verify by code | Verify | Type the serial when the camera can't be used; what to do if it fails |
| 18 | Bag | Bag | Items, sample credit applied, gift wrap toggle, all-in total |
| 19 | Gift wrap & note | Bag | Wrap choice, handwritten-style note, hide prices on the receipt |
| 20 | Delivery | Bag | Address with landmark, city time slot, heat-safe packaging note |
| 21 | Payment method | Bag | Country-first order: transfer, MoMo or M-Pesa, then card |
| 22 | Pay by transfer | Bag | One-time account number, copy button, countdown, auto-confirm |
| 23 | Approve on phone | Bag | MoMo or M-Pesa prompt: "enter your PIN on your phone", with a retry |
| 24 | Order review | Bag | Everything before paying: items, delivery, fees, returns rule |
| 25 | Order confirmed | Bag | Seal stamps shut; order number; tracking and certificate links |
| 26 | Order tracking | Me | Live rider stage, time window, WhatsApp concierge |
| 27 | Me | Me | Orders, certificates, sample credit, wishlist, addresses, concierge |
| 28 | Orders & returns | Me | Order history and a guided return for unopened items |
| 29 | Wishlist & alerts | Me | Saved scents, restock and new-scent alerts |
| 30 | Settings | Me | City and currency, notifications, data saver, language |

Every list also gets its empty, loading, offline and error states, including a failed or expired payment.

## Brand direction

The look is "after-dark Lagos": deep adire indigo, shea ivory and brass, with laterite and hibiscus as warm accents. It is calm and editorial, with no coupon banners. No fragrance house named ÀRÀ turned up in a web search on 9 Dec 2026, but a trademark search in Nigeria, Ghana and Kenya is still needed before launch.

| Colour | Hex | Use |
| --- | --- | --- |
| Adire indigo | #141B30 | Dark backgrounds, hero panels |
| Shea ivory | #F4EEE4 | Light backgrounds, cards |
| Brass | #B8914F | The seal, prices, active icons, focus rings |
| Laterite | #A4482B | Primary buttons (Add to bag, Pay) |
| Hibiscus | #7A1E3A | Gifting, wishlist, special editions |
| Lagoon | #2E6B5E | Verified, success, delivered |
| Stone | #8A8177 | Secondary text, dividers |

**Type.** Display is Bodoni Moda (high-contrast serif) for scent names and headlines. UI is Manrope for body, prices and buttons. Both are free under the Open Font License and are bundled in the app so they work offline.

**Icons: the ÀRÀ Seal set.** About 32 original icons on a 24 px grid, with a 1.5 px rounded line. Each icon carries one small brass lozenge, the "seal dot", taken from the logo. Shapes draw on adire resist-dye lines. Perfume-specific glyphs include the atomiser, a 2 ml vial, the discovery set, the wax seal, a heat sun, a moon, a rain cloud, a gift box, a rider, MoMo/M-Pesa phone approval and a bank-transfer arrow.

**Signature motion**

| Moment | Animation | Where |
| --- | --- | --- |
| Seal | The wax seal cracks open, with a brass glint along the edge | Splash; order confirmed (it stamps shut) |
| Mist | A soft atomiser puff of particles drifts into the Bag tab | Add to bag |
| Note rise | Top, heart and base notes rise in layers as you scroll | Product, Notes & materials |
| Heat shimmer | A gentle heat-haze ripple on the heat gauge, stronger for hotter cities | Heat guide, Maison home |
| Verify sweep | A ring sweeps the seal, then a lagoon-green tick stamps in | Seal scan, Verified certificate |
| Bottle turn | The bottle turns 360° on drag and settles with a spring | Product |
| Countdown | A brass ring counts down the transfer window | Pay by transfer |

Every animation has a still version for users who turn on Reduce Motion. Each one plays in under 1.2 seconds, except the countdown.

## Sources

App listings and ratings

- [Sephora US ratings (Sensor Tower)](https://app.sensortower.com/api/ios/apps/393328150?country=US) · [Sephora App Store listing](https://apps.apple.com/sg/app/id1152899196)
- [NET-A-PORTER ratings (AppFollow)](https://apps.appfollow.io/ios/net-a-porter-luxury-fashion/318597939?country=ca)
- [FARFETCH App Store listing](https://apps.apple.com/app/id906698760)
- [Arvella Fragrance App Store listing](https://apps.apple.com/app/id6759545719)
- [Scento: best perfume apps 2026](https://www.scento.com/blog/best-perfume-apps-2026)
- [The Perfume Shop App Store listing](https://apps.apple.com/gb/app/id1202206665)
- [Abdul Samad Al Qurashi ratings (AppFollow)](https://apps.appfollow.io/ios/abdul-samad-al-qurashi-perfume/1237078433?country=us) · [US listing](https://apps.apple.com/us/app/id1237078433?l=en-us) · [UAE listing](https://apps.apple.com/ae/app/id6475713814)
- [Arabian Oud App Store listing](https://apps.apple.com/jo/app/id1236869089)
- [FragranceNet ratings (Chrome-Stats)](https://chrome-stats.com/d/id1083740612)
- [Parfumo App Store listing](https://apps.apple.com/app/id1220565521)

Market, payments and climate

- [Nairametrics: NAFDAC raid, Lagos Trade Fair Complex](https://nairametrics.com/2026/02/23/nafdac-raids-trade-fair-complex-in-lagos-uncovers-n3bn-fake-cosmetics)
- [African Business: Nigeria's counterfeit goods crisis](https://african.business/2026/05/trade-investment/real-of-fake-inside-nigerias-counterfeit-goods-crisis)
- [Finelib: Lagos perfume stores](https://www.finelib.com/cities/lagos/business/beauty-services/cosmetics-stores/perfumes-and-fragrances)
- [BellaNaija: Africa's new fragrance houses](https://www.bellanaija.com/?p=1782740)
- [6Wresearch: Nigeria perfume market](https://www.6wresearch.com/industry-report/nigeria-perfume-market)
- [allAfrica: Seinde Signature concept store](https://allafrica.com/stories/202605060575.html) · [allAfrica: Scentified at The Legend Hotel](https://allafrica.com/stories/202611120149.html)
- [Scent of Africa](https://scentofafrica.com/brand) · [Ilé Olomu (Stèle)](https://stele.nyc/collections/ile-olomu)
- [The Scents Store: Arabic perfumes in Nigeria](https://www.thescentsstore.com/blogs/news-1/best-arabic-perfumes-nigeria) · [The Scents Store: Lagos delivery](https://thescentsstore.com/blogs/news-1/why-baccarat-rouge-540-is-so-popular)
- [Mctaba: Paystack by country](https://mctaba.com/learn/paystack/paystack-by-country-nigeria-ghana-south-africa-kenya-rwanda-cote-d-ivoire) · [Mctaba: Nigerian checkout](https://mctaba.com/learn/nigeria/ecommerce-checkout-nigerian-market) · [Mctaba: M-Pesa, MoMo and cards](https://mctaba.com/learn/studio/one-checkout-mpesa-momo-cards-africa)
- [Intelpoint: Nigeria payment mix](https://intelpoint.co/?p=3566)
- [EasySell: Ghana mobile money and COD](https://easysellapp.com/blogs/wiki/ghana-ecommerce-mobile-money-cod-shopify-2026)
- [Scentbird: storing perfume](https://www.scentbird.com/blog/?p=36769) · [Nykaa: perfume in heat](https://www.nykaa.com/beauty-blog/why-perfume-doesnt-last-in-heat)
