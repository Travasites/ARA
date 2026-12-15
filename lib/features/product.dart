import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/catalog.dart';
import '../data/city.dart';
import '../motion/bottle_turn.dart';
import '../motion/signature.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'me.dart';

// ─────────────────────────────── 9 · Product ───────────────────────────────

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.scentId});
  final String scentId;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final _bagKey = GlobalKey(debugLabel: 'product-bag');
  final _addKey = GlobalKey(debugLabel: 'product-add');
  final _sampleKey = GlobalKey(debugLabel: 'product-sample');
  Volume _size = Volume.ml50;
  int _face = 0;

  Scent get _scent => scentById(widget.scentId);

  void _add(GlobalKey from, Volume v) {
    final state = AppScope.read(context);
    final s = _scent;
    MistFlight.launch(context, from: from, to: _bagKey, onArrive: () {
      state.addBottle(s.id, v);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('${s.name} ${v.label} added to your bag'),
          action: SnackBarAction(label: 'View bag', textColor: AraColors.brassLight, onPressed: () => Nav.goTab(context, Tabs.bag)),
        ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    final s = _scent;
    final soldOut = s.soldOut.contains(_size.label);
    final top = MediaQuery.paddingOf(context).top;
    final saved = state.isSaved(s.id);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Hero: 3D bottle on paper.
          Container(
            color: AraColors.paper,
            padding: EdgeInsets.only(top: top),
            child: Column(children: [
              Row(children: [
                const SizedBox(width: 8),
                IconTap(AraGlyph.back, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                const Spacer(),
                AraIconAccent(
                  color: saved ? AraColors.laterite : AraColors.brass,
                  child: IconTap(AraGlyph.heart, label: saved ? 'Remove from wishlist' : 'Save to wishlist', color: saved ? AraColors.laterite : null, onTap: () => state.toggleSaved(s.id)),
                ),
                IconTap(AraGlyph.share, label: 'Share', onTap: () {}),
                BagBadge(
                  count: state.bagCount,
                  offset: const Offset(2, 2),
                  child: IconTap(AraGlyph.bag, key: _bagKey, label: 'Bag, ${state.bagCount} items', onTap: () => Nav.goTab(context, Tabs.bag)),
                ),
                const SizedBox(width: 8),
              ]),
              const SizedBox(height: 6),
              BottleTurn(scent: s, height: 340, onFace: (f) => setState(() => _face = f)),
              const SizedBox(height: 10),
              ExcludeSemantics(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _face ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(color: i == _face ? AraColors.ink : AraColors.line, borderRadius: BorderRadius.circular(3)),
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const AraIcon(AraGlyph.refresh, size: 15, color: AraColors.stone),
                const SizedBox(width: 6),
                Text('Drag to turn the bottle', style: AraType.sans(12, weight: FontWeight.w600, color: AraColors.stone)),
              ]),
              const SizedBox(height: 18),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow('${s.concentration} · ${s.family}', color: AraColors.brassText),
                const SizedBox(height: 8),
                SerifTitle(s.name, size: 40),
                const SizedBox(height: 6),
                BodyText(s.keyNotes, size: 15),
                const SizedBox(height: 4),
                PressScaleRow(
                  minHeight: 40,
                  label: '${s.rating} stars from ${s.reviewCount} reviews. Open reviews.',
                  onTap: () => Nav.push<void>(context, ReviewsScreen(scentId: s.id), name: '/reviews'),
                  child: Row(children: [
                    const StarRow(size: 15),
                    const SizedBox(width: 6),
                    Text('${s.rating} · ${s.reviewCount} reviews', style: AraType.sans(13, weight: FontWeight.w700)),
                    const Spacer(),
                    const AraIcon(AraGlyph.chevron, size: 16, color: AraColors.stone),
                  ]),
                ),
                const SizedBox(height: 18),
                const Eyebrow('Size'),
                const SizedBox(height: 10),
                Row(children: [
                  for (final (i, v) in Volume.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: PaperCard(
                        selected: v == _size,
                        onTap: () => setState(() => _size = v),
                        semanticLabel: '${v.label}, ${money(bottlePrice(city, v), city)}${s.soldOut.contains(v.label) ? ', sold out' : ''}',
                        radius: const BorderRadius.all(Radius.circular(16)),
                        color: v == _size ? AraColors.ink : AraColors.paper,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        child: Column(children: [
                          Text(v.label, style: AraType.sans(15, weight: FontWeight.w700, color: v == _size ? AraColors.ivory : AraColors.ink)),
                          const SizedBox(height: 3),
                          Text(s.soldOut.contains(v.label) ? 'Sold out' : money(bottlePrice(city, v), city),
                              style: AraType.sans(11.5, color: v == _size ? AraColors.ivorySoft : AraColors.stone)),
                        ]),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 10),
                Text('Buy the 2 ml first: its price is credited to a full bottle within 30 days.', style: AraType.sans(12.5, color: AraColors.stone, height: 1.45)),
                const SizedBox(height: 18),
                InfoStrip(
                  glyph: AraGlyph.seal,
                  tone: StripTone.lagoon,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Sealed and verifiable. ', style: AraType.sans(13, weight: FontWeight.w700, color: AraColors.lagoonDeep)),
                    const TextSpan(text: "A serial sits under the cap seal. Scan it in the app to confirm it's genuine."),
                  ])),
                ),
                const SizedBox(height: 10),
                InfoStrip(
                  glyph: AraGlyph.rider,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '${city.label}: ', style: AraType.sans(13, weight: FontWeight.w700)),
                    TextSpan(text: '${city.productDelivery}. Packed heat-safe.'),
                  ])),
                ),
                const SizedBox(height: 32),
                const SerifTitle('Heat guide', size: 26),
                const SizedBox(height: 14),
                PaperCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: AraRadii.card,
                    child: Stack(children: [
                      Positioned(left: 0, right: 0, top: 0, height: 90, child: HeatShimmer(temperature: 33, color: AraColors.laterite, opacity: 0.14)),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _heatRow(AraGlyph.sun, 'Day heat', s.day),
                          const SizedBox(height: 14),
                          _heatRow(AraGlyph.moon, 'Evening', s.night),
                          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: AraColors.line)),
                          BodyText(s.heatAdvice, size: 13),
                          const SizedBox(height: 8),
                          Text('Wears best: ${s.wearsBest}', style: AraType.sans(12.5, weight: FontWeight.w700)),
                        ]),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 32),
                SectionHeader('Notes & materials', action: 'See all', onAction: () => Nav.push<void>(context, NotesScreen(scentId: s.id), name: '/notes')),
                const SizedBox(height: 14),
                Row(children: [
                  for (final (i, layer) in const [('Top', AraColors.notesTop, AraColors.ink), ('Heart', AraColors.notesHeart, AraColors.ink), ('Base', AraColors.ink, AraColors.ivory)].indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: RiseIn(
                        index: i,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 108),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                          decoration: BoxDecoration(color: layer.$2, borderRadius: AraRadii.tile),
                          child: Column(children: [
                            Text(layer.$1.toUpperCase(), style: AraType.eyebrow(color: layer.$3).copyWith(fontSize: 10)),
                            const SizedBox(height: 8),
                            Text(s.notesFor(i), textAlign: TextAlign.center, style: AraType.serif(15, color: layer.$3, height: 1.3)),
                          ]),
                        ),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 32),
                const SerifTitle('Pairs well with', size: 26),
                const SizedBox(height: 14),
                Row(children: [
                  for (final (i, p) in catalog.where((x) => x.id != s.id).take(2).indexed) ...[
                    if (i > 0) const SizedBox(width: 16),
                    Expanded(
                      child: ScentCard(scent: p, onTap: () => Nav.replace<void>(context, ProductScreen(scentId: p.id), name: '/product')),
                    ),
                  ],
                ]),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: StickyBar(
        child: Row(children: [
          SizedBox(
            width: 116,
            child: AraButton('Sample', key: _sampleKey, kind: AraButtonKind.outline, glyph: AraGlyph.vial, fontSize: 12, padding: 10,
                onPressed: () => _add(_sampleKey, Volume.ml2)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: soldOut
                ? AraButton(state.flag('alert.restock') ? 'We’ll alert you' : 'Alert me when back', kind: AraButtonKind.ink,
                    onPressed: () => Nav.push<void>(context, const WishlistScreen(), name: '/wishlist'))
                : AraButton('Add to bag · ${money(bottlePrice(city, _size), city)}', key: _addKey, kind: AraButtonKind.primary, fontSize: 13, padding: 12,
                    onPressed: () => _add(_addKey, _size)),
          ),
        ]),
      ),
    );
  }

  Widget _heatRow(AraGlyph g, String label, int level) => Row(children: [
        AraIcon(g, size: 22),
        const SizedBox(width: 12),
        SizedBox(width: 92, child: Text(label, style: AraType.sans(13.5, weight: FontWeight.w600))),
        HeatDots(level: level),
      ]);
}

// ─────────────────────────────── 10 · Notes & materials ───────────────────────────────

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key, required this.scentId});
  final String scentId;

  @override
  Widget build(BuildContext context) {
    final s = scentById(scentId);
    const layers = [
      ('Top', 'First 15 minutes', AraColors.notesTop, AraColors.ink, 0.62),
      ('Heart', '1 to 3 hours', AraColors.notesHeart, AraColors.ink, 0.80),
      ('Base', '4 hours and after', AraColors.ink, AraColors.ivory, 1.0),
    ];
    final mats = [s.top, s.heart, s.base];
    var rise = 0;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const AraTopBar(title: 'Notes & materials'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow('${s.name} · ${s.family}', color: AraColors.brassText),
                  const SizedBox(height: 8),
                  const SerifTitle('How it unfolds on skin', size: 30),
                  const SizedBox(height: 20),
                  for (final (i, l) in layers.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: RiseIn(
                        index: i,
                        child: FractionallySizedBox(
                          widthFactor: l.$5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                            decoration: BoxDecoration(color: l.$3, borderRadius: AraRadii.small),
                            child: Column(children: [
                              Text(l.$1, style: AraType.serif(19, color: l.$4)),
                              Text(l.$2, style: AraType.sans(11.5, weight: FontWeight.w600, color: l.$4.withValues(alpha: 0.85))),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  for (final (i, l) in layers.indexed) ...[
                    const SizedBox(height: 20),
                    Eyebrow('${l.$1} notes'),
                    for (final m in mats[i])
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: RiseIn(
                          index: 3 + rise++,
                          child: PaperCard(
                            radius: const BorderRadius.all(Radius.circular(20)),
                            padding: const EdgeInsets.all(16),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(color: AraColors.ivory, borderRadius: AraRadii.small),
                                alignment: Alignment.center,
                                child: AraIcon(m.glyph, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(m.name, style: AraType.serif(18)),
                                  const SizedBox(height: 4),
                                  BodyText(m.about, size: 13.5),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 22),
                  const BodyText('Full ingredient list and allergens are printed on the box and listed under Product details.', size: 12.5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────── 11 · Reviews ───────────────────────────────

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key, required this.scentId});
  final String scentId;

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  String _tag = 'All';
  final Set<int> _helpful = {};

  @override
  Widget build(BuildContext context) {
    final s = scentById(widget.scentId);
    final list = sampleReviews.where((r) => _tag == 'All' || r.tags.contains(_tag)).toList();
    const bars = [(5, 0.82), (4, 0.12), (3, 0.04), (2, 0.01), (1, 0.01)];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            AraTopBar(title: 'Reviews · ${s.name}'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                PaperCard(
                  child: Row(children: [
                    Column(children: [
                      Text('${s.rating}', style: AraType.serif(46, height: 1)),
                      const SizedBox(height: 6),
                      const StarRow(size: 13),
                      const SizedBox(height: 4),
                      Text('${s.reviewCount} reviews', style: AraType.sans(11.5, color: AraColors.stone)),
                    ]),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(children: [
                        for (final (n, p) in bars)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(children: [
                              SizedBox(width: 12, child: Text('$n', style: AraType.sans(12, color: AraColors.stone))),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(value: p, minHeight: 6, color: AraColors.brass, backgroundColor: AraColors.line),
                                ),
                              ),
                            ]),
                          ),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 10),
                Text('Only buyers with a verified bottle or sample can review.', style: AraType.sans(12, color: AraColors.stone)),
                const SizedBox(height: 14),
                SizedBox(
                  height: 36,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final t in const ['All', 'Lasts in heat', 'Office-safe', 'Compliments', 'Evening']) ...[
                      AraChip(t, selected: _tag == t, onTap: () => setState(() => _tag = t)),
                      const SizedBox(width: 8),
                    ],
                  ]),
                ),
                for (final (i, r) in list.indexed)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: RiseIn(
                      index: i,
                      child: PaperCard(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            StarRow(stars: r.stars, size: 14),
                            const Spacer(),
                            Container(
                              height: 24,
                              padding: const EdgeInsets.symmetric(horizontal: 9),
                              decoration: BoxDecoration(color: AraColors.lagoonTint, borderRadius: BorderRadius.circular(999)),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                const AraIcon(AraGlyph.seal, size: 13, color: AraColors.lagoonDeep),
                                const SizedBox(width: 4),
                                Text('Verified buyer', style: AraType.sans(11, weight: FontWeight.w700, color: AraColors.lagoonDeep)),
                              ]),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          Text(r.title, style: AraType.serif(18)),
                          const SizedBox(height: 6),
                          BodyText(r.text, size: 14, color: AraColors.body, height: 1.55),
                          const SizedBox(height: 12),
                          Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                            _meta(AraGlyph.pin, r.where),
                            _meta(AraGlyph.thermo, 'Worn at ${r.temp}'),
                            Text(r.size, style: AraType.sans(11.5, weight: FontWeight.w600, color: AraColors.stone)),
                          ]),
                          AraButton(_helpful.contains(i) ? 'Marked helpful' : 'Helpful', kind: AraButtonKind.quiet, upper: false, expand: false, height: 44, fontSize: 12.5,
                              glyph: _helpful.contains(i) ? AraGlyph.check : null, onPressed: () => setState(() => _helpful.add(i))),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Write a review', onPressed: () => Nav.push<void>(context, const OrdersScreen(), name: '/orders')),
      ]),
    );
  }

  Widget _meta(AraGlyph g, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        AraIcon(g, size: 14, color: AraColors.stone),
        const SizedBox(width: 4),
        Text(t, style: AraType.sans(11.5, weight: FontWeight.w600, color: AraColors.stone)),
      ]);
}
