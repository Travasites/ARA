# Why this copy exists

`device_preview` 3.0.0 (the newest release when this was added, 15 December 2026) does not compile on Flutter 3.50:
the SDK added `PlatformDispatcher.resetInternalState()`, and the package's `PreviewPlatformDispatcher` doesn't implement it.

This is the published 3.0.0 package (MIT, see `LICENSE`) with **one method added**, in
`lib/src/binding/preview_platform_dispatcher.dart`:

```dart
@override
void resetInternalState() => host.resetInternalState();
```

Two housekeeping changes: the `screenshots:` list is gone from `pubspec.yaml` (the images aren't copied), and
`analysis_options.yaml` uses the default analyzer rules, because the package's own file needs `flutter_lints`.

The `extension/` folder (the 49 MB DevTools tab) is ignored by git. On a fresh clone, the app runs without it; to get the
device_preview tab back, copy `extension/` from the pub cache (`flutter pub cache add device_preview -v 3.0.0`).

**Remove this** when a newer device_preview supports Flutter 3.50: delete the `dependency_overrides` block in `pubspec.yaml`
and this folder, then run `flutter pub upgrade device_preview`.
