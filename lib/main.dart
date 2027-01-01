import 'dart:async' show unawaited;

import 'package:device_preview/device_preview.dart';
import 'package:device_preview/presets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/ara_app.dart';
import 'services/local_store.dart';
import 'services/supabase_services.dart';
import 'state/app_state.dart';

/// Debug only: `--dart-define=ARA_PLATFORM=ios` makes the app behave as it does on iPhone
/// even when Device Preview isn't simulating a phone.
const _platform = String.fromEnvironment('ARA_PLATFORM');

Future<void> main() async {
  // Must come before anything that creates the widgets binding. Does nothing in release builds.
  // In a debug browser, add ?frame=off to the address to fill the window instead of showing a phone.
  DevicePreview.enable(enabled: !kReleaseMode && !Env.configured && Uri.base.queryParameters['frame'] != 'off');
  if (kDebugMode && _platform == 'ios') {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  }
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  if (Env.configured) {
    WidgetsFlutterBinding.ensureInitialized();
    final state = AppState(services: await connectSupabase(), store: await PrefsStore.open());
    unawaited(state.start());
    runApp(AraApp(state: state));
    return;
  }
  // No back end configured: the design demo, with sample data.
  assert(() {
    debugPrint('Running with sample data. Add --dart-define-from-file=config/app.json for the live back end.');
    return true;
  }());
  runApp(AraApp(state: AppState()));
  if (DevicePreview.maybeController case final preview?) {
    unawaited(preview.applyPreset(DevicePresets.iPhone17ProMax));
  }
}
