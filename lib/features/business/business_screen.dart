import 'package:material_ui/material_ui.dart';

import '../../app/nav.dart';
import '../../data/city.dart';
import '../../state/app_state.dart';
import '../../theme/ara_theme.dart';
import '../../ui/icons/ara_icon.dart';
import '../../ui/widgets/kit.dart';
import '../states.dart';
import 'business_desk.dart';

String stageName(OrderStage s) => switch (s) {
      OrderStage.confirmed => 'New',
      OrderStage.packed => 'Packed',
      OrderStage.withRider => 'With rider',
      OrderStage.delivered => 'Delivered',
    };

String _nextStep(OrderStage s) => switch (s) {
      OrderStage.confirmed => 'Mark as packed',
      OrderStage.packed => 'Hand to rider',
      OrderStage.withRider => 'Mark as delivered',
      OrderStage.delivered => '',
    };

String _time(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Every order, newest first, for the owner.
class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  BusinessDesk? _desk;
  OrderStage? _filter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppScope.read(context).services;
    if (services != null) _desk ??= BusinessDesk(services.business);
  }

  @override
  void dispose() {
    _desk?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desk = _desk;
    if (desk == null) return const Scaffold(body: SafeArea(child: AraTopBar(title: 'Orders')));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: desk,
          builder: (context, _) => RefreshIndicator(
            color: AraColors.ink,
            onRefresh: desk.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: 24 + homeInset(context)),
              children: [
                AraTopBar(title: 'Business orders', trailing: [IconTap(AraGlyph.refresh, label: 'Refresh orders', onTap: desk.load)]),
                ..._body(context, desk),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, BusinessDesk desk) {
    const side = EdgeInsets.symmetric(horizontal: 20);
    if (desk.status == LoadStatus.loading) return const [Padding(padding: side, child: OrdersSkeleton())];
    if (desk.status == LoadStatus.error) {
      return [ErrorState(what: desk.offline ? 'orders while you’re offline' : 'the orders', onRetry: desk.load)];
    }
    final shown = _filter == null ? desk.orders : desk.orders.where((o) => o.stage == _filter).toList();
    final fresh = desk.count(OrderStage.confirmed);
    return [
      Padding(
        padding: side,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (desk.offline) ...[
            InfoStrip(glyph: AraGlyph.wifiOff, tone: StripTone.ink, onTap: desk.load, child: const Text("You're offline. This list may be out of date. Tap to try again.")),
            const SizedBox(height: 12),
          ],
          IndigoPanel(
            radius: AraRadii.card,
            patternOpacity: 0.06,
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Eyebrow('To pack', color: AraColors.brassLight),
              const SizedBox(height: 6),
              Text(fresh == 0 ? 'All caught up' : '$fresh new ${fresh == 1 ? 'order' : 'orders'}', style: AraType.serif(30, color: AraColors.ivory)),
              const SizedBox(height: 6),
              Text('${desk.count(OrderStage.packed)} packed · ${desk.count(OrderStage.withRider)} with a rider', style: AraType.sans(13, color: AraColors.mist)),
            ]),
          ),
          const SizedBox(height: 12),
        ]),
      ),
      ChipScroller(padding: side, children: [
        AraChip('All ${desk.orders.length}', selected: _filter == null, onTap: () => setState(() => _filter = null)),
        for (final s in OrderStage.values) AraChip('${stageName(s)} ${desk.count(s)}', selected: _filter == s, onTap: () => setState(() => _filter = s)),
      ]),
      const SizedBox(height: 8),
      if (shown.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 36, 32, 0),
          child: Column(children: [
            const AraIcon(AraGlyph.box, size: 48, color: AraColors.stone),
            const SizedBox(height: 14),
            SerifTitle(_filter == null ? 'No orders yet' : 'Nothing here', size: 24, align: TextAlign.center),
            const SizedBox(height: 8),
            BodyText(_filter == null ? 'New orders appear here as soon as a customer pays.' : 'No orders are at this stage right now.', align: TextAlign.center),
          ]),
        ),
      for (final o in shown) Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: _OrderCard(order: o, desk: desk)),
    ];
  }
}

class _StageBadge extends StatelessWidget {
  const _StageBadge(this.stage);
  final OrderStage stage;

  @override
  Widget build(BuildContext context) => switch (stage) {
        OrderStage.confirmed => SmallBadge(label: stageName(stage), color: AraColors.laterite, background: AraColors.lateriteTint),
        OrderStage.delivered => SmallBadge(label: stageName(stage), color: AraColors.lagoonDeep, background: AraColors.lagoonTint),
        _ => SmallBadge(label: stageName(stage), color: AraColors.heatDeep, background: AraColors.heatTint),
      };
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.desk});
  final Order order;
  final BusinessDesk desk;

  @override
  Widget build(BuildContext context) {
    final o = order;
    return PaperCard(
      semanticLabel: '${o.id}, ${o.customer!.name}, ${stageName(o.stage)}, ${money(o.total, o.city)}',
      onTap: () => Nav.push<void>(context, BusinessOrderScreen(rowId: o.rowId!, desk: desk), name: '/business-order'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text('${o.id} · ${o.placedLabel} ${_time(o.placedAt!)}', style: AraType.sans(12.5, color: AraColors.stone))),
          const SizedBox(width: 8),
          _StageBadge(o.stage),
        ]),
        const SizedBox(height: 8),
        Text(o.customer!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AraType.sans(16, weight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(o.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: AraType.sans(13.5, color: AraColors.warm, height: 1.45)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text(o.city.label, style: AraType.sans(13, color: AraColors.stone))),
          Text(money(o.total, o.city), style: AraType.sans(14, weight: FontWeight.w700)),
        ]),
      ]),
    );
  }
}

/// One order in full, with the button that moves it along.
class BusinessOrderScreen extends StatelessWidget {
  const BusinessOrderScreen({super.key, required this.rowId, required this.desk});
  final String rowId;
  final BusinessDesk desk;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: desk,
        builder: (context, _) {
          final o = desk.byRow(rowId);
          if (o == null) {
            return const Scaffold(
              body: SafeArea(child: Column(children: [AraTopBar(title: 'Order'), Padding(padding: EdgeInsets.all(32), child: BodyText('This order is no longer available.'))])),
            );
          }
          final c = o.customer!;
          final busy = desk.isMoving(o);
          Widget section(String title, List<Widget> children) => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: PaperCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Eyebrow(title), const SizedBox(height: 8), ...children])),
              );
          final body = AraType.sans(14, height: 1.55);
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  AraTopBar(title: o.id),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      StepBar(step: o.stage.index + 1, of: 4, label: '${stageName(o.stage)} · placed ${o.placedLabel} at ${_time(o.placedAt!)}'),
                      if (o.returnBooked) ...[
                        const SizedBox(height: 12),
                        const InfoStrip(glyph: AraGlyph.returns, tone: StripTone.heat, child: Text('The customer has booked a return pickup.')),
                      ],
                      section('Items', [
                        for (final l in o.lines) LineRow(l.qty > 1 ? '${l.name} × ${l.qty}' : l.name, money(l.unitPrice * l.qty, o.city)),
                        if (o.wrapFee > 0) LineRow('Gift wrap', money(o.wrapFee, o.city)),
                        if (o.deliveryFee > 0) LineRow('Delivery', money(o.deliveryFee, o.city)),
                        if (o.credit > 0) LineRow('Sample credit', money(-o.credit, o.city)),
                        const Divider(height: 20, color: AraColors.line),
                        LineRow('Total', money(o.total, o.city), strong: true),
                      ]),
                      section('Customer', [
                        Text(c.name, style: AraType.sans(15, weight: FontWeight.w700)),
                        if (c.phone.isNotEmpty) SelectableText(c.phone, style: body),
                      ]),
                      section('Delivery', [
                        Text(o.slotLabel, style: AraType.sans(14, weight: FontWeight.w700)),
                        Text(c.address, style: body),
                        if (c.landmark.isNotEmpty) Text('Landmark: ${c.landmark}', style: body),
                        if (c.riderNote.isNotEmpty) Text('Note: ${c.riderNote}', style: body),
                      ]),
                      section('Payment', [Text(c.payment, style: body)]),
                      if (c.giftWrap != null)
                        section('Gift', [
                          Text('${GiftWrap.values.where((w) => w.name == c.giftWrap).firstOrNull?.label ?? c.giftWrap} wrap', style: body),
                          if (c.giftNote.isNotEmpty) Text('“${c.giftNote}”', style: AraType.serif(16, italic: true)),
                        ]),
                    ]),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: o.stage == OrderStage.delivered
                ? null
                : BottomActions(children: [
                    AraButton(busy ? 'Updating…' : _nextStep(o.stage), kind: AraButtonKind.primary, onPressed: busy
                        ? null
                        : () async {
                            final problem = await desk.advance(o);
                            if (problem != null && context.mounted) showNote(context, problem);
                          }),
                  ]),
          );
        },
      );
}
