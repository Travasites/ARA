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
import 'arrival.dart';
import 'bag.dart';
import 'checkout.dart';
import 'discover.dart';
import 'maison.dart';
import 'me.dart';
import 'product.dart';
import 'shop.dart';
import 'states.dart';
import 'verify.dart';

/// Design QA gallery: every screen and state, the icon set and a motion lab.
/// Reached from Settings › For the design team.
class DesignQaScreen extends StatefulWidget {
  const DesignQaScreen({super.key});

  @override
  State<DesignQaScreen> createState() => _DesignQaScreenState();
}

class _DesignQaScreenState extends State<DesignQaScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    const tabs = ['Screens', 'Icons', 'Motion'];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          const AraTopBar(title: 'Design QA'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ChipScroller(children: [
                for (final (i, t) in tabs.indexed) AraChip(t, selected: _tab == i, onTap: () => setState(() => _tab = i)),
              ]),
            ),
          ),
          Expanded(child: [const _ScreensIndex(), const _IconGrid(), const _MotionLab()][_tab]),
        ]),
      ),
    );
  }
}

// ─────────────────────────────── Screens ───────────────────────────────

class _ScreensIndex extends StatelessWidget {
  const _ScreensIndex();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final demoOrder = Order(
      id: 'ÀRÀ-10482',
      placedLabel: 'Today',
      summary: 'Èkó Dusk 50 ml + Discovery set',
      total: 183500,
      city: state.city,
      slotLabel: state.city.fastestSlot,
      stage: OrderStage.confirmed,
      handOverCode: '4827',
    );
    final groups = <(String, List<(String, Widget Function())>)>[
      ('Arrival & Maison', [
        ('1 · Splash', () => const SplashScreen()),
        ('2 · Welcome & city', () => const WelcomeScreen()),
        ('3 · Sign in', () => const SignInScreen()),
        ('4 · Maison home', () => const Scaffold(body: HomeScreen())),
        ('5 · Story', () => const StoryScreen()),
      ]),
      ('Shop', [
        ('6 · Collection', () => const Scaffold(body: CollectionScreen())),
        ('8 · Search', () => const SearchScreen()),
        ('9 · Product', () => const ProductScreen(scentId: 'eko')),
        ('10 · Notes & materials', () => const NotesScreen(scentId: 'eko')),
        ('11 · Reviews', () => const ReviewsScreen(scentId: 'eko')),
        ('12 · Discovery set builder', () => const DiscoverySetScreen()),
        ('13 · Scent Finder quiz', () => const FinderScreen(startAt: 2)),
        ('14 · Finder results', () => const FinderResultsScreen()),
      ]),
      ('Verify', [
        ('15 · Seal scan', () => const SealScanScreen()),
        ('16 · Verified certificate', () => CertificateScreen(result: state.verifySerial('AR7K-Q2M9'))),
        ('16b · Seen elsewhere', () => CertificateScreen(result: state.verifySerial('AR3P-X8L1'))),
        ('16c · Not recognised', () => CertificateScreen(result: state.verifySerial('XXXX-0000'))),
        ('17 · Verify by code', () => const VerifyCodeScreen()),
      ]),
      ('Bag & checkout', [
        ('18 · Bag', () => const Scaffold(body: BagScreen())),
        ('19 · Gift wrap & note', () => const GiftScreen()),
        ('20 · Delivery', () => const DeliveryScreen()),
        ('21 · Payment method', () => const PaymentScreen()),
        ('22 · Pay by transfer', () {
          state.openTransferWindow();
          return const PayTransferScreen();
        }),
        ('23 · Approve on phone', () => const PayPhoneScreen()),
        ('24 · Order review', () => const ReviewScreen()),
        ('25 · Order confirmed', () => ConfirmedScreen(order: demoOrder)),
      ]),
      ('Me', [
        ('26 · Order tracking', () => const TrackingScreen()),
        ('27 · Me', () => const Scaffold(body: MeScreen())),
        ('28 · Orders & returns', () => const OrdersScreen()),
        ('29 · Wishlist & alerts', () => const WishlistScreen()),
        ('30 · Settings', () => const SettingsScreen()),
      ]),
      ('States', [
        ('Empty bag', () => const Scaffold(body: SafeArea(child: SingleChildScrollView(child: EmptyBagState())))),
        ('Loading', () => const Scaffold(body: SafeArea(child: SingleChildScrollView(child: CollectionSkeleton())))),
        ('Offline', () => const Scaffold(body: SafeArea(child: SingleChildScrollView(child: OfflineState())))),
        ('Payment window closed', () => const PaymentClosedScreen()),
      ]),
    ];
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + homeInset(context)),
      children: [
        PaperCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Eyebrow('QA switches'),
            ToggleRow(title: 'Reduce motion', subtitle: 'Still versions of every animation', value: state.reduceMotion, onChanged: (v) => state.setFlag('app.reduceMotion', v)),
            ToggleRow(title: 'Simulate offline', value: state.offline, onChanged: (v) => state.setFlag('qa.offline', v)),
            ToggleRow(
              title: 'Short transfer window',
              subtitle: '20 seconds, to test the closed-window state',
              value: state.transferWindow.inSeconds == 20,
              onChanged: (v) => state.setTransferWindow(v ? const Duration(seconds: 20) : const Duration(minutes: 30)),
            ),
            const SizedBox(height: 12),
            ChipWrap(children: [
              for (final c in City.values) AraChip(c.label, selected: state.city == c, onTap: () => state.setCity(c)),
            ]),
            ChipWrap(children: [
              AraChip('Fill bag', glyph: AraGlyph.bag, onTap: () {
                if (state.bagEmpty) {
                  state.addBottle('eko', Volume.ml50);
                  state.addDiscoverySet(catalog.map((s) => s.id).toList());
                }
              }),
              AraChip('Empty bag', glyph: AraGlyph.close, onTap: () {
                while (!state.bagEmpty) {
                  state.changeQty(0, -999);
                }
              }),
              AraChip('Advance order', glyph: AraGlyph.rider, onTap: state.advanceActiveOrder),
            ]),
          ]),
        ),
        for (final (title, items) in groups) ...[
          const SizedBox(height: 22),
          Eyebrow(title),
          for (final (name, build) in items)
            LinkRow(glyph: AraGlyph.chevron, title: name, onTap: () => Nav.push<void>(context, build(), name: '/qa/$name')),
        ],
        const SizedBox(height: 22),
        AraButton('Open the tabbed app', onPressed: () => Nav.toShell(context)),
      ],
    );
  }
}

// ─────────────────────────────── Icons ───────────────────────────────

class _IconGrid extends StatefulWidget {
  const _IconGrid();

  @override
  State<_IconGrid> createState() => _IconGridState();
}

class _IconGridState extends State<_IconGrid> {
  bool _dark = false;
  double _size = 32;

  @override
  Widget build(BuildContext context) {
    final fg = _dark ? AraColors.ivory : AraColors.ink;
    final accent = _dark ? AraColors.brassLight : AraColors.brass;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          AraChip('On ivory', selected: !_dark, onTap: () => setState(() => _dark = false)),
          const SizedBox(width: 8),
          AraChip('On indigo', selected: _dark, onTap: () => setState(() => _dark = true)),
          Expanded(
            child: Slider.adaptive(activeColor: AraColors.laterite, value: _size, min: 20, max: 48, divisions: 7, label: '${_size.round()} px', onChanged: (v) => setState(() => _size = v)),
          ),
        ]),
      ),
      Expanded(
        child: Container(
          color: _dark ? AraColors.ink : AraColors.ivory,
          child: GridView.count(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + homeInset(context)),
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85 / textGrowth(context),
            children: [
              for (final g in AraGlyph.values)
                Container(
                  decoration: BoxDecoration(
                    color: _dark ? AraColors.ink2 : AraColors.paper,
                    borderRadius: AraRadii.small,
                    border: Border.all(color: _dark ? AraColors.ink2 : AraColors.line),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    AraIcon(g, size: _size, color: fg, accent: accent, semanticLabel: araGlyphLabels[g]),
                    const SizedBox(height: 8),
                    Text(araGlyphLabels[g] ?? g.name, maxLines: 2, textAlign: TextAlign.center, style: AraType.sans(10.5, weight: FontWeight.w600, color: fg)),
                  ]),
                ),
            ],
          ),
        ),
      ),
    ]);
  }
}

// ─────────────────────────────── Motion lab ───────────────────────────────

class _MotionLab extends StatefulWidget {
  const _MotionLab();

  @override
  State<_MotionLab> createState() => _MotionLabState();
}

class _MotionLabState extends State<_MotionLab> {
  int _replay = 0;
  bool _found = false;
  double _temp = 33;
  int _count = 2;
  DateTime _deadline = DateTime.now().add(const Duration(seconds: 90));
  final _from = GlobalKey(debugLabel: 'lab-from');
  final _to = GlobalKey(debugLabel: 'lab-to');

  Widget _card(String n, String title, String spec, Widget stage, {VoidCallback? replay, bool dark = true}) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: PaperCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ClipRRect(
              borderRadius: AraRadii.tile,
              child: Container(height: 220, color: dark ? AraColors.ink : AraColors.paper, alignment: Alignment.center, child: stage),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Eyebrow(n, color: AraColors.brassText),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: AraType.serif(22))),
              if (replay != null) AraButton('Replay', kind: AraButtonKind.subtle, expand: false, height: 38, fontSize: 11, glyph: AraGlyph.refresh, onPressed: replay),
            ]),
            const SizedBox(height: 6),
            BodyText(spec, size: 12.5),
          ]),
        ),
      );

  void _again() => setState(() => _replay++);

  @override
  Widget build(BuildContext context) {
    final eko = scentById('eko');
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + homeInset(context)),
      children: [
        _card('01', 'Seal', '1100 ms emphasized curve, glint 600 ms after · reverse stamp on Order confirmed.',
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              SealReveal(key: ValueKey('r$_replay'), size: 120),
              SealReveal(key: ValueKey('s$_replay'), size: 100, mode: SealMode.stamp),
            ]),
            replay: _again),
        _card('02', 'Mist', '700 ms travel, 40 ms stagger · badge spring 340/16.',
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              IconTap(AraGlyph.atomiser, key: _from, label: 'Spray', size: 48, color: AraColors.ivory,
                  onTap: () => MistFlight.launch(context, from: _from, to: _to, onArrive: () => setState(() => _count++))),
              BagBadge(count: _count, child: AraIcon(AraGlyph.bag, key: _to, size: 48, color: AraColors.ivory)),
            ])),
        _card('03', 'Note rise', '420 ms each, 80 ms stagger, emphasized curve · Reduce motion: 160 ms fade.',
            SizedBox(
              width: 260,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final (i, l) in const [('Top', 0.62, AraColors.notesTop), ('Heart', 0.8, AraColors.notesHeart), ('Base', 1.0, AraColors.brass)].indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: RiseIn(
                      key: ValueKey('n$_replay$i'),
                      index: i,
                      child: FractionallySizedBox(
                        widthFactor: l.$2,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: l.$3, borderRadius: BorderRadius.circular(12)),
                          child: Text(l.$1, textAlign: TextAlign.center, style: AraType.serif(17)),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
            replay: _again,
            dark: false),
        _card('04', 'Heat shimmer', '3.2 s loop · 0 px at 24°C up to 3 px at 35°C. Drag the slider.',
            Stack(children: [
              Positioned.fill(child: HeatShimmer(temperature: _temp)),
              Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AraIcon(AraGlyph.sun, size: 40, color: AraColors.brassLight),
                  Text('${_temp.round()}°C', style: AraType.serif(40, color: AraColors.ivory)),
                  SizedBox(width: 220, child: Slider.adaptive(activeColor: AraColors.laterite, value: _temp, min: 22, max: 36, onChanged: (v) => setState(() => _temp = v))),
                ]),
              ),
            ])),
        _card('05', 'Verify sweep', 'Sweep 2400 ms linear loop · tick spring + haptic on match.',
            VerifySweep(key: ValueKey('v$_replay'), found: _found, size: 170, child: const SizedBox.square(dimension: 110)),
            replay: () => setState(() {
                  _found = !_found;
                  if (!_found) _replay++;
                })),
        _card('06', 'Bottle turn', 'Follows the finger; settle spring 300/22 to four faces. Arrow keys work too.',
            BottleTurn(scent: eko, height: 180), dark: false),
        _card('07', 'Countdown', 'Linear over the window; laterite in the last two minutes. Demo window: 90 s.',
            Container(
              decoration: const BoxDecoration(color: AraColors.ivory, shape: BoxShape.circle),
              padding: const EdgeInsets.all(6),
              child: CountdownRing(key: ValueKey(_deadline), deadline: _deadline, window: const Duration(seconds: 90), size: 180),
            ),
            replay: () => setState(() => _deadline = DateTime.now().add(const Duration(seconds: 90)))),
      ],
    );
  }
}
