import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/catalog.dart';
import '../data/city.dart';
import '../motion/signature.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'discover.dart';
import 'me.dart';
import 'product.dart';
import 'shop.dart';

/// Today's weather line per city. PLACEHOLDER: wire to a weather source later.
({double temp, String line, String scentId, String advice}) todayFor(City city) => switch (city) {
      City.lagos => (temp: 33.0, line: 'Today in Lagos · 33°C, humid', scentId: 'harbour', advice: 'Fresh aquatics stay bright in the heat.'),
      City.accra => (temp: 31.0, line: 'Today in Accra · 31°C, sunny', scentId: 'zobo', advice: 'Tart florals stay light through the afternoon.'),
      City.nairobi => (temp: 24.0, line: 'Today in Nairobi · 24°C, showers', scentId: 'rain', advice: 'Green tea and first rain suit a cool, wet day.'),
    };

// ─────────────────────────────── 4 · Maison home ───────────────────────────────

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final today = todayFor(state.city);
    final hero = scentById('eko');
    void open(String id) => Nav.push<void>(context, ProductScreen(scentId: id), name: '/product');

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: 32 + homeInset(context)),
        children: [
          SizedBox(
            height: 52,
            child: Row(children: [
              const SizedBox(width: 20),
              const SealMark(size: 30, semanticLabel: null),
              const SizedBox(width: 8),
              Expanded(child: Semantics(header: true, child: Text('ÀRÀ', style: AraType.serif(17, letterSpacing: 4.8)))),
              IconTap(AraGlyph.search, label: 'Search', onTap: () => Nav.push<void>(context, const SearchScreen(), name: '/search')),
              IconTap(AraGlyph.heart, label: 'Wishlist', onTap: () => Nav.push<void>(context, const WishlistScreen(), name: '/wishlist')),
              const SizedBox(width: 12),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: IndigoPanel(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 470),
                child: Stack(
                  children: [
                    Positioned(right: -6, bottom: 6, child: RiseIn(index: 2, child: AraBottle(hero, height: 300))),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Eyebrow('New · Extrait de parfum', color: AraColors.brassLight),
                          const SizedBox(height: 12),
                          Text('Èkó\nDusk', style: AraType.serif(40, color: AraColors.ivory, height: 1.05)),
                          const SizedBox(height: 12),
                          SizedBox(width: 170, child: Text(hero.tagline, style: AraType.sans(14, color: const Color(0xFFE9E1D2), height: 1.5))),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: 160,
                            child: AraButton('Discover', kind: AraButtonKind.light, height: 46, fontSize: 12.5, onPressed: () => open(hero.id)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PaperCard(
              onTap: () => open(today.scentId),
              semanticLabel: '${today.line}. Wear ${scentById(today.scentId).name} by day.',
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: AraRadii.card,
                child: Stack(
                  children: [
                    Positioned.fill(child: HeatShimmer(temperature: today.temp, color: AraColors.laterite, opacity: 0.18)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
                      child: Row(children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(color: AraColors.heatTint, borderRadius: BorderRadius.circular(16)),
                          alignment: Alignment.center,
                          child: AraIcon(today.temp >= 28 ? AraGlyph.sun : AraGlyph.rain, size: 28, color: AraColors.laterite),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Eyebrow(today.line, color: AraColors.brassText),
                              const SizedBox(height: 4),
                              Text('Wear ${scentById(today.scentId).name} by day', style: AraType.sans(15, weight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(today.advice, style: AraType.sans(12.5, color: AraColors.stone)),
                            ],
                          ),
                        ),
                        const AraIcon(AraGlyph.chevron, size: 20, color: AraColors.stone),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader('The collection', action: 'View all', onAction: () => state.tab.value = Tabs.shop),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 262),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final (i, s) in catalog.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  RiseIn(index: i, child: ScentCard(scent: s, width: 158, onTap: () => open(s.id))),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PaperCard(
              color: AraColors.sand,
              radius: const BorderRadius.all(Radius.circular(24)),
              padding: const EdgeInsets.all(22),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: ExcludeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (i, h) in [86.0, 96.0, 80.0, 92.0, 84.0, 98.0].indexed) ...[
                            if (i > 0) const SizedBox(width: 6),
                            Container(
                              width: 14,
                              height: h,
                              decoration: BoxDecoration(
                                color: catalog[i].liquid,
                                border: Border.all(color: AraColors.paper, width: 2),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(7), bottom: Radius.circular(4)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Sample first', color: AraColors.brassText),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 250,
                        child: SerifTitle('Six scents, 2 ml each. Your ${money(discoverySetPrice(state.city), state.city)} comes back.', size: 24),
                      ),
                      const SizedBox(height: 10),
                      const SizedBox(
                        width: 200,
                        child: BodyText('Wear them for a week. The full set price is credited to a full bottle within 30 days.', size: 13.5, color: AraColors.warm),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 190,
                        child: AraButton('Build my set', height: 46, fontSize: 12.5,
                            onPressed: () => Nav.push<void>(context, const DiscoverySetScreen(), name: '/discovery')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SerifTitle('Find your signature', size: 26),
                const SizedBox(height: 14),
                PaperCard(
                  onTap: () => Nav.push<void>(context, const FinderScreen(), name: '/finder'),
                  semanticLabel: 'Scent Finder. Five questions, three matches.',
                  child: Row(children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(color: AraColors.ink, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: const AraIcon(AraGlyph.atomiser, size: 26, color: AraColors.ivory),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Scent Finder', style: AraType.sans(15, weight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('Five questions, three matches, try as samples.', style: AraType.sans(13, color: AraColors.stone)),
                      ]),
                    ),
                    const AraIcon(AraGlyph.chevron, size: 20),
                  ]),
                ),
                const SizedBox(height: 30),
                const SerifTitle('From the maison', size: 26),
                const SizedBox(height: 14),
                _StoryTeaser(onTap: () => Nav.push<void>(context, const StoryScreen(), name: '/story')),
                const SizedBox(height: 28),
                Row(
                  children: [
                    for (final (i, t) in const [(AraGlyph.seal, 'Sealed & verifiable'), (AraGlyph.rider, 'Heat-safe delivery'), (AraGlyph.returns, 'Easy returns, unopened')].indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                          decoration: BoxDecoration(color: AraColors.paper, borderRadius: BorderRadius.circular(16), border: Border.all(color: AraColors.line)),
                          child: Column(children: [
                            AraIcon(t.$1, size: 22),
                            const SizedBox(height: 8),
                            Text(t.$2, textAlign: TextAlign.center, style: AraType.sans(11.5, weight: FontWeight.w600, height: 1.35)),
                          ]),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryTeaser extends StatelessWidget {
  const _StoryTeaser({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PaperCard(
        onTap: onTap,
        color: Colors.transparent,
        padding: EdgeInsets.zero,
        semanticLabel: 'Story: The hibiscus behind Zobo Silk',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IndigoPanel(
              color: AraColors.hibiscus,
              patternColor: AraColors.ivory,
              patternOpacity: 0.12,
              radius: AraRadii.card,
              child: SizedBox(
                height: 200,
                width: double.infinity,
                child: Stack(children: [
                  Positioned(right: 20, bottom: -10, child: AraBottle(scentById('zobo'), height: 190, label: false, shadow: false)),
                ]),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 14, 4, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Eyebrow('Materials · 4 min read', color: AraColors.brassText),
                SizedBox(height: 6),
                SerifTitle('The hibiscus behind Zobo Silk, from the market to the bottle', size: 21, height: 1.25),
              ]),
            ),
          ],
        ),
      );
}

// ─────────────────────────────── 5 · Story ───────────────────────────────

class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final city = AppScope.of(context).city;
    final s = scentById('zobo');
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          IndigoPanel(
            color: AraColors.hibiscus,
            patternColor: AraColors.ivory,
            patternOpacity: 0.12,
            radius: BorderRadius.zero,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: 470 + top),
              child: Stack(alignment: Alignment.bottomLeft, children: [
                Positioned(right: 24, bottom: -14, child: RiseIn(child: AraBottle(s, height: 250, shadow: false))),
                // The title sits at the bottom and pushes the panel taller when the text is large.
                Padding(
                  padding: EdgeInsets.fromLTRB(24, top + 60, 24, 30),
                  child: const SizedBox(
                    width: 190,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Eyebrow('Materials', color: Color(0xFFF1C9D3)),
                      SizedBox(height: 10),
                      SerifTitle('The hibiscus behind Zobo Silk', size: 34, color: AraColors.ivory, height: 1.08),
                    ]),
                  ),
                ),
                Positioned(
                  top: top,
                  left: 8,
                  right: 8,
                  child: Row(children: [
                    IconTap(AraGlyph.back, label: 'Back', color: AraColors.ivory, onTap: () => Navigator.of(context).maybePop()),
                    const Spacer(),
                    IconTap(AraGlyph.share, label: 'Share', color: AraColors.ivory, onTap: () => showNote(context, 'Shares this story in the live app.')),
                  ]),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('By the ÀRÀ perfume studio · 4 min read', style: AraType.sans(12.5, color: AraColors.stone)),
                const SizedBox(height: 20),
                Text(
                  'Zobo is the deep-red hibiscus drink sold chilled on every Lagos street. We wanted its tart, cooling brightness in a perfume.',
                  style: AraType.serif(22, italic: true, height: 1.4),
                ),
                const SizedBox(height: 18),
                const BodyText(
                  'Dried hibiscus has almost no smell on its own, so the scent is built around it: pink pepper for the sparkle you taste first, a soft rose accord for the petals, and clean white musk that stays close to the skin in humid air.',
                  size: 15.5,
                  color: AraColors.body,
                  height: 1.7,
                ),
                const SizedBox(height: 26),
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('In the bottle', color: AraColors.brassText),
                      const SizedBox(height: 12),
                      for (final (i, label) in const ['Top', 'Heart', 'Base'].indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(children: [
                            SizedBox(width: 64, child: Eyebrow(label)),
                            Expanded(child: Text(s.notesFor(i), style: AraType.sans(14.5, weight: FontWeight.w600))),
                          ]),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const BodyText(
                  'It was composed to be worn in the day heat: light at first spray, and still soft by late afternoon. For evenings, layer it over Kola Velvet.',
                  size: 15.5,
                  color: AraColors.body,
                  height: 1.7,
                ),
                const SizedBox(height: 26),
                const SerifTitle('How to wear it', size: 24),
                const SizedBox(height: 12),
                for (final (g, t) in const [
                  (AraGlyph.atomiser, 'Two sprays on pulse points, not on clothes in direct sun.'),
                  (AraGlyph.sun, 'Best from morning to late afternoon in 28–34°C.'),
                  (AraGlyph.thermo, 'Store below 25°C, away from windows and the car.'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      AraIcon(g, size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(t, style: AraType.sans(14.5, height: 1.5))),
                    ]),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: StickyBar(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(s.name, style: AraType.serif(18)),
              Text('Sample ${money(bottlePrice(city, Volume.ml2, s.id), city)} · 50 ml ${money(bottlePrice(city, Volume.ml50, s.id), city)}',
                  style: AraType.sans(12.5, color: AraColors.stone)),
            ]),
          ),
          AraButton('Shop the scent', kind: AraButtonKind.primary, expand: false, fontSize: 12.5,
              onPressed: () => Nav.push<void>(context, ProductScreen(scentId: s.id), name: '/product')),
        ]),
      ),
    );
  }
}
