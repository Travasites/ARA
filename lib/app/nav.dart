import 'package:material_ui/material_ui.dart';

import '../motion/routes.dart';
import '../state/app_state.dart';
import 'shell.dart';

/// Tab indexes inside [TabShell]. Verify is the centre button, not a tab.
abstract final class Tabs {
  static const maison = 0;
  static const shop = 1;
  static const bag = 2;
  static const me = 3;
}

abstract final class Nav {
  static const shellName = '/shell';

  static Future<T?> push<T>(BuildContext context, Widget page, {String? name}) =>
      Navigator.of(context).push<T>(AraRoute<T>(builder: (_) => page, settings: RouteSettings(name: name)));

  static Future<T?> replace<T>(BuildContext context, Widget page, {String? name}) =>
      Navigator.of(context).pushReplacement<T, Object?>(AraRoute<T>(builder: (_) => page, settings: RouteSettings(name: name)));

  /// Clears the stack and opens the tabbed app on [tab].
  static void toShell(BuildContext context, {int tab = Tabs.maison}) {
    AppScope.read(context).tab.value = tab;
    Navigator.of(context).pushAndRemoveUntil(
      AraRoute<void>(builder: (_) => const TabShell(), settings: const RouteSettings(name: shellName)),
      (_) => false,
    );
  }

  /// Returns to the tabbed app (wherever you are) and selects [tab].
  static void goTab(BuildContext context, int tab) {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar(); // it would cover the next screen
    AppScope.read(context).tab.value = tab;
    Navigator.of(context).popUntil((r) => r.settings.name == shellName || r.isFirst);
  }
}
