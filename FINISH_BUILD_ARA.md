# FINISH_BUILD_ARA.md: finish, compile and simulate ÀRÀ on every platform

You are a senior Flutter engineer working in Claude Code on my Windows PC. Finish the **ÀRÀ** Flutter app in this folder, so that it:
- compiles cleanly;
- behaves like a native app on iPhone;
- passes all its tests;
- runs in simulation on the web (inside an iPhone frame), on an Android emulator and on the Windows desktop;
- has a ready path to a real iOS simulator.

Work through the phases below in order. Do the work yourself: run the commands, read the output, fix the code and run again. Stop only where this file says to ask me.

**Resuming:** if `BUILD_LOG.md` already exists, read it first and continue from the first phase that isn't marked done.

---

## What this project is

- **The brand:** ÀRÀ (Maison de parfum, Lagos) is a luxury perfume shopping app, Africa-first: Lagos, Accra and Nairobi. Tagline: "Made for the heat. Worn as a wonder."
- **Scope:** shop and checkout, **front end only**. Mock data, no back end, no real camera scanning, no payment SDK.
- **The app:** about 30 screens plus their states. All state lives in one `AppState` (a `ChangeNotifier` behind `AppScope`).
- **What it offers:**
  - Seal & Verify: a serial number under the cap;
  - sample first, with a 2 ml sample credit;
  - a heat guide for every scent;
  - local payments first: transfer, MoMo, M-Pesa, then card;
  - a city delivery promise.
- **Look:**
  - Colours: adire indigo `#141B30`, shea ivory `#F4EEE4`, brass `#B8914F`, laterite `#A4482B`, hibiscus `#7A1E3A`, lagoon `#2E6B5E`.
  - Type: Bodoni Moda (display) and Manrope (UI), both bundled with their OFL licences.
  - Icons: a 37-icon Seal set plus 16 utility glyphs, drawn in code. `tool/gen_icons.py` generates their Dart paths.
  - Motion: seven signature animations.
- **Testers' page:** a **Design QA gallery** under Settings opens every screen and state, shows the icons and has a motion lab.
- **Never compiled.** It was written without a Flutter SDK, so expect compile errors, wrong API names and layout overflows.
- **Read first:** `README.md`, `QA_PROMPT.md` (if it's here) and `pubspec.yaml` (for the package name). The README also lists three deliberate changes from the design:
  - Seal scan opens full screen, without the tab bar;
  - the Product header has a bag icon, where the mist animation lands;
  - "Sample" adds a 2 ml sample to the bag.
- **Design source of truth:** a PDF or PNG export of the ÀRÀ design canvas, if there is one in this folder. If there isn't, ask me for one before Phase 6.

## Rules

1. **Don't redesign.** These stay as they are, unless the design export shows a mistake:
   - the colours, fonts, icons, animations and layout;
   - the copy, prices and demo data.
2. **Smallest fix that works.** Keep all state in `AppState`. Don't restructure folders or rename public classes unless a compile error forces you to.
3. **Packages.** Allowed: `device_preview` (Phase 3), `cupertino_icons`, and `material_ui` + `cupertino_ui` (only for the Flutter 3.50 migration in Phase 1), plus the SDK packages `flutter_test` and `integration_test`. **Ask me before adding any other package.**
4. **Never cheat a check.** Don't turn off lints, skip or delete tests, loosen expectations, or add `// ignore:` to make problems disappear.
   - An overflow in a test is a real layout bug.
   - If a test itself is wrong (not the app), fix the test and explain why in `BUILD_LOG.md`.
5. **Git checkpoints.** Commit at the end of every phase with a clear message, so any step can be undone.
6. **Ask me first before you:**
   - install anything larger than about 500 MB;
   - change anything system-wide other than adding Flutter to my user PATH;
   - move or copy this project folder;
   - create a GitHub repository or push anything;
   - change a design decision or copy;
   - delete any file other than `test/widget_test.dart`.
7. **Windows shell.**
   - Your shell may be Git Bash. For PowerShell-only commands (winget, PATH changes), run `powershell.exe -NoProfile -Command "..."`.
   - The project path may contain spaces and non-English letters (`À`), so always quote it.
   - Before using a `winget` ID I give you, check it with `winget search`.
8. **`flutter run` never exits on its own.** Start it in the background, wait for the "Flutter run key commands" text or the DevTools link, check the log for errors, then stop it when you're done.
9. **When you're stuck.** If the same error survives three honest attempts, stop. Write in `BUILD_LOG.md` what you tried, then ask me.
10. **Keep `BUILD_LOG.md` current.** Update it after every phase, so that if you hit a usage limit, the next session can pick up where you stopped.

Keep a to-do list of the phases and tick them off as you go.

---

## Phase 0: tools (check first, install only what's missing)

1. Run and report the versions of: `git --version`, `flutter --version`, `dart --version`, `where flutter`, `flutter doctor -v`, `flutter devices`.
2. **Git.** If it's missing: `winget install --id Git.Git -e`.
3. **Flutter: needs stable 3.47 or newer**, because device_preview 3 requires it. Use the newest stable release.
   - **If Flutter is missing:** clone stable into a path with no spaces:
     `git clone https://github.com/flutter/flutter.git -b stable C:\dev\flutter`
     Then add `C:\dev\flutter\bin` to my **user** PATH, both permanently (with `[Environment]::SetEnvironmentVariable`) and for this session. Then run `flutter --version`.
   - **If Flutter is installed but older than 3.47:** `flutter channel stable`, then `flutter upgrade`.
4. **Chrome.** It must appear in `flutter devices`. If it doesn't, tell me.
5. **Android (for the emulator).** If `flutter doctor` shows no Android toolchain:
   - Ask me, then run `winget install --id Google.AndroidStudio -e`.
   - I'll open Android Studio once and finish its setup wizard. Tell me exactly which SDK parts to tick: SDK Platform (the latest API), Command-line Tools, Build-Tools, Platform-Tools and Emulator.
   - Then run `flutter doctor --android-licenses` and tell me to answer `y`.
   - If the emulator is slow or won't start, check that virtualization (Windows Hypervisor Platform) is on and tell me how to enable it.
6. **Windows desktop (optional, several GB).** Ask me first, then install Visual Studio Community (2022 or newer) with the **Desktop development with C++** workload.
   - If Flutter later says plugins need symlink support, tell me to turn on Developer Mode (`start ms-settings:developers`).
7. **Python 3** is only needed if you have to regenerate the icons with `tool/gen_icons.py`. Don't install it unless the generated icon file is missing or broken.

**Done when:** `flutter doctor` is green for Flutter and Chrome, and for Android and Visual Studio if I agreed to install them. Log the versions in `BUILD_LOG.md`.

## Phase 1: project bootstrap

1. `git init`, then `git config core.longpaths true`. Commit everything as **"Baseline: ÀRÀ v1 as delivered"**.
2. In `pubspec.yaml`, raise the environment to `sdk: ">=3.8.0 <4.0.0"` and `flutter: ">=3.47.0"`.
3. Create the platform folders. Use the package name from `pubspec.yaml`:
   `flutter create . --platforms=android,ios,web,windows --project-name <name from pubspec> --org africa.ara`
   - Leave out `windows` if Visual Studio isn't installed.
   - If `test/widget_test.dart` appears, delete it.
4. `flutter pub get`.
5. **On Flutter 3.50 or newer**, `package:flutter/material.dart` is deprecated. Migrate with Flutter's own tool:
   ```
   flutter pub add material_ui cupertino_ui
   dart fix --apply --code=migrate_design_widgets
   ```
   Then make sure no file still mixes `package:flutter/material.dart` with `package:material_ui/...`: their types don't match.
6. **Android and the folder name.** Run `flutter build apk --debug`. If Gradle rejects the non-English path (`À`), add `android.overridePathCheck=true` to `android/gradle.properties` and try again. If it still fails, ask me before copying the project to `C:\dev\ara_app`.
7. Commit: **"Add platform folders"**.

## Phase 2: compile clean

1. Run `flutter analyze` and fix everything: errors first, then warnings, then infos. Loop until it prints **No issues found!**
2. **Check uncertain APIs against the real Flutter SDK source, don't guess.** In particular: `Color.withValues`, text scaling (`TextScaler`), page-route and transition classes, `MediaQuery` helpers, and anything animation-related in the seven signature motions.
3. Run `flutter build web --debug` as a second compile check.
4. Commit: **"Compile clean"**.

## Phase 3: iPhone behaviour and Device Preview

ÀRÀ stays a **MaterialApp** with its own luxury look; don't convert it to `CupertinoApp`. What iPhone users notice is **behaviour**, so make it follow the platform:

1. **Device Preview**
   - Add `device_preview` (3.x) and `cupertino_icons` to `pubspec.yaml`.
   - In `lib/main.dart`, call `DevicePreview.enable(enabled: !kReleaseMode);` before `runApp`. After `runApp`, apply the iPhone 16 Pro preset: `DevicePreview.maybeController?.applyPreset(DevicePresets.iPhone16Pro)`, with `DevicePresets` from `package:device_preview/presets.dart`. Check these names against the installed package source.
   - Version 3 needs no builder wrapper, and release builds stay clean.
   - Also add a debug-only switch: `--dart-define=ARA_PLATFORM=ios` sets `debugDefaultTargetPlatformOverride = TargetPlatform.iOS`.
2. **Theme per platform.** Build the theme with `platform: defaultTargetPlatform`, read on every app build and cached per (light/dark, platform) pair, so Device Preview can switch between an iPhone and an Android phone. On iOS and macOS, turn off ink ripples (`NoSplash.splashFactory`) and use a faint press highlight instead.
3. **Page transitions.** The app's page route must give the iOS slide **with the swipe-back gesture from the left edge**: base it on `MaterialPageRoute`, which takes its animation from the theme. If ÀRÀ has its own fade, keep it for Windows, Linux and the web host with a custom `PageTransitionsBuilder`. Reduce motion makes the durations zero, and swipe-back still works.
4. **Scrolling.** Add an app `ScrollBehavior` that:
   - uses `BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())` on iOS and macOS, and the default elsewhere;
   - reads the platform from `Theme.of(context).platform`;
   - lets the mouse and trackpad drag, for Chrome testing.

   Forms put the keyboard away when you drag (`keyboardDismissBehavior: onDrag`).
5. **Dialogs.** Every confirmation uses `showAdaptiveDialog` with `AlertDialog.adaptive`. On iOS, its buttons are `CupertinoDialogAction`, with `isDestructiveAction` for remove and cancel actions. Make one shared helper for this.
6. **Safe areas**
   - Headers clear the Dynamic Island.
   - Lists scroll under the home indicator, but their last item stops above it: add `MediaQuery.paddingOf(context).bottom` to the list's bottom padding.
   - Bottom action bars and the tab bar sit above the home indicator.
   - Over dark screens (adire indigo), the status bar text is light: use `AnnotatedRegion<SystemUiOverlayStyle>`.
7. **Touch targets.** Everything tappable is at least **44 × 44 pt**: chips, text links, steppers and icon buttons. For a smaller visual, add tappable padding around it.
8. **Text size.** Follow the phone's text size up to **200%** (`MediaQuery.withClampedTextScaling(maxScaleFactor: 2.0)` in the app builder). Cap the tab-bar labels at 1.3×.
   - Fixed-height hero cards become `minHeight` boxes that grow.
   - Grids divide their cell aspect ratio by the text growth.
   - Full-screen empty states scroll instead of overflowing.
9. **Quitting the app.** `SystemNavigator.pop()` runs only on Android; Apple rejects apps that close themselves.
10. **Other Material widgets.** List each one (toasts, bottom sheets, text fields, sliders, switches), with what you did for iOS: `Slider.adaptive`, an iOS-sized switch and so on. Keep the branded ones.
11. **Write `IOS_PREVIEW.md`** for this app. Include:
    - how to run `flutter run -d chrome` and open the **device_preview** tab in DevTools;
    - a table of what changed for iOS;
    - the iPhone checklist: iPhone SE 375×667, iPhone 16 393×852, iPhone 16 Pro 402×874, iPhone 16 Pro Max 440×956, and landscape;
    - text sizes: 0.8×, 1.0×, 1.35×, 1.65×, about 1.95×, then above 2× (capped);
    - bold text, reduce motion, the keyboard, and the swipe-back walk.

Run `flutter analyze` again (it must be clean), then commit: **"iPhone behaviour and Device Preview"**.

## Phase 4: tests

1. Run the existing `flutter test` and fix it until it passes.
2. **Add a test helper.** It should:
   - load the real fonts (Bodoni Moda and Manrope) with `FontLoader`, so text widths match the phone;
   - create a test `AppState` with timers off;
   - provide `pumpScreen(tester, screen, phone:, textScale:)`. It sets the view size, the device pixel ratio and `FakeViewPadding` for the status bar and home indicator.
   - Phones: iPhone SE (375×667, top 20), iPhone 16 Pro (402×874, top 62, bottom 34), iPhone 16 Pro Max (440×956, top 62, bottom 34), and a 360×740 Android phone.
   - Also provide `settle()`, which pumps a fixed number of frames. **Never use `pumpAndSettle`**: looping animations never settle.
3. **Add a smoke test.** It renders **every screen in the Design QA gallery** on:
   - iPhone SE at 1.0×, iPhone 16 Pro at 1.3×, iPhone 16 Pro Max at 1.0×, and the Android phone at 1.3×;
   - iPhone SE at 2.0× text.

   Use `TargetPlatformVariant.only(TargetPlatform.iOS)` (or `.android`). Never set `debugDefaultTargetPlatformOverride` by hand in tests. Expect no exceptions. Fix every overflow in the layout.
4. **Add iPhone tests:** lists bounce, nothing ripples, and a destructive confirmation shows a `CupertinoAlertDialog`.
5. **Add integration tests** (`integration_test`) in `integration_test/shop_flows_test.dart`. Name the steps after the real screens in the QA gallery, and cover:
   - first launch → onboarding → home or discover;
   - browse or search → product → heat guide → **Sample** (2 ml) → add the full size → bag;
   - checkout with **transfer**, then again with **MoMo** and **M-Pesa** → order confirmed → order tracking, if it exists;
   - **Seal & Verify**: mock scan → a verified result, and an unverified result if there is one;
   - wishlist or saved items, and the account or settings screens.
6. **Done when:** all tests pass. Commit: **"Tests green"**.

## Phase 5: run in simulation

**A. Web, inside an iPhone frame**
- Run `flutter run -d chrome` in the background. Confirm the app starts inside the iPhone 16 Pro frame with no errors in the log.
- Then tell me to open the DevTools link and its **device_preview** tab, and give me the short checklist from `IOS_PREVIEW.md` to click through.

**B. Screenshots you can look at yourself**
- Add a golden-screenshot test that renders every screen on the four phones (iPhones with the iOS variant) and on an iPhone SE at 2.0× text. If device_preview 3's `DevicePreviewBindingMixin` can draw the device frames, use it.
- Keep it **out of the default `flutter test` run**: give it its own folder or tag, and its own command.
- Write the PNGs to `screenshots/<device>/<screen>.png`, then **open and look at them**. Note anything that is cut off, misaligned, unreadable, or hidden under the Dynamic Island or the home indicator, fix it, and generate them again.

**C. Android emulator**
- Create an emulator if none exists (`flutter emulators --create --name ara_pixel`; install a system image with `sdkmanager` if one is needed) and launch it.
- `flutter run -d <emulator>`. Save screenshots with `flutter screenshot -o screenshots/android/<name>.png` for Home, Product, Bag, Checkout, Seal & Verify and Order confirmed.
- `flutter test integration_test -d <emulator>`.
- Check that Android back moves up each tab's own stack.

**D. Windows desktop** (if Visual Studio is installed)
- `flutter run -d windows` (it opens inside the iPhone frame).
- `flutter test integration_test -d windows`.

**E. iOS.** A real iOS simulator needs macOS, so don't try one locally. Instead:
1. Cover iOS with the iOS-variant goldens, the iPhone tests and my Device Preview check.
2. Write `.github/workflows/ios-simulator.yml` for a GitHub `macos-latest` runner. It should:
   - set up stable Flutter;
   - run `flutter pub get` and `flutter test`;
   - pick an available iPhone simulator with `xcrun simctl list devices available` and boot it;
   - run `flutter test integration_test -d <that simulator>` and `flutter build ios --simulator --debug`;
   - upload the logs and screenshots as artifacts.

   **Don't create a repository or push without asking me.** Explain how I'd turn it on.

Commit: **"Simulation runs and screenshots"**.

## Phase 6: visual check against the design

Compare your screenshots with the design export.
- Fix real mismatches: spacing, colour, type, missing elements, wrong copy.
- Leave alone the three deliberate changes in the README, and the iOS behaviour from Phase 3.
- List anything you're unsure about rather than changing it.

Commit: **"Visual fixes against the design"**.

## Phase 7: report

Finish `BUILD_LOG.md` with:
- the tool versions (Flutter, Dart, Android SDK, Visual Studio);
- what you changed, file by file, and why;
- the test results;
- an index of the screenshots;
- the exact commands to run each platform;
- anything still open.

Update `README.md`: platforms (iOS, Android, web, Windows), Flutter 3.47 or newer, and the new packages.

Then print a short summary here in the terminal, and tell me the three things I should look at first in Device Preview.
