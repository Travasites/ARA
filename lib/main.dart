import 'dart:async' show unawaited;

import 'package:device_preview/device_preview.dart';
import 'package:device_preview/presets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/ara_app.dart';
import 'state/app_state.dart';

/// Debug only: `--dart-define=ARA_PLATFORM=ios` makes the app behave as it does on iPhone
/// even when Device Preview isn't simulating a phone.
const _platform = String.fromEnvironment('ARA_PLATFORM');

void main() {
  // Must come before anything that creates the widgets binding. Does nothing in release builds.
  // In a debug browser, add ?frame=off to the address to fill the window instead of showing a phone.
  DevicePreview.enable(enabled: !kReleaseMode && Uri.base.queryParameters['frame'] != 'off');
  if (kDebugMode && _platform == 'ios') {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  }
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(AraApp(state: AppState()));
  if (DevicePreview.maybeController case final preview?) {
    unawaited(preview.applyPreset(DevicePresets.iPhone17ProMax));
  }
}
