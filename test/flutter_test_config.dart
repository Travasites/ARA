import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Runs before every test file. Loading the fonts here, not inside a test, matters: loading sends a
/// "fonts changed" message that schedules a frame, and a test that ended first would fail for it.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAraFonts();
  await testMain();
}
