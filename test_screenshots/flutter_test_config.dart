import 'dart:async';
import 'dart:io';


import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/test_helpers.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  await loadAraFonts();
  // Phones supply their own monospace font; tests have none, so borrow one from this computer.
  for (final path in const ['C:/Windows/Fonts/consolab.ttf', '/System/Library/Fonts/Menlo.ttc']) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = file.readAsBytesSync();
    await (FontLoader('monospace')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    break;
  }
  await testMain();
}
