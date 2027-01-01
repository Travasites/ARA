import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/catalog.dart';
import '../data/city.dart';
import '../data/photo_credits.dart';
import '../motion/press_scale.dart';
import '../motion/routes.dart';
import '../motion/signature.dart';
import '../services/services.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../theme/motion.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/confirm.dart';
import '../ui/widgets/kit.dart';
import 'arrival.dart';
import 'business/business_screen.dart';
import 'checkout.dart';
import 'product.dart';
import 'qa_gallery.dart';
import 'states.dart';
import 'verify.dart';

/// Opens the concierge sheet from any screen.
void showConcierge(BuildContext context) => showAraSheet<void>(context, (_) => const _ConciergeSheet(), heightFactor: 0.7);

class _ConciergeSheet extends StatefulWidget {
  const _ConciergeSheet();

  @override
  State<_ConciergeSheet> createState() => _ConciergeSheetState();
}

class _ConciergeSheetState extends State<_ConciergeSheet> {
  static const _answers = [
    ('Can I change my delivery?', 'You can change the address and time until you place the order. After that, leave a note for the rider at checkout on your next order, or give the rider your hand-over code when they arrive.'),
    ('How do I know my bottle is real?', 'Every bottle has a serial under the cap. Open Verify, scan or type it, and the certificate is saved to your account.'),
    ('Can I return a bottle?', 'Yes, within 14 days if the seal is unbroken. Open the order and choose Return. We collect it from you.'),
    ('Which scent suits the heat?', 'Zobo Silk and Harbour Salt stay light from morning to late afternoon. Start with a 2 ml sample: its price comes off a full bottle within 30 days.'),
  ];
  int? _open = 0;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const SerifTitle('Concierge', size: 28),
          const SizedBox(height: 8),
          const BodyText('Answers to what customers ask us most.'),
          const SizedBox(height: 14),
          for (final (i, (q, a)) in _answers.indexed)
            Semantics(
              expanded: _open == i,
              child: PressScaleRow(
                label: _open == i ? '$q $a' : q,
                minHeight: 56,
                onTap: () => setState(() => _open = _open == i ? null : i),
                child: Container(
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AraColors.line))),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(q, style: AraType.sans(15, weight: FontWeight.w700))),
                      const SizedBox(width: 12),
                      AraIcon(_open == i ? AraGlyph.minus : AraGlyph.plus, size: 18, color: AraColors.stone),
                    ]),
                    if (_open == i) ...[const SizedBox(height: 8), BodyText(a, size: 14)],
                  ]),
                ),
              ),
            ),
        ],
      );
}

// ─────────────────────────────── 26 · Order tracking ───────────────────────────────

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, this.orderId});

  /// Null follows the newest order on its way.
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final order = orderId == null
        ? state.activeOrder
        : [...state.activeOrders, ...state.pastOrders].where((o) => o.id == orderId).firstOrNull ?? state.activeOrder;
    if (order == null) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(padding: EdgeInsets.only(bottom: 24 + homeInset(context)), children: [
            const AraTopBar(title: 'Order tracking'),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 40, 28, 0),
              child: Column(children: [
                const AraIcon(AraGlyph.rider, size: 56, color: AraColors.stone),
                const SizedBox(height: 18),
                const SerifTitle('No order on the way', size: 26, align: TextAlign.center),
                const SizedBox(height: 8),
                const BodyText('When you place an order, the rider, live map and hand-over code appear here.', align: TextAlign.center),
                const SizedBox(height: 22),
                AraButton('See past orders', kind: AraButtonKind.subtle, onPressed: () => Nav.replace<void>(context, const OrdersScreen(), name: '/orders')),
                const SizedBox(height: 10),
                AraButton('Talk to the concierge', kind: AraButtonKind.quiet, upper: false, glyph: AraGlyph.chat, onPressed: () => showConcierge(context)),
              ]),
            ),
          ]),
        ),
      );
    }
    final reduced = AraMotion.reduced(context);
    final stage = order.stage.index;
    final minutes = [45, 30, 18, 0][stage];
    final steps = [
      ('Confirmed', 'Payment received'),
      ('Packed heat-safe', 'Insulated box, cooling pack'),
      ('With your rider', minutes > 0 ? '$minutes min away' : 'Arrived'),
      ('Delivered', order.slotLabel.startsWith('Ordered') ? order.slotLabel : 'Expected ${order.slotLabel}'),
    ];
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(bottom: homeInset(context)),
        children: [
          Stack(children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: reduced ? 0.25 + stage * 0.2 : 0.2 + stage * 0.15, end: 0.25 + stage * 0.2),
              duration: reduced ? Duration.zero : const Duration(seconds: 3),
              curve: Curves.easeInOut,
              builder: (context, v, _) => TrackingMap(progress: v.clamp(0.0, 1.0), height: 360 + top),
            ),
            Positioned(
              top: top + 4,
              left: 10,
              child: IconTap(AraGlyph.back, label: 'Back', background: AraColors.paper, onTap: () => Navigator.of(context).maybePop()),
            ),
          ]),
          Transform.translate(
            offset: const Offset(0, -36),
            child: Container(
              decoration: const BoxDecoration(color: AraColors.ivory, borderRadius: AraRadii.sheet),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Eyebrow('Order ${order.id}', color: AraColors.brassText),
                const SizedBox(height: 6),
                SerifTitle(stage == 3 ? 'Delivered' : (stage == 2 ? 'Arriving in $minutes minutes' : 'Getting your order ready'), size: 30),
                const SizedBox(height: 16),
                PaperCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(color: AraColors.ink, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(stage >= 2 ? 'EO' : '…', style: AraType.sans(15, weight: FontWeight.w700, color: AraColors.ivory)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(stage >= 2 ? 'Emeka, your rider' : 'Rider being assigned', style: AraType.sans(15, weight: FontWeight.w700)),
                        Text('Insulated box · heat-safe', style: AraType.sans(12.5, color: AraColors.stone)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 10),
                Semantics(
                  label: 'Hand-over code ${order.handOverCode.split('').join(' ')}. Share it only with the rider.',
                  child: ExcludeSemantics(
                    child: InfoStrip(
                      glyph: AraGlyph.lock,
                      tone: StripTone.ink,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Hand-over code. Share it only with the rider.', style: AraType.sans(12, color: AraColors.mist)),
                        const SizedBox(height: 4),
                        Text(order.handOverCode, style: AraType.mono(26, color: AraColors.brassLight, letterSpacing: 8)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                for (final (i, s) in steps.indexed)
                  IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Column(children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < stage ? AraColors.lagoon : (i == stage ? AraColors.brass : Colors.transparent),
                            border: i <= stage ? null : Border.all(color: AraColors.line, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: i < stage ? const AraIcon(AraGlyph.check, size: 12, color: Colors.white, strokeWidth: 2.4) : null,
                        ),
                        if (i < steps.length - 1) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: AraColors.line)),
                      ]),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(s.$1, style: AraType.sans(14, weight: FontWeight.w700, color: i <= stage ? AraColors.ink : AraColors.stone)),
                            Text(s.$2, style: AraType.sans(12.5, color: AraColors.stone)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                if (stage < 3 && !state.live)
                  AraButton('Demo: next stage', kind: AraButtonKind.quiet, upper: false, fontSize: 12.5, height: 40, onPressed: state.advanceActiveOrder),
                const SizedBox(height: 8),
                LinkRow(glyph: AraGlyph.chat, title: 'Concierge', subtitle: 'Delivery, returns and checking a bottle', onTap: () => showConcierge(context)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────── 27 · Me ───────────────────────────────

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    final order = state.activeOrder;
    final credit = state.credits.fold<int>(0, (n, c) => n + state.creditValue(c));
    final nextExpiry = state.credits.isEmpty ? null : state.credits.map((c) => c.expires).reduce((a, b) => a.isBefore(b) ? a : b);
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final top = MediaQuery.paddingOf(context).top;

    Widget tile(AraGlyph g, String big, String small, VoidCallback onTap) => PaperCard(
          onTap: onTap,
          semanticLabel: '$small: $big',
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AraIcon(g, size: 24),
            const SizedBox(height: 10),
            Text(big, style: AraType.serif(22)),
            Text(small, style: AraType.sans(12.5, color: AraColors.stone)),
          ]),
        );

    return ListView(
      padding: EdgeInsets.only(bottom: homeInset(context)),
      children: [
        IndigoPanel(
          radius: BorderRadius.zero,
          patternOpacity: 0.08,
          padding: EdgeInsets.fromLTRB(20, top + 12, 12, 26),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(color: AraColors.laterite, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(state.initials, style: AraType.serif(22, color: AraColors.ivory)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(header: true, child: Text(state.displayName, style: AraType.serif(26, color: AraColors.ivory))),
                  Text(state.signedIn ? '${city.label} · member' : '${city.label} · browsing as a guest', style: AraType.sans(13, color: AraColors.mist)),
                ]),
              ),
              IconTap(AraGlyph.gear, label: 'Settings', color: AraColors.ivory, onTap: () => Nav.push<void>(context, const SettingsScreen(), name: '/settings')),
            ]),
            if (!state.signedIn) ...[
              const SizedBox(height: 16),
              AraButton('Sign in to follow your orders', kind: AraButtonKind.onDark, upper: false, height: 46,
                  onPressed: () => Nav.push<void>(context, const SignInScreen(), name: '/sign-in')),
            ],
            if (order != null) ...[
              const SizedBox(height: 18),
              PressScale(
                onTap: () => Nav.push<void>(context, const TrackingScreen(), name: '/tracking'),
                semanticLabel: 'Order ${order.id}, ${order.slotLabel}. Track.',
                focusRadius: AraRadii.tile,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AraColors.ivory.withValues(alpha: 0.08),
                    borderRadius: AraRadii.tile,
                    border: Border.all(color: AraColors.brassLight.withValues(alpha: 0.3)),
                  ),
                  child: ExcludeSemantics(
                    child: Row(children: [
                      const AraIcon(AraGlyph.rider, size: 22, color: AraColors.ivory),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(order.slotLabel.startsWith('Ordered') ? order.slotLabel : 'Arriving ${order.slotLabel}', style: AraType.sans(13.5, weight: FontWeight.w700, color: AraColors.ivory)),
                          Text('Order ${order.id} · ${OrderStageLabel.of(order.stage)}', style: AraType.sans(12, color: AraColors.mist)),
                        ]),
                      ),
                      const AraIcon(AraGlyph.chevron, size: 18, color: AraColors.ivory),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TwoUp(
              spacing: 10,
              runSpacing: 10,
              aspectRatio: 1.3,
              equalHeights: true,
              children: [
                tile(AraGlyph.box, order == null ? '${state.pastOrders.length}' : '${state.activeOrders.length} active', 'Orders', () => Nav.push<void>(context, const OrdersScreen(), name: '/orders')),
                tile(AraGlyph.certificate, '${state.certificates.length}', 'Certificates', () => showAraSheet<void>(context, (_) => const _CertificatesSheet(), heightFactor: 0.7)),
                tile(AraGlyph.vial, money(credit, city), nextExpiry == null ? 'Sample credit' : 'Sample credit · to ${nextExpiry.day} ${months[nextExpiry.month - 1]}',
                    () => Nav.goTab(context, Tabs.bag)),
                tile(AraGlyph.heart, '${state.savedScents.length}', 'Wishlist', () => Nav.push<void>(context, const WishlistScreen(), name: '/wishlist')),
              ],
            ),
            const SizedBox(height: 18),
            if (state.isOwner)
              LinkRow(glyph: AraGlyph.shop, title: 'Business orders', subtitle: 'See new orders and move them along', onTap: () => Nav.push<void>(context, const BusinessScreen(), name: '/business')),
            if (!state.live)
              LinkRow(glyph: AraGlyph.pin, title: 'Addresses', subtitle: 'Home, Office', onTap: () => Nav.push<void>(context, const DeliveryScreen(), name: '/delivery'))
            else if (state.signedIn)
              LinkRow(glyph: AraGlyph.pin, title: 'Delivery address', subtitle: state.addressLines.isEmpty ? 'Add where we should deliver' : state.addressLines.replaceAll('\n', ', '), onTap: () => editAddress(context)),
            LinkRow(glyph: AraGlyph.card, title: 'Payment methods', subtitle: 'The ways you can pay in ${state.city.label}', onTap: () => Nav.push<void>(context, const PaymentScreen(), name: '/payment')),
            LinkRow(glyph: AraGlyph.bell, title: 'Restock & new-scent alerts', subtitle: '${['alert.restock', 'alert.new', 'alert.price', 'alert.events'].where(state.flag).length} on',
                onTap: () => Nav.push<void>(context, const WishlistScreen(), name: '/wishlist')),
            LinkRow(glyph: AraGlyph.chat, title: 'Concierge', subtitle: 'Answers on delivery, returns and scents', onTap: () => showConcierge(context)),
            LinkRow(glyph: AraGlyph.returns, title: 'Help & returns', subtitle: 'Returns for sealed bottles within 14 days', onTap: () => Nav.push<void>(context, const OrdersScreen(), name: '/orders')),
            LinkRow(glyph: AraGlyph.gear, title: 'Settings', subtitle: 'City, notifications, privacy', onTap: () => Nav.push<void>(context, const SettingsScreen(), name: '/settings')),
            const SizedBox(height: 18),
            if (state.signedIn)
              AraButton('Sign out', kind: AraButtonKind.quiet, upper: false, onPressed: state.signOut),
          ]),
        ),
      ],
    );
  }
}

abstract final class OrderStageLabel {
  static String of(OrderStage s) => switch (s) {
        OrderStage.confirmed => 'confirmed',
        OrderStage.packed => 'packed',
        OrderStage.withRider => 'with your rider',
        OrderStage.delivered => 'delivered',
      };
}

class _CertificatesSheet extends StatelessWidget {
  const _CertificatesSheet();

  @override
  Widget build(BuildContext context) {
    final certs = AppScope.of(context).certificates;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        const SerifTitle('My certificates', size: 28),
        const SizedBox(height: 6),
        const BodyText('Every bottle you verified as its first owner.'),
        const SizedBox(height: 12),
        if (certs.isEmpty) const BodyText('None yet. Scan the seal under a cap to add one.'),
        for (final c in certs)
          PressScaleRow(
            label: '${scentById(c.scentId).name} ${c.volume.label}, serial ${c.serial}',
            onTap: () => Nav.push<void>(context, CertificateScreen(result: VerifyResult(VerifyOutcome.genuineAgain, c)), name: '/certificate'),
            child: Row(children: [
              AraBottle(scentById(c.scentId), height: 56, shadow: false),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${scentById(c.scentId).name} · ${c.volume.label}', style: AraType.sans(14.5, weight: FontWeight.w700)),
                  Text('${c.serial} · ${c.firstVerified}', style: AraType.sans(12.5, color: AraColors.stone)),
                ]),
              ),
              const AraIcon(AraGlyph.chevron, size: 18),
            ]),
          ),
      ],
    );
  }
}

// ─────────────────────────────── 28 · Orders & returns ───────────────────────────────

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _past = false;
  final Set<String> _returned = {};

  Future<void> _startReturn(Order o) async {
    final reason = await showAraSheet<String>(context, (_) => _ReturnSheet(order: o), heightFactor: 0.78);
    if (reason == null || !mounted) return;
    try {
      await AppScope.read(context).requestReturn(o, reason);
      if (mounted) setState(() => _returned.add(o.id));
    } on AraFailure catch (f) {
      if (mounted) showNote(context, f.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    bool returned(Order o) => o.returnBooked || _returned.contains(o.id);
    final loading = state.ordersStatus == LoadStatus.loading;
    final failed = state.ordersStatus == LoadStatus.error;
    Widget seg(String t, bool on, VoidCallback tap) => Expanded(
          child: PressScale(
            onTap: tap,
            selected: on,
            semanticLabel: t,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              constraints: const BoxConstraints(minHeight: kTapTarget),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: on ? AraColors.ink : Colors.transparent, borderRadius: BorderRadius.circular(999)),
              child: Text(t, style: AraType.sans(13, weight: FontWeight.w700, color: on ? AraColors.ivory : AraColors.ink)),
            ),
          ),
        );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: 24 + homeInset(context)),
          children: [
            const AraTopBar(title: 'Orders & returns'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(color: AraColors.paper, borderRadius: BorderRadius.circular(999), border: Border.all(color: AraColors.line)),
                  child: Row(children: [
                    seg('Active', !_past, () => setState(() => _past = false)),
                    seg('Past', _past, () => setState(() => _past = true)),
                  ]),
                ),
                const SizedBox(height: 16),
                if (loading)
                  const OrdersSkeleton()
                else if (failed)
                  state.offline ? const OfflineState() : ErrorState(what: 'your orders', onRetry: state.retry)
                else if (!_past) ...[
                  if (state.activeOrders.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: BodyText('No active orders. Your next order will appear here with live tracking.', align: TextAlign.center),
                    ),
                  for (final active in state.activeOrders)
                    Padding(padding: const EdgeInsets.only(bottom: 12), child: PressScale(
                      onTap: () => Nav.push<void>(context, TrackingScreen(orderId: active.id), name: '/tracking'),
                      semanticLabel: 'Order ${active.id}: ${active.summary}. ${OrderStageLabel.of(active.stage)}',
                      focusRadius: AraRadii.card,
                      child: IndigoPanel(
                        radius: AraRadii.card,
                        patternOpacity: 0.06,
                        padding: const EdgeInsets.all(18),
                        child: ExcludeSemantics(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text('${active.id} · ${active.placedLabel}', style: AraType.sans(12.5, color: AraColors.mist))),
                              Text(OrderStageLabel.of(active.stage), style: AraType.sans(12.5, weight: FontWeight.w700, color: AraColors.brassLight)),
                            ]),
                            const SizedBox(height: 8),
                            Text(active.summary, style: AraType.serif(21, color: AraColors.ivory)),
                            const SizedBox(height: 14),
                            Row(children: [
                              for (var i = 0; i < 4; i++) ...[
                                if (i > 0) const SizedBox(width: 4),
                                Expanded(child: Container(height: 4, decoration: BoxDecoration(color: i <= active.stage.index ? AraColors.brassLight : AraColors.ivory.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(2)))),
                              ],
                            ]),
                            const SizedBox(height: 8),
                            Text(active.slotLabel.startsWith('Ordered') ? active.slotLabel : 'Arriving ${active.slotLabel}', style: AraType.sans(12.5, color: AraColors.mist)),
                          ]),
                        ),
                      ),
                    )),
                ] else ...[
                  if (state.pastOrders.isEmpty)
                    const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: BodyText('Delivered orders are kept here.', align: TextAlign.center)),
                  for (final o in state.pastOrders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PaperCard(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Row(children: [
                            Expanded(child: Text('${o.id} · ${o.placedLabel}', style: AraType.sans(12.5, color: AraColors.stone))),
                            Text(returned(o) ? 'Return booked' : 'Delivered',
                                style: AraType.sans(12.5, weight: FontWeight.w700, color: returned(o) ? AraColors.brassText : AraColors.lagoon)),
                          ]),
                          const SizedBox(height: 8),
                          Text(o.summary, style: AraType.sans(15, weight: FontWeight.w700)),
                          Text(money(o.total, o.city), style: AraType.sans(13, color: AraColors.stone)),
                          const SizedBox(height: 10),
                          if (o.returnable && !returned(o))
                            AraButton('Start a return', kind: AraButtonKind.subtle, glyph: AraGlyph.returns, height: 44, fontSize: 12, onPressed: () => _startReturn(o))
                          else if (o.returnWindowClosed)
                            Text('Return window closed', style: AraType.sans(12.5, color: AraColors.stone))
                          else if (!returned(o))
                            Text('Samples can’t be returned', style: AraType.sans(12.5, color: AraColors.stone)),
                        ]),
                      ),
                    ),
                ],
                const SizedBox(height: 22),
                PaperCard(
                  color: AraColors.sand,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SerifTitle('How returns work', size: 21),
                    const SizedBox(height: 10),
                    for (final (i, t) in const [
                      'Start a return within 14 days of delivery.',
                      'Keep the cap seal unbroken. We check the serial at pickup.',
                      'A rider collects it. Your refund goes back the way you paid, within 5 working days.',
                    ].indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          SizedBox(width: 18, child: Text('${i + 1}.', style: AraType.sans(13.5, weight: FontWeight.w700, color: AraColors.warm))),
                          Expanded(child: Text(t, style: AraType.sans(13.5, color: AraColors.warm, height: 1.55))),
                        ]),
                      ),
                  ]),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReturnSheet extends StatefulWidget {
  const _ReturnSheet({required this.order});
  final Order order;

  @override
  State<_ReturnSheet> createState() => _ReturnSheetState();
}

class _ReturnSheetState extends State<_ReturnSheet> {
  String? _reason;
  int _slot = 0;

  @override
  Widget build(BuildContext context) {
    const reasons = ['It isn’t for me', 'Bought the wrong size', 'Arrived damaged', 'Something else'];
    const slots = ['Tomorrow, 10 am – 2 pm', 'Tomorrow, 2–6 pm'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        const SerifTitle('Return an unopened bottle', size: 26),
        const SizedBox(height: 6),
        BodyText('${widget.order.summary} · ${widget.order.id}'),
        const SizedBox(height: 18),
        const Eyebrow('Reason'),
        const SizedBox(height: 5),
        ChipWrap(children: [for (final r in reasons) AraChip(r, selected: _reason == r, onTap: () => setState(() => _reason = r))]),
        const SizedBox(height: 13),
        const Eyebrow('Pickup'),
        const SizedBox(height: 10),
        for (final (i, s) in slots.indexed) ...[
          ChoiceTile(title: s, selected: _slot == i, onTap: () => setState(() => _slot = i), minHeight: 56),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        const InfoStrip(glyph: AraGlyph.seal, tone: StripTone.heat, child: Text('Keep the cap seal unbroken: the rider checks the serial before collecting.')),
        const SizedBox(height: 18),
        AraButton('Book pickup', onPressed: _reason == null ? null : () => Navigator.of(context).pop(_reason)),
      ],
    );
  }
}

// ─────────────────────────────── 29 · Wishlist & alerts ───────────────────────────────

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final saved = state.savedScents;
    final soldOut = saved.where((s) => s.soldOut.isNotEmpty).toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: 24 + homeInset(context)),
          children: [
            const AraTopBar(title: 'Wishlist & alerts'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (saved.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: BodyText('Tap the heart on any scent to save it here.', align: TextAlign.center),
                  )
                else
                  TwoUp(
                    spacing: 14,
                    runSpacing: 18,
                    aspectRatio: 0.62,
                    children: [
                      for (final (i, s) in saved.indexed)
                        RiseIn(
                          index: i,
                          child: ScentCard(scent: s, onTap: () => Nav.push<void>(context, ProductScreen(scentId: s.id), name: '/product')),
                        ),
                    ],
                  ),
                for (final s in soldOut) ...[
                  const SizedBox(height: 12),
                  InfoStrip(
                    glyph: AraGlyph.bell,
                    tone: StripTone.heat,
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: '${s.name} ${s.soldOut.join(', ')} is sold out. ', style: AraType.sans(13, weight: FontWeight.w700, color: AraColors.heatDeep)),
                      TextSpan(text: state.flag('alert.restock') ? "We'll alert you when it's back." : 'Turn on restock alerts to hear when it’s back.'),
                    ])),
                  ),
                ],
                const SizedBox(height: 26),
                const Eyebrow('Alerts'),
                ToggleRow(glyph: AraGlyph.bell, title: 'Restocks', subtitle: 'When a saved size is back', value: state.flag('alert.restock'), onChanged: (v) => state.setFlag('alert.restock', v)),
                ToggleRow(glyph: AraGlyph.atomiser, title: 'New scents', subtitle: 'First look and early samples', value: state.flag('alert.new'), onChanged: (v) => state.setFlag('alert.new', v)),
                ToggleRow(glyph: AraGlyph.star, title: 'Price changes', subtitle: 'On scents in your wishlist', value: state.flag('alert.price'), onChanged: (v) => state.setFlag('alert.price', v)),
                ToggleRow(glyph: AraGlyph.pin, title: 'Events in ${state.city.label}', subtitle: 'Sample evenings at the maison', value: state.flag('alert.events'), onChanged: (v) => state.setFlag('alert.events', v)),
                const SizedBox(height: 12),
                const BodyText('We send at most two alerts a week. No promotional messages unless you turn them on.', size: 12.5),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────── 30 · Settings ───────────────────────────────

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = state.city;
    Widget head(String t) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 2), child: Eyebrow(t));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: 24 + homeInset(context)),
          children: [
            const AraTopBar(title: 'Settings'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                head('Region'),
                LinkRow(glyph: AraGlyph.pin, title: 'City & currency', subtitle: '${city.label} · ${city.currencyName} (${city.symbol.trim()})',
                    onTap: () => showAraSheet<void>(context, (_) => const _CitySheet(), heightFactor: 0.62)),
                head('Notifications'),
                ToggleRow(title: 'Order updates', subtitle: 'Packing, rider, delivery', value: state.flag('notify.orders'), onChanged: (v) => state.setFlag('notify.orders', v)),
                ToggleRow(title: 'Restock alerts', subtitle: 'For your wishlist', value: state.flag('notify.restock'), onChanged: (v) => state.setFlag('notify.restock', v)),
                ToggleRow(title: 'Offers', subtitle: 'Rare, and never more than weekly', value: state.flag('notify.offers'), onChanged: (v) => state.setFlag('notify.offers', v)),
                head('App'),
                ToggleRow(title: 'Reduce motion', subtitle: 'Use still versions of animations', value: state.flag('app.reduceMotion'), onChanged: (v) => state.setFlag('app.reduceMotion', v)),
                head('Privacy'),
                LinkRow(glyph: AraGlyph.certificate, title: 'Copy my data', subtitle: 'Orders, certificates, address', onTap: () => copyText(context, _myData(state), 'Your data is copied. Paste it into a note or an email.')),
                LinkRow(glyph: AraGlyph.lock, title: 'Privacy', subtitle: 'What we keep and who can see it', onTap: () => Nav.push<void>(context, const PrivacyScreen(), name: '/privacy')),
                LinkRow(glyph: AraGlyph.heart, title: 'Photo credits', subtitle: 'The photographers behind the pictures', onTap: () => Nav.push<void>(context, const CreditsScreen(), name: '/credits')),
                // The gallery changes orders and bags with sample data, so it stays out of the live app.
                if (!state.live) ...[
                  head('For the design team'),
                  LinkRow(glyph: AraGlyph.seal, title: 'Design QA gallery', subtitle: 'Icons, motion lab, every screen and state', onTap: () => Nav.push<void>(context, const DesignQaScreen(), name: '/qa')),
                  ToggleRow(title: 'Simulate offline', subtitle: 'Shows the offline banner and state', value: state.flag('qa.offline'), onChanged: (v) => state.setFlag('qa.offline', v)),
                ],
                const SizedBox(height: 16),
                if (!state.live || state.signedIn) AraButton('Delete account', kind: AraButtonKind.quiet, upper: false, onPressed: () => _confirmDelete(context)),
                const SizedBox(height: 4),
                Text('ÀRÀ 1.0.0', textAlign: TextAlign.center, style: AraType.sans(12, color: AraColors.stone)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showAraConfirm(
      context,
      title: 'Delete your account?',
      message: 'Your orders, certificates and sample credit will be removed. This can’t be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep account',
      destructive: true,
    );
    if (ok && context.mounted) {
      final state = AppScope.read(context);
      try {
        await state.deleteAccount();
        if (context.mounted) showNote(context, state.live ? 'Your account and its data are deleted.' : 'Your account and its data are deleted.');
      } on AraFailure catch (f) {
        if (context.mounted) showNote(context, f.message);
      }
    }
  }
}

class _CitySheet extends StatelessWidget {
  const _CitySheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        const SerifTitle('City & currency', size: 26),
        const SizedBox(height: 6),
        const BodyText('Prices, payment options and delivery times follow your city.'),
        const SizedBox(height: 16),
        for (final c in City.values) ...[
          ChoiceTile(title: c.label, subtitle: '${c.currencyLine} · ${c.deliveryPromise}', selected: state.city == c, onTap: () => state.setCity(c)),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Everything the account holds, as plain text.
String _myData(AppState state) => [
      'My ÀRÀ data',
      if (state.addressLines.isNotEmpty) 'Address: ${state.addressLines.replaceAll('\n', ', ')}',
      if (state.landmark.isNotEmpty) 'Landmark: ${state.landmark}',
      if (state.phone.isNotEmpty) 'Phone: ${state.phone}',
      '',
      'Orders (${[...state.activeOrders, ...state.pastOrders].length})',
      for (final o in [...state.activeOrders, ...state.pastOrders]) '${o.id}: ${o.summary}, ${money(o.total, o.city)}, ${o.placedLabel}',
      '',
      'Certificates (${state.certificates.length})',
      for (final c in state.certificates) '${c.serial}: ${scentById(c.scentId).name} ${c.volume.label}',
    ].join('\n');

class _TextPage extends StatelessWidget {
  const _TextPage({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.only(bottom: 24 + homeInset(context)),
            children: [
              AraTopBar(title: title),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
              ),
            ],
          ),
        ),
      );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => _TextPage(title: 'Privacy', children: [
        const SerifTitle('What we keep, and why', size: 28),
        for (final (title, text) in const [
          ('What we keep', 'Your name and email, the address and phone number you give us for delivery, your orders, your wishlist, and the bottles you verify.'),
          ('Who can see it', 'You, and the ÀRÀ team that packs and delivers your orders. Other customers can never see your details or your orders.'),
          ('Payments', 'ÀRÀ never stores card numbers or bank details.'),
          ('Your choices', 'Copy your data or delete your account at any time in Settings. Deleting your account removes your details and your orders.'),
          ('About this version', 'This is a demo store. The shared demo accounts are open to everyone who tries it, so don’t save a real address in them.'),
        ]) ...[
          const SizedBox(height: 22),
          Text(title, style: AraType.sans(15, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          BodyText(text, size: 14.5),
        ],
      ]);
}

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) => _TextPage(title: 'Photo credits', children: [
        const BodyText('Cropped and resized from the originals. Our thanks to everyone who shares their work.'),
        const SizedBox(height: 10),
        for (final c in photoCredits)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AraColors.line))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.photo, style: AraType.sans(14.5, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('${c.by} · ${c.licence}', style: AraType.sans(12.5, color: AraColors.stone)),
            ]),
          ),
      ]);
}
