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
import 'product.dart';

// ─────────────────────────────── 12 · Discovery set builder ───────────────────────────────

class DiscoverySetScreen extends StatelessWidget {
  const DiscoverySetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final picks = state.discoveryPicks;
    final price = money(discoverySetPrice(state.city), state.city);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(title: 'Discovery set'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SerifTitle('Choose six 2 ml vials', size: 32, height: 1.12),
                  const SizedBox(height: 10),
                  const BodyText('Wear each for a day or two. The set price is credited in full when you buy a 50 ml or 100 ml bottle within 30 days.'),
                  const SizedBox(height: 18),
                  Semantics(
                    label: '${picks.length} of 6 chosen',
                    child: Row(children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: picks.length / 6),
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) => LinearProgressIndicator(value: v, minHeight: 6, color: AraColors.laterite, backgroundColor: AraColors.line),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ExcludeSemantics(child: Text('${picks.length} of 6 chosen', style: AraType.sans(13, weight: FontWeight.w700))),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                    children: [
                      for (final s in catalog)
                        PaperCard(
                          selected: picks.contains(s.id),
                          onTap: () => state.togglePick(s.id),
                          semanticLabel: '${s.name}, ${s.family}',
                          radius: const BorderRadius.all(Radius.circular(20)),
                          padding: const EdgeInsets.all(16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              _Vial(color: s.liquid),
                              const Spacer(),
                              TickDot(on: picks.contains(s.id)),
                            ]),
                            const Spacer(),
                            Text(s.name, style: AraType.serif(17)),
                            const SizedBox(height: 2),
                            Text(s.family, style: AraType.sans(12, color: AraColors.stone)),
                          ]),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AraButton('Fill the rest for me', kind: AraButtonKind.subtle, upper: false, onPressed: picks.length < 6 ? state.fillPicks : null),
                  const SizedBox(height: 18),
                  InfoStrip(
                    glyph: AraGlyph.discovery,
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: 'How the credit works: ', style: AraType.sans(13, weight: FontWeight.w700)),
                      TextSpan(text: 'pay $price now. Buy any 50 ml or 100 ml within 30 days and $price comes off.'),
                    ])),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: StickyBar(
        child: AraButton(
          picks.length == 6 ? 'Add set to bag · $price' : 'Choose ${6 - picks.length} more',
          kind: AraButtonKind.primary,
          onPressed: picks.length == 6
              ? () {
                  state.addDiscoverySet(picks);
                  Nav.goTab(context, Tabs.bag);
                }
              : null,
        ),
      ),
    );
  }
}

class _Vial extends StatelessWidget {
  const _Vial({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 18,
        height: 70,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: AraColors.paper, width: 2),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(9), bottom: Radius.circular(5)),
          boxShadow: const [BoxShadow(color: AraColors.line, spreadRadius: 1)],
        ),
      );
}

// ─────────────────────────────── 13 · Scent Finder ───────────────────────────────

class FinderScreen extends StatefulWidget {
  const FinderScreen({super.key, this.startAt = 0});
  final int startAt;

  @override
  State<FinderScreen> createState() => _FinderScreenState();
}

class _FinderScreenState extends State<FinderScreen> {
  late int _q = widget.startAt;

  void _next() {
    if (_q < finderQuestions.length - 1) {
      setState(() => _q++);
    } else {
      Nav.replace<void>(context, const FinderResultsScreen(), name: '/finder-results');
    }
  }

  void _back() {
    if (_q == 0) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _q--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = finderQuestions[_q];
    final chosen = state.answers(_q);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          AraTopBar(
            title: 'Question ${_q + 1} of ${finderQuestions.length}',
            backGlyph: AraGlyph.close,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: AraMotionDurations.switcher(context),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(a), child: child),
              ),
              child: ListView(
                key: ValueKey(_q),
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  StepBar(step: _q + 1, of: finderQuestions.length),
                  const SizedBox(height: 34),
                  SerifTitle(q.title, size: 32),
                  const SizedBox(height: 10),
                  BodyText(q.hint),
                  const SizedBox(height: 22),
                  for (final o in q.options) ...[
                    ChoiceTile(
                      title: o.$2,
                      subtitle: o.$3,
                      selected: chosen.contains(o.$1),
                      minHeight: 70,
                      onTap: () => state.toggleAnswer(_q, o.$1),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: BottomActions(children: [
        Row(children: [
          Expanded(child: AraButton('Back', kind: AraButtonKind.subtle, onPressed: _back)),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: AraButton(_q == finderQuestions.length - 1 ? 'See my matches' : 'Next', onPressed: chosen.isEmpty ? null : _next),
          ),
        ]),
      ]),
    );
  }
}

/// Short helper so the quiz switcher respects Reduce motion.
abstract final class AraMotionDurations {
  static Duration switcher(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Duration(milliseconds: reduced || (AppScope.maybeRead(context)?.reduceMotion ?? false) ? 0 : 260);
  }
}

// ─────────────────────────────── 14 · Finder results ───────────────────────────────

class FinderResultsScreen extends StatelessWidget {
  const FinderResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final matches = state.finderMatches();
    final best = matches.first;
    final three = money(bottlePrice(state.city, Volume.ml2) * 3, state.city);
    void open(String id) => Nav.push<void>(context, ProductScreen(scentId: id), name: '/product');
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const AraTopBar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Eyebrow('Your Scent Finder results', color: AraColors.brassText),
                  const SizedBox(height: 8),
                  SerifTitle(best.scent.day >= 4 ? 'Three scents for bright, hot days' : 'Three scents for warm evenings', size: 32, height: 1.12),
                  const SizedBox(height: 12),
                  Wrap(spacing: 6, runSpacing: 6, children: [for (final c in state.finderChips) AraChip(c, height: 28)]),
                  const SizedBox(height: 18),
                  RiseIn(
                    child: PressScaleCard(
                      onTap: () => open(best.scent.id),
                      label: 'Best match, ${best.percent} percent: ${best.scent.name}',
                      child: IndigoPanel(
                        padding: const EdgeInsets.all(20),
                        patternOpacity: 0.08,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Eyebrow('Best match · ${best.percent}%', color: AraColors.brassLight),
                                const SizedBox(height: 10),
                                Text(best.scent.name, style: AraType.serif(32, color: AraColors.ivory, height: 1.05)),
                                const SizedBox(height: 8),
                                Text(best.scent.keyNotes, style: AraType.sans(13, color: AraColors.ivorySoft, height: 1.5)),
                              ]),
                            ),
                            AraBottle(best.scent, height: 200, shadow: false),
                          ]),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: Color(0x4DD4B47A)),
                          const SizedBox(height: 14),
                          Text(best.reason, style: AraType.sans(13, color: const Color(0xFFE9E1D2), height: 1.5)),
                        ]),
                      ),
                    ),
                  ),
                  for (final (i, m) in matches.skip(1).indexed)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: RiseIn(
                        index: i + 1,
                        child: PaperCard(
                          onTap: () => open(m.scent.id),
                          semanticLabel: '${m.percent} percent match: ${m.scent.name}',
                          padding: const EdgeInsets.all(14),
                          child: Row(children: [
                            Container(
                              width: 70,
                              height: 84,
                              decoration: BoxDecoration(color: AraColors.ivory, borderRadius: AraRadii.small),
                              alignment: Alignment.center,
                              child: AraBottle(m.scent, height: 76, label: false, shadow: false),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Eyebrow('${m.percent}% match', color: AraColors.brassText),
                                const SizedBox(height: 4),
                                Text(m.scent.name, style: AraType.serif(19)),
                                const SizedBox(height: 4),
                                BodyText(m.reason, size: 12.5, height: 1.45),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  PaperCard(
                    color: AraColors.sand,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const SerifTitle('Try all three first', size: 21),
                      const SizedBox(height: 6),
                      BodyText('Three 2 ml samples for $three. Every ${state.city.currencyName.toLowerCase()} is credited to the bottle you choose.', size: 13.5, color: AraColors.warm),
                      const SizedBox(height: 14),
                      AraButton('Add 3 samples to bag', kind: AraButtonKind.primary, onPressed: () {
                        state.addSamples(matches.map((m) => m.scent.id));
                        Nav.goTab(context, Tabs.bag);
                      }),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  AraButton('Retake the quiz', kind: AraButtonKind.quiet, upper: false, onPressed: () {
                    state.resetFinder();
                    Nav.replace<void>(context, const FinderScreen(), name: '/finder');
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A large tappable card (used for hero results).
class PressScaleCard extends StatelessWidget {
  const PressScaleCard({super.key, required this.child, required this.onTap, required this.label});
  final Widget child;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => PaperCard(
        onTap: onTap,
        semanticLabel: label,
        padding: EdgeInsets.zero,
        color: Colors.transparent,
        radius: const BorderRadius.all(Radius.circular(26)),
        child: child,
      );
}
