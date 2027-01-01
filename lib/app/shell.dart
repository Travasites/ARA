import 'package:material_ui/material_ui.dart';

import '../features/bag.dart';
import '../features/maison.dart';
import '../features/me.dart';
import '../features/shop.dart';
import '../features/verify.dart';
import '../motion/press_scale.dart';
import '../motion/signature.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/icons/ara_icon.dart';
import 'nav.dart';

/// The tabbed app: Maison, Shop, Verify (centre seal button), Bag, Me.
class TabShell extends StatelessWidget {
  const TabShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: state.tab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(
          index: index,
          children: [
            for (final (i, page) in const [HomeScreen(), CollectionScreen(), BagScreen(), MeScreen()].indexed)
              TickerMode(enabled: i == index, child: page),
          ],
        ),
        bottomNavigationBar: AraTabBar(
          index: index,
          bagCount: state.bagCount,
          onSelect: (i) => state.tab.value = i,
          onVerify: () => Nav.push<void>(context, const SealScanScreen(), name: '/scan'),
        ),
      ),
    );
  }
}

class AraTabBar extends StatelessWidget {
  const AraTabBar({super.key, required this.index, required this.bagCount, required this.onSelect, required this.onVerify});
  final int index;
  final int bagCount;
  final ValueChanged<int> onSelect;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    Widget tab(int i, AraGlyph g, String label, {int badge = 0}) {
      final on = index == i;
      final icon = AraIconAccent(
        color: on ? AraColors.lagoon : AraColors.brass,
        child: AraIcon(g, size: 24, color: on ? AraColors.ink : AraColors.stone, strokeWidth: on ? 1.6 : 1.5),
      );
      return Expanded(
        child: PressScale(
          onTap: () => onSelect(i),
          selected: on,
          semanticLabel: badge > 0 ? '$label, $badge items' : label,
          scale: 0.92,
          focusRadius: AraRadii.small,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (badge > 0 || i == Tabs.bag) BagBadge(count: badge, child: icon) else icon,
                  const SizedBox(height: 3),
                  Text(label, style: AraType.sans(11, weight: on ? FontWeight.w700 : FontWeight.w600, color: on ? AraColors.ink : AraColors.stone)),
                  const SizedBox(height: 3),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(color: on ? AraColors.brass : Colors.transparent, shape: BoxShape.circle),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(color: AraColors.paper, border: Border(top: BorderSide(color: AraColors.line))),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3, // The bar keeps its height, so its labels stop growing here.
          child: SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(width: 8),
                tab(Tabs.maison, AraGlyph.maison, 'Maison'),
                tab(Tabs.shop, AraGlyph.shop, 'Shop'),
                Expanded(
                  child: PressScale(
                    onTap: onVerify,
                    semanticLabel: 'Verify a bottle',
                    scale: 0.92,
                    child: OverflowBox(
                      alignment: Alignment.bottomCenter,
                      maxHeight: 96,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AraColors.ink,
                            shape: BoxShape.circle,
                            border: Border.all(color: AraColors.paper, width: 3),
                          ),
                          alignment: Alignment.center,
                          child: const AraIcon(AraGlyph.verify, size: 28, color: AraColors.ivory, accent: AraColors.brassLight),
                        ),
                        const SizedBox(height: 2),
                        ExcludeSemantics(child: Text('Verify', style: AraType.sans(11, weight: FontWeight.w600, color: AraColors.stone))),
                        const SizedBox(height: 11),
                      ]),
                    ),
                  ),
                ),
                tab(Tabs.bag, AraGlyph.bag, 'Bag', badge: bagCount),
                tab(Tabs.me, AraGlyph.me, 'Me'),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
