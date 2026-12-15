import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:material_ui/material_ui.dart';

import '../../theme/ara_theme.dart';

/// The one confirmation dialog: the system alert on iPhone and Mac, the ÀRÀ card elsewhere.
/// Returns true only when the person picks [confirmLabel].
Future<bool> showAraConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final ok = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) {
      final apple = isApple(context);
      void close(bool value) => Navigator.of(context).pop(value);
      return AlertDialog.adaptive(
        backgroundColor: AraColors.paper,
        shape: const RoundedRectangleBorder(borderRadius: AraRadii.card),
        title: Text(title, style: apple ? null : AraType.serif(24)),
        content: Text(message, style: apple ? null : AraType.sans(14, color: AraColors.stone, height: 1.5)),
        actions: apple
            ? [
                CupertinoDialogAction(isDefaultAction: destructive, onPressed: () => close(false), child: Text(cancelLabel)),
                CupertinoDialogAction(isDestructiveAction: destructive, onPressed: () => close(true), child: Text(confirmLabel)),
              ]
            : [
                TextButton(onPressed: () => close(false), child: Text(cancelLabel, style: AraType.sans(14, weight: FontWeight.w700))),
                TextButton(
                  onPressed: () => close(true),
                  child: Text(confirmLabel, style: AraType.sans(14, weight: FontWeight.w700, color: destructive ? AraColors.laterite : null)),
                ),
              ],
      );
    },
  );
  return ok ?? false;
}
