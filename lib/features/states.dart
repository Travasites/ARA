import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/city.dart';
import '../motion/signature.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'checkout.dart';
import 'discover.dart';

// The four states from the canvas: empty bag, loading, offline, payment window closed.

class EmptyBagState extends StatelessWidget {
  const EmptyBagState({super.key});

  @override
  Widget build(BuildContext context) {
    final city = AppScope.of(context).city;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 56, 32, 0),
      child: Column(children: [
        const SealMark(size: 110, fill: AraColors.sand, ring: AraColors.brass, letter: AraColors.brassText, semanticLabel: null),
        const SizedBox(height: 24),
        const SerifTitle('Your bag is empty', size: 28, align: TextAlign.center),
        const SizedBox(height: 10),
        BodyText('Start small: a 2 ml sample is ${money(bottlePrice(city, Volume.ml2), city)}, and its price comes off a full bottle later.', align: TextAlign.center),
        const SizedBox(height: 24),
        AraButton('Try a sample', kind: AraButtonKind.primary, onPressed: () => Nav.push<void>(context, const DiscoverySetScreen(), name: '/discovery')),
        const SizedBox(height: 10),
        AraButton('Browse the collection', kind: AraButtonKind.subtle, onPressed: () => AppScope.read(context).tab.value = Tabs.shop),
      ]),
    );
  }
}

class CollectionSkeleton extends StatelessWidget {
  const CollectionSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading scents',
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 22,
            crossAxisSpacing: 16,
            childAspectRatio: 0.62,
            children: List.generate(
              4,
              (_) => const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: SkeletonBox(height: double.infinity)),
                SizedBox(height: 12),
                FractionallySizedBox(widthFactor: 0.7, child: SkeletonBox(height: 16, radius: 8)),
                SizedBox(height: 8),
                FractionallySizedBox(widthFactor: 0.5, child: SkeletonBox(height: 12, radius: 6)),
              ]),
            ),
          ),
        ),
      );
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) => InfoStrip(
        glyph: AraGlyph.wifiOff,
        tone: StripTone.ink,
        child: Text.rich(TextSpan(children: [
          TextSpan(text: "You're offline. ", style: AraType.sans(13, weight: FontWeight.w700, color: AraColors.ivory)),
          const TextSpan(text: 'Your bag is saved on this phone. Checkout opens when you reconnect.'),
        ])),
      );
}

class OfflineState extends StatelessWidget {
  const OfflineState({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
        child: Column(children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: AraColors.paper, shape: BoxShape.circle, border: Border.all(color: AraColors.line)),
            alignment: Alignment.center,
            child: const AraIcon(AraGlyph.wifiOff, size: 44),
          ),
          const SizedBox(height: 22),
          const SerifTitle('No connection', size: 26, align: TextAlign.center),
          const SizedBox(height: 10),
          const BodyText('You can still read scent notes, heat guides and your certificates.', align: TextAlign.center),
          const SizedBox(height: 24),
          AraButton('Try again', glyph: AraGlyph.refresh, onPressed: () => AppScope.read(context).setFlag('qa.offline', false)),
        ]),
      );
}

/// Shown when the one-time transfer account expires before money arrives.
class PaymentClosedScreen extends StatelessWidget {
  const PaymentClosedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const AraTopBar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(children: [
                const SizedBox(height: 24),
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(color: AraColors.lateriteTint, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const AraIcon(AraGlyph.clock, size: 44, color: AraColors.laterite),
                ),
                const SizedBox(height: 22),
                const SerifTitle('The transfer window closed', size: 28, align: TextAlign.center, height: 1.2),
                const SizedBox(height: 10),
                const BodyText('No money was taken and your bag is saved. If you sent money after it closed, the concierge will match it to your order.', align: TextAlign.center),
                const SizedBox(height: 22),
                PaperCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  child: Column(children: [
                    LineRow('Order total', money(state.total, state.city)),
                    const Divider(height: 1, color: AraColors.line),
                    LineRow('Charged', money(0, state.city), valueColor: AraColors.lagoon),
                  ]),
                ),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Get a new account number', onPressed: () {
          state.openTransferWindow();
          Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const PayTransferScreen()));
        }),
        AraButton('Pay another way', kind: AraButtonKind.subtle, onPressed: () => Navigator.of(context).maybePop()),
        AraButton('I already sent it', kind: AraButtonKind.quiet, upper: false, glyph: AraGlyph.chat,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('The concierge will message you on WhatsApp within 10 minutes.')))),
      ]),
    );
  }
}
