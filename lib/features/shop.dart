import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/catalog.dart';
import '../data/city.dart';
import '../motion/routes.dart';
import '../motion/signature.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'discover.dart';
import 'product.dart';
import 'states.dart';

/// Filters chosen in the Filters sheet.
@immutable
class ShopFilter {
  const ShopFilter({this.families = const {}, this.moments = const {}, this.samplesOnly = false});
  final Set<String> families;
  final Set<String> moments;
  final bool samplesOnly;

  bool get isEmpty => families.isEmpty && moments.isEmpty;

  bool matches(Scent s) =>
      (families.isEmpty || families.any(s.traits.contains)) && (moments.isEmpty || moments.any(s.traits.contains));
}

const _familyOptions = <String, String>{
  'Fresh aquatic': 'fresh',
  'Floral musk': 'floral',
  'White floral': 'floral',
  'Spicy woody': 'woody',
  'Amber gourmand': 'amber',
  'Green tea': 'green',
};
const _momentOptions = <String, String>{'Day heat': 'day', 'Air-con office': 'office', 'Evenings': 'night', 'Rainy season': 'rain'};

// ─────────────────────────────── 6 · Collection ───────────────────────────────

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  String _family = 'All';
  ShopFilter _filter = const ShopFilter();
  bool _heatFirst = true;
  bool _loading = true;
  Timer? _load;

  @override
  void initState() {
    super.initState();
    // Simulated first load so the skeleton state is visible in the demo.
    _load = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _load?.cancel();
    super.dispose();
  }

  List<Scent> get _visible {
    final fam = shopFamilies[_family] ?? const <String>{};
    final list = catalog.where((s) => (fam.isEmpty || fam.any(s.traits.contains)) && _filter.matches(s)).toList();
    if (_heatFirst) list.sort((a, b) => b.day.compareTo(a.day));
    return list;
  }

  Future<void> _openFilters() async {
    final f = await showAraSheet<ShopFilter>(context, (_) => FiltersSheet(initial: _filter));
    if (f != null && mounted) setState(() => _filter = f);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final visible = _visible;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: Row(children: [
                const SizedBox(width: 20),
                const Expanded(child: SerifTitle('Shop', size: 30)),
                IconTap(AraGlyph.search, label: 'Search', onTap: () => Nav.push<void>(context, const SearchScreen(), name: '/search')),
                BagBadgeless(
                  active: !_filter.isEmpty,
                  child: IconTap(AraGlyph.filter, label: _filter.isEmpty ? 'Filters' : 'Filters, on', onTap: _openFilters),
                ),
                const SizedBox(width: 8),
              ]),
            ),
          ),
          if (state.offline)
            const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.fromLTRB(20, 0, 20, 8), child: OfflineBanner()),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final f in shopFamilies.keys) ...[
                    AraChip(f, selected: _family == f, onTap: () => setState(() => _family = f)),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Row(children: [
                Expanded(child: Text('${visible.length} scents · Extrait and eau de parfum', style: AraType.sans(13, color: AraColors.stone))),
                AraChip(_heatFirst ? 'Best for the heat' : 'Collection order', glyph: AraGlyph.thermo, background: AraColors.ivory, onTap: () => setState(() => _heatFirst = !_heatFirst)),
              ]),
            ),
          ),
          if (_loading)
            const SliverToBoxAdapter(child: CollectionSkeleton())
          else if (visible.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
                child: Column(children: [
                  const SerifTitle('No scents match', size: 24, align: TextAlign.center),
                  const SizedBox(height: 8),
                  const BodyText('Try fewer filters, or let the Scent Finder suggest three.', align: TextAlign.center),
                  const SizedBox(height: 16),
                  AraButton('Clear filters', kind: AraButtonKind.subtle, onPressed: () => setState(() {
                        _filter = const ShopFilter();
                        _family = 'All';
                      })),
                ]),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 22,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.62,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => RiseIn(
                    index: i,
                    child: ScentCard(
                      scent: visible[i],
                      onTap: () => Nav.push<void>(context, ProductScreen(scentId: visible[i].id), name: '/product'),
                    ),
                  ),
                  childCount: visible.length,
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 32),
              child: InfoStrip(
                glyph: AraGlyph.discovery,
                tone: StripTone.ink,
                onTap: () => Nav.push<void>(context, const DiscoverySetScreen(), name: '/discovery'),
                trailing: const AraIcon(AraGlyph.chevron, size: 20, color: AraColors.ivory),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Not sure yet? Try all six', style: AraType.sans(15, weight: FontWeight.w700, color: AraColors.ivory)),
                  const SizedBox(height: 3),
                  Text('Discovery set ${money(discoverySetPrice(state.city), state.city)}, credited to your first bottle.',
                      style: AraType.sans(12.5, color: AraColors.ivorySoft)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small brass dot on the filter button while filters are on.
class BagBadgeless extends StatelessWidget {
  const BagBadgeless({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        child,
        if (active)
          const Positioned(
            top: 8,
            right: 8,
            child: SizedBox(width: 8, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: AraColors.laterite, shape: BoxShape.circle))),
          ),
      ]);
}

// ─────────────────────────────── 7 · Filters ───────────────────────────────

class FiltersSheet extends StatefulWidget {
  const FiltersSheet({super.key, required this.initial});
  final ShopFilter initial;

  @override
  State<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<FiltersSheet> {
  late final Set<String> _fam = {...widget.initial.families};
  late final Set<String> _mom = {...widget.initial.moments};
  final Set<String> _occasion = {};
  final Set<Volume> _sizes = {Volume.ml2};
  RangeValues _price = const RangeValues(0, 1);

  ShopFilter get _current => ShopFilter(families: _fam, moments: _mom);

  Widget _group(String title, Iterable<String> items, bool Function(String) on, void Function(String) tap) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Eyebrow(title),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final t in items) AraChip(t, selected: on(t), onTap: () => setState(() => tap(t)))]),
        ]),
      );

  void _flip<T>(Set<T> s, T v) {
    if (!s.remove(v)) s.add(v);
  }

  @override
  Widget build(BuildContext context) {
    final city = AppScope.of(context).city;
    final count = catalog.where(_current.matches).length;
    final lo = bottlePrice(city, Volume.ml2), hi = bottlePrice(city, Volume.ml100);
    final pLo = (lo + (hi - lo) * _price.start).round(), pHi = (lo + (hi - lo) * _price.end).round();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 10, 0),
        child: Row(children: [
          const Expanded(child: SerifTitle('Filter scents', size: 26)),
          IconTap(AraGlyph.close, label: 'Close', onTap: () => Navigator.of(context).pop()),
        ]),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
          children: [
            _group('Family', _familyOptions.keys, (t) => _fam.contains(_familyOptions[t]), (t) => _flip(_fam, _familyOptions[t]!)),
            _group('Wears best', _momentOptions.keys, (t) => _mom.contains(_momentOptions[t]), (t) => _flip(_mom, _momentOptions[t]!)),
            _group('Occasion', const ['Everyday', 'Work', 'Weddings', 'Nights out', 'Gifting'], _occasion.contains, (t) => _flip(_occasion, t)),
            _group('Size', [for (final v in Volume.values) v == Volume.ml2 ? '2 ml sample' : (v == Volume.ml10 ? '10 ml travel' : v.label)],
                (t) => _sizes.any((v) => t.startsWith(v.label)), (t) => _flip(_sizes, Volume.values.firstWhere((v) => t.startsWith(v.label)))),
            const SizedBox(height: 16),
            Row(children: [
              const Expanded(child: Eyebrow('Price')),
              Text('${money(pLo, city)} – ${money(pHi, city)}', style: AraType.sans(13, weight: FontWeight.w700)),
            ]),
            RangeSlider(
              values: _price,
              onChanged: (v) => setState(() => _price = v),
              semanticFormatterCallback: (v) => money((lo + (hi - lo) * v).round(), city),
            ),
          ],
        ),
      ),
      BottomActions(children: [
        Row(children: [
          Expanded(
            child: AraButton('Clear', kind: AraButtonKind.subtle, onPressed: () => setState(() {
                  _fam.clear();
                  _mom.clear();
                  _occasion.clear();
                  _price = const RangeValues(0, 1);
                })),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: AraButton('Show $count ${count == 1 ? 'scent' : 'scents'}', onPressed: () => Navigator.of(context).pop(_current)),
          ),
        ]),
      ]),
    ]);
  }
}

// ─────────────────────────────── 8 · Search ───────────────────────────────

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initial = ''});
  final String initial;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _q = TextEditingController(text: widget.initial);
  final _recent = ['oud', 'Zobo Silk', 'fresh for work'];

  static const _moods = {
    'Cool after a long day': 'fresh',
    'Office in air-con': 'office',
    'Wedding guest': 'floral',
    'Date night': 'night',
    'Rainy Sunday': 'rain',
  };
  static const _notes = [
    (AraGlyph.flame, 'Alligator pepper'),
    (AraGlyph.flower, 'Hibiscus'),
    (AraGlyph.leaf, 'Kenyan tea'),
    (AraGlyph.amber, 'Cocoa'),
    (AraGlyph.drop, 'Sea salt'),
    (AraGlyph.flame, 'Oud'),
  ];

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  List<Scent> _results(String q) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return const [];
    final trait = _moods.entries.where((e) => e.key.toLowerCase() == t).map((e) => e.value).firstOrNull;
    return catalog.where((s) {
      if (trait != null) return s.traits.contains(trait);
      final hay = '${s.name} ${s.family} ${s.keyNotes} ${s.wearsBest} ${s.traits.join(' ')}'.toLowerCase();
      return t.split(RegExp(r'\s+')).every(hay.contains);
    }).toList();
  }

  void _set(String v) {
    _q.text = v;
    _q.selection = TextSelection.collapsed(offset: v.length);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final results = _results(_q.text);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
              child: Row(children: [
                IconTap(AraGlyph.back, label: 'Back', onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _q,
                    autofocus: widget.initial.isEmpty,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    style: AraType.sans(16),
                    decoration: InputDecoration(
                      hintText: 'Scent, note or mood',
                      hintStyle: AraType.sans(16, color: AraColors.stone),
                      prefixIcon: const Padding(padding: EdgeInsets.all(14), child: AraIcon(AraGlyph.search, size: 20)),
                      suffixIcon: _q.text.isEmpty ? null : IconTap(AraGlyph.close, label: 'Clear search', size: 18, onTap: () => _set('')),
                      filled: true,
                      fillColor: AraColors.paper,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: AraColors.line)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: AraColors.ink, width: 1.5)),
                    ),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_q.text.trim().isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Eyebrow(results.isEmpty ? 'No matches for “${_q.text.trim()}”' : 'Matches for “${_q.text.trim()}”'),
                    for (final s in results)
                      PressScaleRow(
                        onTap: () => Nav.push<void>(context, ProductScreen(scentId: s.id), name: '/product'),
                        label: '${s.name}, ${s.family}',
                        child: Row(children: [
                          Container(
                            width: 52,
                            height: 60,
                            decoration: BoxDecoration(color: AraColors.paper, borderRadius: BorderRadius.circular(12)),
                            alignment: Alignment.center,
                            child: AraBottle(s, height: 54, label: false, shadow: false),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(s.name, style: AraType.serif(17)),
                              Text('${s.family} · ${s.wearsBest}', style: AraType.sans(12.5, color: AraColors.stone)),
                            ]),
                          ),
                          const AraIcon(AraGlyph.chevron, size: 18),
                        ]),
                      ),
                    if (results.isEmpty) ...[
                      const SizedBox(height: 12),
                      const BodyText('Try a note like “tea” or “pepper”, or a mood below.'),
                    ],
                  ],
                  const SizedBox(height: 26),
                  const Eyebrow('Recent'),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [for (final r in _recent) AraChip(r, glyph: AraGlyph.clock, onTap: () => _set(r))]),
                  const SizedBox(height: 26),
                  const Eyebrow('Search by mood'),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [for (final m in _moods.keys) AraChip(m, background: AraColors.ivory, onTap: () => _set(m))]),
                  const SizedBox(height: 26),
                  const Eyebrow('Search by note'),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [for (final (g, n) in _notes) AraChip(n, glyph: g, onTap: () => _set(n))]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
