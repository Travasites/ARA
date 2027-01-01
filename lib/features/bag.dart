import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/city.dart';
import '../motion/routes.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'checkout.dart';
import 'states.dart';

// ─────────────────────────────── 18 · Bag ───────────────────────────────

class BagScreen extends StatelessWidget {
  const BagScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    final header = SizedBox(
      height: 56,
      child: Row(children: [
        const SizedBox(width: 20),
        const Expanded(child: SerifTitle('Bag', size: 30)),
        if (!state.bagEmpty) Text('${state.bagCount} ${state.bagCount == 1 ? 'item' : 'items'}', style: AraType.sans(13, color: AraColors.stone)),
        const SizedBox(width: 20),
      ]),
    );

    if (state.offline) {
      return SafeArea(
        bottom: false,
        child: ListView(padding: EdgeInsets.only(bottom: 24 + homeInset(context)), children: [header, const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: OfflineBanner()), const OfflineState()]),
      );
    }
    if (state.bagEmpty) {
      return SafeArea(
        bottom: false,
        child: ListView(padding: EdgeInsets.only(bottom: 24 + homeInset(context)), children: [header, const EmptyBagState()]),
      );
    }

    final credits = state.appliedCredits;
    return SafeArea(
      bottom: false,
      child: Column(children: [
        header,
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [
              if (state.freeDelivery)
                InfoStrip(
                  glyph: AraGlyph.rider,
                  tone: StripTone.lagoon,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Free delivery over ${money(city.freeDeliveryOver, city)}. ', style: AraType.sans(13, weight: FontWeight.w700, color: AraColors.lagoonDeep)),
                    const TextSpan(text: 'You qualify.'),
                  ])),
                )
              else
                InfoStrip(
                  glyph: AraGlyph.rider,
                  tone: StripTone.heat,
                  child: Text('Add ${money(city.freeDeliveryOver - state.afterCredit, city)} more for free delivery.'),
                ),
              for (final (i, line) in state.bag.indexed)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AraColors.line))),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 84,
                      height: 100,
                      decoration: BoxDecoration(color: AraColors.paper, borderRadius: BorderRadius.circular(16), border: Border.all(color: AraColors.line)),
                      alignment: Alignment.center,
                      child: line.kind == LineKind.bottle
                          ? AraBottle(line.scent!, height: 88, shadow: false)
                          : const AraIcon(AraGlyph.discovery, size: 40),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(line.title, style: AraType.serif(18)),
                        const SizedBox(height: 3),
                        Text(line.subtitle, style: AraType.sans(12.5, color: AraColors.stone)),
                        const SizedBox(height: 12),
                        // Side by side; the price moves under the stepper when large text needs the room.
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              QtyStepper(
                                qty: line.qty,
                                itemName: line.title,
                                onMinus: () => state.changeQty(i, -1),
                                onPlus: () => state.changeQty(i, 1),
                              ),
                              Text(money(line.unitPrice(city) * line.qty, city), style: AraType.sans(15, weight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ]),
                ),
              const SizedBox(height: 16),
              if (credits.isNotEmpty) ...[
                InfoStrip(
                  glyph: AraGlyph.vial,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Sample credit applied. ', style: AraType.sans(13, weight: FontWeight.w700)),
                    TextSpan(text: credits.map((c) => '${c.label} from ${c.from}').join(', ')),
                  ])),
                ),
                const SizedBox(height: 10),
              ] else if (state.credits.isNotEmpty) ...[
                InfoStrip(
                  glyph: AraGlyph.vial,
                  tone: StripTone.heat,
                  child: Text('You have ${state.credits.length} sample ${state.credits.length == 1 ? 'credit' : 'credits'}. Add a 50 ml or 100 ml bottle to use it.'),
                ),
                const SizedBox(height: 10),
              ],
              InfoStrip(
                glyph: AraGlyph.gift,
                onTap: () => Nav.push<void>(context, const GiftScreen(), name: '/gift'),
                trailing: const AraIcon(AraGlyph.chevron, size: 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(state.gift.enabled ? 'Gift: ${state.gift.wrap.label}' : 'Make it a gift', style: AraType.sans(13.5, weight: FontWeight.w700)),
                  Text(state.gift.enabled ? (state.gift.note.isEmpty ? 'No note yet' : '“${state.gift.note}”') : 'Wrap, a note, and no prices on the receipt',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AraType.sans(12.5, color: AraColors.stone)),
                ]),
              ),
              const SizedBox(height: 10),
              AraButton('Add a gift card or code', kind: AraButtonKind.subtle, upper: false, glyph: AraGlyph.plus,
                  onPressed: () => showAraSheet<void>(context, (_) => const _CodeEntrySheet(), heightFactor: 0.5)),
              const SizedBox(height: 20),
              const _Totals(),
              Text('Taxes included. No fees are added at payment.', style: AraType.sans(12, color: AraColors.stone)),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 12 + homeInset(context)),
          child: AraButton('Checkout · ${money(state.total, city)}', kind: AraButtonKind.primary,
              onPressed: () => startCheckout(context)),
        ),
      ]),
    );
  }
}

/// Subtotal, credit, delivery, wrap and the all-in total.
class _Totals extends StatelessWidget {
  const _Totals();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    return Column(children: [
      LineRow('Subtotal', money(state.subtotal, city)),
      if (state.creditApplied > 0) LineRow('Sample credit', money(-state.creditApplied, city), valueColor: AraColors.lagoon),
      LineRow('Delivery · ${state.slot.titleFor(city)}', state.deliveryFee == 0 ? 'Free' : money(state.deliveryFee, city)),
      if (state.gift.enabled) LineRow('Gift wrap', state.wrapFee == 0 ? 'Free' : money(state.wrapFee, city)),
      const LineRow('Heat-safe packaging', 'Included'),
      const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1, color: AraColors.line)),
      TweenAnimationBuilder<double>(
        tween: Tween(end: state.total.toDouble()),
        duration: CountUp.duration(context),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => LineRow('Total', money(v.round(), city), strong: true),
      ),
    ]);
  }
}

/// Count-up duration for totals (0 under Reduce motion).
abstract final class CountUp {
  static Duration duration(BuildContext context) {
    final reduced = (MediaQuery.maybeDisableAnimationsOf(context) ?? false) || (AppScope.maybeRead(context)?.reduceMotion ?? false);
    return reduced ? Duration.zero : const Duration(milliseconds: 420);
  }
}

class _CodeEntrySheet extends StatefulWidget {
  const _CodeEntrySheet();

  @override
  State<_CodeEntrySheet> createState() => _CodeEntrySheetState();
}

class _CodeEntrySheetState extends State<_CodeEntrySheet> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  // No codes have been issued yet, so none can be valid.
  void _apply() => setState(() => _error = _code.text.trim().isEmpty ? 'Enter your code first.' : 'We don’t recognise this code. Check the card and try again.');

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: ListView(children: [
          const SerifTitle('Gift card or code', size: 26),
          const SizedBox(height: 16),
          AraField(label: 'Code', hint: 'e.g. ARA-GIFT-2026', controller: _code, maxLength: 40, textCapitalization: TextCapitalization.characters, autofocus: true, onSubmitted: (_) => _apply()),
          if (_error case final e?) ...[
            const SizedBox(height: 10),
            Semantics(liveRegion: true, child: Text(e, style: AraType.sans(13, weight: FontWeight.w600, color: AraColors.laterite))),
          ],
          const SizedBox(height: 24),
          AraButton('Apply', onPressed: _apply),
        ]),
      );
}

// ─────────────────────────────── 19 · Gift wrap & note ───────────────────────────────

class GiftScreen extends StatefulWidget {
  const GiftScreen({super.key});

  @override
  State<GiftScreen> createState() => _GiftScreenState();
}

class _GiftScreenState extends State<GiftScreen> {
  late GiftOptions _g = AppScope.read(context).gift.copyWith(enabled: true);
  late final TextEditingController _note = TextEditingController(text: _g.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final city = AppScope.of(context).city;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(title: 'Gift wrap & note'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Eyebrow('Wrap'),
                const SizedBox(height: 10),
                Row(children: [
                  for (final (i, w) in GiftWrap.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: PaperCard(
                        selected: _g.wrap == w,
                        onTap: () => setState(() => _g = _g.copyWith(wrap: w)),
                        semanticLabel: '${w.label}, ${w.free ? 'free' : money(city.paidWrap, city)}',
                        radius: AraRadii.tile,
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            height: 56,
                            decoration: BoxDecoration(
                              color: Color(w.argb),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AraColors.line),
                            ),
                            alignment: Alignment.bottomCenter,
                            child: Container(height: 10, decoration: BoxDecoration(color: AraColors.brass.withValues(alpha: 0.55), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(11)))),
                          ),
                          const SizedBox(height: 10),
                          Text(w.label, style: AraType.sans(13, weight: FontWeight.w700)),
                          Text(w.free ? 'Free' : money(city.paidWrap, city), style: AraType.sans(11.5, color: AraColors.stone)),
                        ]),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 24),
                AraField(
                  label: 'Your note',
                  hint: 'Happy birthday, Tolu…',
                  controller: _note,
                  maxLines: 3,
                  maxLength: 140,
                  onChanged: (v) => setState(() => _g = _g.copyWith(note: v)),
                ),
                const SizedBox(height: 8),
                PaperCard(
                  padding: const EdgeInsets.all(22),
                  child: Stack(children: [
                    const Positioned(right: 0, top: 0, child: SealMark(size: 40, semanticLabel: null)),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Eyebrow('Card preview', color: AraColors.brassText),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.only(right: 50),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            _g.note.isEmpty ? 'Your words, in our hand.' : _g.note,
                            key: ValueKey(_g.note.isEmpty),
                            style: AraType.serif(20, italic: true, height: 1.45, color: _g.note.isEmpty ? AraColors.stone : AraColors.ink),
                          ),
                        ),
                      ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 16),
                ToggleRow(title: 'Hide prices', subtitle: 'Receipt and box show no prices', value: _g.hidePrices, onChanged: (v) => setState(() => _g = _g.copyWith(hidePrices: v))),
                ToggleRow(title: 'Send to someone else', subtitle: 'Add their name, phone and address', value: _g.sendToSomeoneElse, onChanged: (v) => setState(() => _g = _g.copyWith(sendToSomeoneElse: v))),
                ToggleRow(title: 'Deliver on a date', subtitle: 'Choose a day up to 30 days ahead', value: _g.deliverOnDate, onChanged: (v) => setState(() => _g = _g.copyWith(deliverOnDate: v))),
                const SizedBox(height: 16),
                AraButton('Remove gift options', kind: AraButtonKind.quiet, upper: false, onPressed: () {
                  AppScope.read(context).updateGift(const GiftOptions());
                  Navigator.of(context).maybePop();
                }),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Save gift details', onPressed: () {
          AppScope.read(context).updateGift(_g);
          Navigator.of(context).maybePop();
        }),
      ]),
    );
  }
}
