import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../app/nav.dart';
import '../data/city.dart';
import '../motion/routes.dart';
import '../motion/signature.dart';
import '../services/services.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../theme/motion.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'arrival.dart';
import 'bag.dart';
import 'me.dart';
import 'states.dart';

/// Places the order and shows Order confirmed above the tabs. Returns false,
/// with a message on screen, if it didn't go through; the bag is kept.
Future<bool> completeOrder(BuildContext context) async {
  final state = AppScope.read(context);
  if (state.placing) return false;
  final nav = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final order = await state.submitOrder();
    if (!nav.mounted) return true;
    nav.pushAndRemoveUntil(
      AraRoute<void>(builder: (_) => ConfirmedScreen(order: order), settings: const RouteSettings(name: '/confirmed')),
      (r) => r.settings.name == Nav.shellName || r.isFirst,
    ).ignore();
    return true;
  } on AraFailure catch (f) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(f.message)));
    return false;
  }
}

/// Opens checkout, asking a guest to sign in first.
Future<void> startCheckout(BuildContext context) async {
  final state = AppScope.read(context);
  if (state.live && !state.signedIn) {
    final ok = await Nav.push<bool>(context, const SignInScreen(returnAfter: true), name: '/sign-in');
    if (ok != true || !context.mounted) return;
  }
  await Nav.push<void>(context, const DeliveryScreen(), name: '/delivery');
}

/// Edits where orders go. Closes with true once saved.
class AddressSheet extends StatefulWidget {
  const AddressSheet({super.key});

  @override
  State<AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<AddressSheet> {
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _landmark = TextEditingController();
  bool _filled = false;
  bool _busy = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final state = AppScope.read(context);
    _phone.text = state.phone;
    _address.text = state.addressLines;
    _landmark.text = state.landmark;
  }

  @override
  void dispose() {
    _phone.dispose();
    _address.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_address.text.trim().length < 5) {
      setState(() => _error = 'Enter your street and area.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppScope.read(context).saveDetails(phone: _phone.text.trim(), address: _address.text.trim(), landmark: _landmark.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } on AraFailure catch (f) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = f.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const SerifTitle('Delivery address', size: 26),
          const SizedBox(height: 18),
          AraField(label: 'Address', hint: 'House, street and area', controller: _address, maxLines: 3, maxLength: 300, textCapitalization: TextCapitalization.words, autofill: const [AutofillHints.fullStreetAddress]),
          const SizedBox(height: 14),
          AraField(label: 'Landmark', hint: 'e.g. Blue gate after the pharmacy', controller: _landmark, maxLength: 120),
          const SizedBox(height: 14),
          AraField(label: 'Phone for the rider', hint: AppScope.of(context).city.phoneHint, controller: _phone, maxLength: 30, keyboardType: TextInputType.phone, autofill: const [AutofillHints.telephoneNumber]),
          if (_error case final message?) ...[
            const SizedBox(height: 14),
            Semantics(liveRegion: true, child: InfoStrip(glyph: AraGlyph.info, tone: StripTone.laterite, child: Text(message))),
          ],
          const SizedBox(height: 22),
          AraButton(_busy ? 'Saving…' : 'Save address', onPressed: _busy ? null : _save),
        ],
      );
}

/// Opens the address sheet, or says why the shared demo's address is fixed.
Future<bool> editAddress(BuildContext context) async {
  final state = AppScope.read(context);
  if (!state.live) {
    await Nav.push<void>(context, const SettingsScreen(), name: '/settings');
    return false;
  }
  if (state.isSharedDemo) {
    showNote(context, AraProblem.demoLocked.message);
    return false;
  }
  return await showAraSheet<bool>(context, (_) => const AddressSheet(), heightFactor: 0.8) ?? false;
}

// ─────────────────────────────── 20 · Delivery ───────────────────────────────

class DeliveryScreen extends StatelessWidget {
  const DeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(title: 'Delivery'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const StepBar(step: 1, of: 3, label: 'Step 1 of 3 · Delivery'),
                const SizedBox(height: 22),
                const Eyebrow('Deliver to'),
                const SizedBox(height: 10),
                PaperCard(
                  selected: true,
                  radius: const BorderRadius.all(Radius.circular(20)),
                  padding: const EdgeInsets.all(16),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const AraIcon(AraGlyph.pin, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(state.addressTitle, style: AraType.sans(14, weight: FontWeight.w700)),
                        Text(state.addressLines.isEmpty ? 'No address yet' : state.addressLines, maxLines: 6, overflow: TextOverflow.ellipsis, style: AraType.sans(14, height: 1.5)),
                        if (state.landmark.isNotEmpty) Text('Landmark: ${state.landmark}', style: AraType.sans(13, color: AraColors.stone, height: 1.5)),
                      ]),
                    ),
                    AraButton(state.addressLines.isEmpty ? 'Add' : 'Edit', kind: AraButtonKind.quiet, upper: false, expand: false, height: 36, fontSize: 13, onPressed: () => editAddress(context)),
                  ]),
                ),
                if (!state.live) const SizedBox(height: 10),
                if (!state.live) AraButton('Add another address', kind: AraButtonKind.subtle, upper: false, glyph: AraGlyph.plus, onPressed: () => showNote(context, 'You can save one address for now.')),
                const SizedBox(height: 26),
                const Eyebrow('When'),
                const SizedBox(height: 10),
                for (final s in DeliverySlot.values) ...[
                  ChoiceTile(
                    title: s.titleFor(city),
                    subtitle: s.detailFor(city),
                    selected: state.slot == s,
                    showTick: false,
                    trailing: Text(
                      state.afterCredit >= city.freeDeliveryOver || s == DeliverySlot.collect ? 'Free' : money(city.deliveryFee, city),
                      style: AraType.sans(13.5, weight: FontWeight.w700),
                    ),
                    onTap: () => state.setSlot(s),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                InfoStrip(
                  glyph: AraGlyph.thermo,
                  tone: StripTone.heat,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Packed for the heat. ', style: AraType.sans(13, weight: FontWeight.w700, color: AraColors.heatDeep)),
                    const TextSpan(text: 'Insulated box with a cooling pack. Riders hand it over in person and never leave it in the sun.'),
                  ])),
                ),
                const SizedBox(height: 22),
                if (state.isSharedDemo)
                  const InfoStrip(glyph: AraGlyph.info, child: Text('You’re using the shared demo account, so orders go to this sample address and notes aren’t kept.'))
                else
                  AraField(label: 'Note for the rider', hint: 'e.g. Call when at the gate', maxLength: 300, onChanged: (v) => state.riderNote = v),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Continue to payment', onPressed: () async {
          if (state.needsAddress && !await editAddress(context)) return;
          if (context.mounted) await Nav.push<void>(context, const PaymentScreen(), name: '/payment');
        }),
      ]),
    );
  }
}

// ─────────────────────────────── 21 · Payment method ───────────────────────────────

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  static AraGlyph glyphFor(PayKind k) => switch (k) {
        PayKind.transfer => AraGlyph.transfer,
        PayKind.phone => AraGlyph.phoneOk,
        PayKind.card => AraGlyph.card,
        PayKind.ussd => AraGlyph.phoneOk,
      };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    final methods = state.payMethods;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(title: 'Payment'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const StepBar(step: 2, of: 3, label: 'Step 2 of 3 · Payment'),
                const SizedBox(height: 18),
                const SerifTitle('How would you like to pay?', size: 28),
                const SizedBox(height: 6),
                BodyText('Shown in the order most people in ${city.label} choose.', size: 13.5),
                const SizedBox(height: 16),
                for (final (i, m) in methods.indexed) ...[
                  ChoiceTile(
                    title: m.title,
                    subtitle: m.detail,
                    selected: state.paymentIndex == i,
                    minHeight: 74,
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: AraColors.ivory, borderRadius: AraRadii.small),
                      alignment: Alignment.center,
                      child: AraIcon(glyphFor(m.kind), size: 24),
                    ),
                    trailing: m.popular
                        ? const SmallBadge(label: 'Popular', color: AraColors.lagoonDeep, background: AraColors.lagoonTint)
                        : null,
                    onTap: () => state.setPayment(i),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                const InfoStrip(
                  glyph: AraGlyph.lock,
                  child: Text('Payments are processed by a licensed payment partner. ÀRÀ never sees or stores your card number or PIN.'),
                ),
                const SizedBox(height: 18),
                LineRow('Total to pay', money(state.total, city), strong: true),
                Text('The same total on every method. No card or transfer fees.', style: AraType.sans(12, color: AraColors.stone)),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Review order', onPressed: () => Nav.push<void>(context, const ReviewScreen(), name: '/review')),
      ]),
    );
  }
}

// ─────────────────────────────── 24 · Order review ───────────────────────────────

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  void _pay(BuildContext context) {
    final state = AppScope.read(context);
    switch (state.payMethod.kind) {
      case PayKind.transfer:
        state.openTransferWindow();
        Nav.push<void>(context, const PayTransferScreen(), name: '/pay-transfer');
      case PayKind.phone:
        Nav.push<void>(context, const PayPhoneScreen(), name: '/pay-phone');
      case PayKind.card:
        showAraSheet<void>(context, (_) => const _CardSheet(), heightFactor: 0.72);
      case PayKind.ussd:
        showAraSheet<void>(context, (_) => const _UssdSheet(), heightFactor: 0.55);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    Widget section(String title, Widget body, VoidCallback onChange) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: PaperCard(
            radius: const BorderRadius.all(Radius.circular(20)),
            padding: const EdgeInsets.fromLTRB(18, 10, 10, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Eyebrow(title)),
                AraButton('Change', kind: AraButtonKind.quiet, upper: false, expand: false, height: 36, fontSize: 13, onPressed: onChange),
              ]),
              body,
            ]),
          ),
        );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(title: 'Review order'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const StepBar(step: 3, of: 3, label: 'Step 3 of 3 · Review'),
                section(
                  'Items',
                  Column(children: [
                    for (final l in state.bag)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [
                          Container(
                            width: 44,
                            height: 52,
                            decoration: BoxDecoration(color: AraColors.ivory, borderRadius: BorderRadius.circular(10)),
                            alignment: Alignment.center,
                            child: l.kind == LineKind.bottle
                                ? AraBottle(l.scent!, height: 48, shadow: false)
                                : const AraIcon(AraGlyph.discovery, size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(l.qty > 1 ? '${l.title} × ${l.qty}' : l.title, style: AraType.sans(14, weight: FontWeight.w700)),
                              Text(l.subtitle, style: AraType.sans(12.5, color: AraColors.stone)),
                            ]),
                          ),
                          Text(money(l.unitPrice(city) * l.qty, city), style: AraType.sans(14, weight: FontWeight.w700)),
                        ]),
                      ),
                  ]),
                  () => Nav.goTab(context, Tabs.bag),
                ),
                section(
                  'Delivery',
                  Text.rich(TextSpan(style: AraType.sans(14, height: 1.55), children: [
                    TextSpan(text: state.slot.titleFor(city), style: AraType.sans(14, weight: FontWeight.w700)),
                    TextSpan(text: ' · ${state.deliveryFee == 0 ? 'Free' : money(state.deliveryFee, city)}${state.addressLines.isEmpty ? '' : '\n${state.addressLines.replaceAll('\n', ', ')}'}'),
                  ])),
                  () => Navigator.of(context).popUntil((r) => r.settings.name == '/delivery' || r.isFirst),
                ),
                if (state.gift.enabled)
                  section(
                    'Gift',
                    Text.rich(TextSpan(style: AraType.sans(14, height: 1.55), children: [
                      TextSpan(text: '${state.gift.wrap.label} wrap${state.gift.hidePrices ? ' · prices hidden' : ''}'),
                      if (state.gift.note.isNotEmpty) TextSpan(text: '\n“${state.gift.note}”', style: AraType.serif(15, italic: true)),
                    ])),
                    () => Nav.push<void>(context, const GiftScreen(), name: '/gift'),
                  ),
                section(
                  'Payment',
                  Row(children: [
                    AraIcon(PaymentScreen.glyphFor(state.payMethod.kind), size: 22),
                    const SizedBox(width: 10),
                    Expanded(child: Text(state.payMethod.title, style: AraType.sans(14, weight: FontWeight.w700))),
                  ]),
                  () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 12),
                PaperCard(
                  radius: const BorderRadius.all(Radius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  child: Column(children: [
                    LineRow('Subtotal', money(state.subtotal, city)),
                    if (state.creditApplied > 0) LineRow('Sample credit', money(-state.creditApplied, city), valueColor: AraColors.lagoon),
                    LineRow('Delivery', state.deliveryFee == 0 ? 'Free' : money(state.deliveryFee, city)),
                    if (state.gift.enabled) LineRow('Gift wrap', state.wrapFee == 0 ? 'Free' : money(state.wrapFee, city)),
                    const Divider(height: 12, color: AraColors.line),
                    LineRow('Total', money(state.total, city), strong: true),
                  ]),
                ),
                const SizedBox(height: 12),
                InfoStrip(
                  glyph: AraGlyph.returns,
                  tone: StripTone.heat,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'Returns: ', style: AraType.sans(13, weight: FontWeight.w700, color: AraColors.heatDeep)),
                    const TextSpan(text: "sealed, unused bottles within 14 days of delivery. Samples, and bottles with a broken seal, can't be returned."),
                  ])),
                ),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Pay ${money(state.total, city)}', kind: AraButtonKind.primary, glyph: AraGlyph.lock, onPressed: state.bagEmpty ? null : () => _pay(context)),
      ]),
    );
  }
}

/// Payments are not part of this demo, so every payment screen says so.
class _DemoPaymentNote extends StatelessWidget {
  const _DemoPaymentNote();

  @override
  Widget build(BuildContext context) => const InfoStrip(
        glyph: AraGlyph.info,
        tone: StripTone.heat,
        child: Text('This is a demo. Don’t send money: the order goes through when you press the button.'),
      );
}

class _CardSheet extends StatelessWidget {
  const _CardSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(children: [
        const SerifTitle('Pay by card', size: 26),
        const SizedBox(height: 6),
        const BodyText('Card details go to our payment partner. ÀRÀ never sees or stores your card number.', size: 13),
        const SizedBox(height: 18),
        // The live demo has no card fields, so nobody can type a real card number into it.
        if (state.live)
          const _DemoPaymentNote()
        else ...const [
          AraField(label: 'Card number', hint: '0000 0000 0000 0000', keyboardType: TextInputType.number),
          SizedBox(height: 12),
          Row(children: [
            Expanded(child: AraField(label: 'Expiry', hint: 'MM/YY', keyboardType: TextInputType.datetime)),
            SizedBox(width: 12),
            Expanded(child: AraField(label: 'CVC', hint: '000', keyboardType: TextInputType.number)),
          ]),
        ],
        const SizedBox(height: 24),
        // completeOrder clears every route above the tabs, this sheet included.
        AraButton(state.placing ? 'Placing your order…' : 'Pay ${money(state.total, state.city)}', kind: AraButtonKind.primary, glyph: AraGlyph.lock, onPressed: state.placing ? null : () => completeOrder(context)),
      ]),
    );
  }
}

class _UssdSheet extends StatelessWidget {
  const _UssdSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: FillOrScroll(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SerifTitle('Pay with USSD', size: 26),
        const SizedBox(height: 8),
        if (state.live) const Padding(padding: EdgeInsets.only(bottom: 12), child: _DemoPaymentNote()),
        BodyText('Dial your bank’s code below from the phone linked to your account, then approve ${money(state.total, state.city)}.', size: 13.5),
        const SizedBox(height: 18),
        PaperCard(
          child: Row(children: [
            Expanded(child: Text('*[bank code]*000*10482#', style: AraType.mono(18, color: AraColors.ink))),
            IconTap(AraGlyph.copy, label: 'Copy code', onTap: () => Clipboard.setData(const ClipboardData(text: '*000*10482#'))),
          ]),
        ),
        const SizedBox(height: 16),
        const Spacer(),
        AraButton(state.placing ? 'Placing your order…' : "I've approved it", onPressed: state.placing ? null : () => completeOrder(context)),
      ])),
    );
  }
}

// ─────────────────────────────── 22 · Pay by transfer ───────────────────────────────

class PayTransferScreen extends StatelessWidget {
  const PayTransferScreen({super.key});

  static const account = '0123 456 789';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    final deadline = state.transferDeadline ?? DateTime.now().add(state.transferWindow);
    final amount = money(state.total, city);
    void copy(String label, String value) {
      Clipboard.setData(ClipboardData(text: value));
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$label copied')));
    }

    Widget row(String label, String value, {bool mono = false}) => Container(
          constraints: const BoxConstraints(minHeight: 64),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AraColors.line))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(label, style: AraType.sans(12, color: AraColors.stone)),
                const SizedBox(height: 2),
                Text(value, style: mono ? AraType.mono(19, color: AraColors.ink) : AraType.sans(15, weight: FontWeight.w700)),
              ]),
            ),
            IconTap(AraGlyph.copy, label: 'Copy $label', onTap: () => copy(label, value.replaceAll(' ', ''))),
          ]),
        );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(title: 'Pay by transfer'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                CountdownRing(
                  deadline: deadline,
                  window: state.transferWindow,
                  onExpired: () => Nav.replace<void>(context, const PaymentClosedScreen(), name: '/payment-closed'),
                ),
                const SizedBox(height: 16),
                SerifTitle('Transfer exactly $amount', size: 26, align: TextAlign.center),
                const SizedBox(height: 8),
                BodyText('From any ${city.country == 'Nigeria' ? 'Nigerian' : ''} bank app. This account is only for this order.', align: TextAlign.center, size: 13.5),
                const SizedBox(height: 20),
                if (state.live) const Padding(padding: EdgeInsets.only(bottom: 14), child: _DemoPaymentNote()),
                PaperCard(
                  padding: const EdgeInsets.fromLTRB(18, 4, 6, 4),
                  child: Column(children: [
                    Container(
                      constraints: const BoxConstraints(minHeight: 60),
                      alignment: Alignment.centerLeft,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Text('Bank', style: AraType.sans(12, color: AraColors.stone)),
                        Text('ÀRÀ Demo Bank', style: AraType.sans(15, weight: FontWeight.w700)),
                      ]),
                    ),
                    row('Account number', account, mono: true),
                    row('Account name', 'ÀRÀ Maison Checkout'),
                    row('Amount', amount),
                  ]),
                ),
                const SizedBox(height: 14),
                if (!state.live) InfoStrip(
                  glyph: AraGlyph.clock,
                  tone: StripTone.lagoon,
                  child: Row(children: [
                    const _Pulse(),
                    const SizedBox(width: 10),
                    Expanded(child: Text("Waiting for your transfer. We'll confirm on this screen automatically.", style: AraType.sans(13, color: AraColors.lagoonDeep, height: 1.45))),
                  ]),
                ),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton(state.placing ? 'Placing your order…' : "I've sent the money", onPressed: state.placing ? null : () => completeOrder(context)),
        AraButton('Use another method', kind: AraButtonKind.subtle, upper: false,
            onPressed: () => Navigator.of(context).popUntil((r) => r.settings.name == '/payment' || r.isFirst)),
      ]),
    );
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse();

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AraMotion.reduced(context) && !_c.isAnimating) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 0.35, end: 1.0).animate(_c),
        child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: AraColors.lagoon, shape: BoxShape.circle)),
      );
}

// ─────────────────────────────── 23 · Approve on phone ───────────────────────────────

class PayPhoneScreen extends StatefulWidget {
  const PayPhoneScreen({super.key});

  @override
  State<PayPhoneScreen> createState() => _PayPhoneScreenState();
}

class _PayPhoneScreenState extends State<PayPhoneScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ripple = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  int _stage = 1; // 0 sending, 1 waiting for PIN, 2 confirming
  Timer? _t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AraMotion.reduced(context) && !_ripple.isAnimating) _ripple.repeat();
  }

  @override
  void dispose() {
    _t?.cancel();
    _ripple.dispose();
    super.dispose();
  }

  void _approved() {
    setState(() => _stage = 2);
    _t = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        completeOrder(context).then((ok) {
          if (!ok && mounted) setState(() => _stage = 1);
        }).ignore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final method = state.payMethod.title;
    final masked = switch (state.city) {
      City.nairobi => '+254 7•• ••• 482',
      City.accra => '+233 24• ••• 917',
      City.lagos => '+234 80• ••• 3311',
    };
    final steps = [('Request sent to $masked', 0), ('Enter your PIN on your phone', 1), ('Payment confirmed', 2)];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(title: 'Approve on your phone'),
            const SizedBox(height: 14),
            Center(
              child: SizedBox(
                width: 170,
                height: 200,
                child: Stack(alignment: Alignment.center, children: [
                  AnimatedBuilder(
                    animation: _ripple,
                    builder: (context, _) => Transform.scale(
                      scale: 0.8 + 0.7 * _ripple.value,
                      child: Opacity(
                        opacity: (0.5 * (1 - _ripple.value)).clamp(0.0, 1.0),
                        child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AraColors.brass, width: 2))),
                      ),
                    ),
                  ),
                  Container(
                    width: 104,
                    height: 176,
                    decoration: BoxDecoration(color: AraColors.ink, borderRadius: BorderRadius.circular(22), border: Border.all(color: AraColors.ink2, width: 4)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const AraIcon(AraGlyph.phoneOk, size: 36, color: AraColors.brassLight),
                      const SizedBox(height: 8),
                      Text(_stage == 2 ? 'APPROVED' : 'ENTER PIN', textScaler: TextScaler.noScaling, style: AraType.sans(10, weight: FontWeight.w700, letterSpacing: 0.8, color: AraColors.ivory)),
                      const SizedBox(height: 8),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        for (var i = 0; i < 4; i++) ...[
                          if (i > 0) const SizedBox(width: 5),
                          Container(width: 7, height: 7, decoration: const BoxDecoration(color: AraColors.brassLight, shape: BoxShape.circle)),
                        ],
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                const SizedBox(height: 22),
                SerifTitle('Check your phone to approve ${money(state.total, state.city)}', size: 27, align: TextAlign.center, height: 1.2),
                const SizedBox(height: 10),
                BodyText('A $method prompt from ÀRÀ is on its way. Enter your PIN there, never in this app.', align: TextAlign.center, size: 14),
                const SizedBox(height: 22),
                if (state.live) const Padding(padding: EdgeInsets.only(bottom: 14), child: _DemoPaymentNote()),
                PaperCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  child: Semantics(
                    liveRegion: true,
                    child: Column(children: [
                      for (final (label, i) in steps)
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Row(children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < _stage ? AraColors.lagoon : Colors.transparent,
                                border: i < _stage ? null : Border.all(color: i == _stage ? AraColors.brass : AraColors.line, width: i == _stage ? 2 : 1.5),
                              ),
                              alignment: Alignment.center,
                              child: i < _stage ? const AraIcon(AraGlyph.check, size: 14, color: Colors.white, strokeWidth: 2.2) : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(label,
                                  style: AraType.sans(14, weight: i == _stage ? FontWeight.w700 : FontWeight.w500, color: i <= _stage ? AraColors.ink : AraColors.stone)),
                            ),
                          ]),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                AraButton('No prompt after 60 seconds? Send it again', kind: AraButtonKind.quiet, upper: false, fontSize: 13,
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt sent again.')))),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton(_stage == 2 ? 'Confirming…' : "I've approved it", onPressed: _stage == 2 ? null : _approved),
        AraButton('Use another number or method', kind: AraButtonKind.subtle, upper: false, onPressed: () => Navigator.of(context).maybePop()),
      ]),
    );
  }
}

// ─────────────────────────────── 25 · Order confirmed ───────────────────────────────

class ConfirmedScreen extends StatelessWidget {
  const ConfirmedScreen({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          IndigoPanel(
            radius: BorderRadius.zero,
            patternOpacity: 0.09,
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, top + 54, 24, 64),
                child: Column(children: [
                  const SealReveal(size: 150, mode: SealMode.stamp),
                  const SizedBox(height: 26),
                  Eyebrow('Order ${order.id}', color: AraColors.brassLight),
                  const SizedBox(height: 10),
                  const SerifTitle('Sealed and on its way', size: 34, color: AraColors.ivory, align: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('Payment received · ${money(order.total, order.city)}', style: AraType.sans(14, color: AraColors.ivorySoft)),
                ]),
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -34),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                PaperCard(
                  child: Row(children: [
                    const AraIcon(AraGlyph.clock, size: 26),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Arriving', style: AraType.sans(12, color: AraColors.stone)),
                        Text(order.slotLabel, style: AraType.sans(17, weight: FontWeight.w700)),
                      ]),
                    ),
                    AraButton('Track', kind: AraButtonKind.quiet, upper: false, expand: false, height: 40, fontSize: 13,
                        onPressed: () => Nav.push<void>(context, TrackingScreen(orderId: order.id), name: '/tracking')),
                  ]),
                ),
                const SizedBox(height: 16),
                PaperCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                  child: Column(children: [
                    for (final (i, s) in const [
                      (AraGlyph.box, 'Packing now', 'Heat-safe box, cooling pack, and your gift wrap if you chose one.'),
                      (AraGlyph.rider, 'Rider assigned soon', 'You will get the rider’s name and a live map.'),
                      (AraGlyph.seal, 'Verify on arrival', 'Scan the cap seal to add the certificate to your account.'),
                    ].indexed)
                      RiseIn(
                        index: 6 + i,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: AraColors.line))),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            AraIcon(s.$1, size: 22),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(s.$2, style: AraType.sans(14, weight: FontWeight.w700)),
                                BodyText(s.$3, size: 14),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Track my order', onPressed: () => Nav.push<void>(context, TrackingScreen(orderId: order.id), name: '/tracking')),
        AraButton('Back to the maison', kind: AraButtonKind.subtle, onPressed: () => Nav.goTab(context, Tabs.maison)),
      ]),
    );
  }
}
