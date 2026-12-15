# QA prompt for Claude Code (Desktop)

Copy everything below the line into Claude Code, opened in the `ara_app` folder.

---

You are QA-testing and finishing **ÀRÀ**, the Flutter front end of a luxury perfume shopping app. It must look and behave like the approved design canvas, "ÀRÀ — App Screens v1". Work through the phases in order. After each phase, report what you changed, then continue.

**Rules**
- Keep the design: colours, type, spacing, radii and copy come from `lib/theme/` and the existing widgets. Don't restyle.
- Front end only. Don't add a back end or payment SDK.
- Don't add packages unless a phase says so. The app is SDK-only on purpose.
- Every fix keeps Reduce motion working and keeps tap targets at 44 px or more.

**Phase 1: Compile**
1. Run `flutter create --platforms=android,ios,web --org com.ara .`, then `flutter pub get`.
2. Run `flutter analyze` and fix every error and warning. If a Flutter API was renamed in this SDK version, use the current name. Don't silence the analyzer.
3. Run `flutter test`. If a screen overflows, fix its layout (wrap, flex, scroll) rather than shrinking text below the canvas sizes.

**Phase 2: Chrome walk-through**
1. Run `flutter run -d chrome` at a 390 × 844 viewport.
2. Walk this flow: Splash › Welcome (try all three cities) › Sign in › Maison › Product › Add to bag (watch the mist) › Bag › Checkout › Delivery › Payment › Review › Pay by transfer › I've sent the money › Order confirmed › Track.
3. Then open every entry in **Settings › Design QA gallery › Screens**. For each screen, check:
   - nothing is clipped or overlapping;
   - the text is right for the chosen city;
   - every button does something sensible;
   - back always works.
4. In the gallery's **Icons** tab, check all 53 glyphs at 20–48 px, on ivory and on indigo.

**Phase 3: Motion review**

Replay all seven animations in the **Motion** tab:
- seal reveal and stamp
- mist and badge pop
- note rise
- heat shimmer (drag the temperature)
- verify sweep
- bottle turn (drag, flick, arrow keys)
- countdown

For each one, check that it plays smoothly, settles, and has a still version when Reduce motion is on. List any timing that feels off, and ask me before changing motion tokens in `lib/theme/motion.dart`.

**Phase 4: Android**

Run on a mid-range Android phone or an emulator. Check:
- startup time and scroll smoothness, using profile mode and the performance overlay;
- the keyboard covering fields on Sign in, Verify by code and the Gift note;
- system back on every screen;
- text scale at 1.3×.

**Phase 5: Report**

Give me a short table with these columns: screen or animation, issue, fix made or proposed. End with anything that needs my decision.
