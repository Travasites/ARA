import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolling that follows the phone: lists bounce on iPhone and Mac, and keep the default feel elsewhere.
class AraScrollBehavior extends MaterialScrollBehavior {
  const AraScrollBehavior();

  @override
  TargetPlatform getPlatform(BuildContext context) => Theme.of(context).platform;

  /// Mouse and trackpad can drag too, so the app can be tested in a desktop browser.
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => switch (getPlatform(context)) {
        TargetPlatform.iOS || TargetPlatform.macOS => const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        _ => super.getScrollPhysics(context),
      };

  /// Dragging any list puts the keyboard away.
  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(BuildContext context) => ScrollViewKeyboardDismissBehavior.onDrag;
}
