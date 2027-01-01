import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../app/nav.dart';
import '../data/catalog.dart';
import '../motion/signature.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'me.dart';

// ─────────────────────────────── 15 · Seal scan ───────────────────────────────

/// Front-end scan: the viewfinder is drawn, and a match is simulated after a
/// moment. Connect a camera/barcode package here when the back end is ready.
class SealScanScreen extends StatefulWidget {
  const SealScanScreen({super.key, this.demoSerial = 'ÀR7K-Q2M9', this.autoFind = true});
  final String demoSerial;
  final bool autoFind;

  @override
  State<SealScanScreen> createState() => _SealScanScreenState();
}

class _SealScanScreenState extends State<SealScanScreen> {
  bool _found = false;
  bool _torch = false;
  Timer? _find;
  Timer? _go;

  @override
  void initState() {
    super.initState();
    if (widget.autoFind) _find = Timer(const Duration(milliseconds: 2600), _onFound);
  }

  void _onFound() {
    if (!mounted || _found) return;
    setState(() => _found = true);
    _go = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      final result = AppScope.read(context).verifySerial(widget.demoSerial);
      Nav.replace<void>(context, CertificateScreen(result: result), name: '/certificate');
    });
  }

  @override
  void dispose() {
    _find?.cancel();
    _go?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AraColors.scanBlack,
        body: SafeArea(
          child: ListView(children: [
            AraTopBar(
              title: 'Verify a bottle',
              color: AraColors.ivory,
              backGlyph: AraGlyph.close,
              trailing: [
                IconTap(AraGlyph.flash, label: _torch ? 'Turn torch off' : 'Turn torch on', color: _torch ? AraColors.brassLight : AraColors.ivory,
                    onTap: () => setState(() => _torch = !_torch)),
              ],
            ),
            const SizedBox(height: 36),
            Center(child: VerifySweep(found: _found, child: const _CapCloseUp())),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(children: [
                Semantics(
                  liveRegion: true,
                  child: Eyebrow(_found ? 'Serial found' : 'Looking for the serial…', color: _found ? const Color(0xFF8FD3BE) : AraColors.brassLight),
                ),
                const SizedBox(height: 12),
                SerifTitle('Lift the cap seal and centre the code in the ring', size: 26, color: AraColors.ivory, align: TextAlign.center, height: 1.2),
                const SizedBox(height: 10),
                const BodyText('Hold still for a second in good light. Your camera only reads the code; nothing is saved.', size: 13.5, color: AraColors.mist, align: TextAlign.center),
              ]),
            ),
          ]),
        ),
        bottomNavigationBar: BottomActions(children: [
          AraButton(_found ? 'Checking…' : 'Scanning', kind: AraButtonKind.light, glyph: AraGlyph.scan, onPressed: _found ? null : _onFound),
          AraButton('Type the code instead', kind: AraButtonKind.onDark, upper: false,
              onPressed: () => Nav.replace<void>(context, const VerifyCodeScreen(), name: '/verify-code')),
        ]),
      ),
    );
  }
}

class _CapCloseUp extends StatelessWidget {
  const _CapCloseUp();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Bottle cap with the seal lifted, showing the serial',
        image: true,
        child: SizedBox.square(
          dimension: 200,
          child: Stack(alignment: Alignment.center, children: [
            const SealMark(size: 200, semanticLabel: null),
            Container(
              width: 124,
              height: 34,
              decoration: BoxDecoration(color: AraColors.paper, borderRadius: BorderRadius.circular(6)),
              alignment: Alignment.center,
              // Part of the drawing, so it doesn't follow the text size.
              child: Text('ÀR7K-Q2M9', textScaler: TextScaler.noScaling, style: AraType.mono(15, color: AraColors.ink, letterSpacing: 1.5)),
            ),
          ]),
        ),
      );
}

// ─────────────────────────────── 16 · Verified certificate ───────────────────────────────

class CertificateScreen extends StatelessWidget {
  const CertificateScreen({super.key, required this.result});
  final VerifyResult result;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = result.certificate;
    final outcome = result.outcome;
    if (c == null || outcome == VerifyOutcome.notRecognised) return const _NotRecognised();
    final s = scentById(c.scentId);
    final saved = state.certificates.any((x) => x.serial == c.serial);
    final (Color badge, AraGlyph glyph, String title, String body) = switch (outcome) {
      VerifyOutcome.genuineFirst => (AraColors.lagoon, AraGlyph.check, 'Genuine ÀRÀ', 'This serial was made by the maison and is being verified for the first time.'),
      VerifyOutcome.genuineAgain => (AraColors.lagoon, AraGlyph.check, 'Genuine ÀRÀ', 'This is your bottle. It is already in your certificates.'),
      _ => (AraColors.laterite, AraGlyph.info, 'Verified before, elsewhere', 'This serial is genuine but was first verified on another account. If you just bought it as new, ask the concierge before opening it.'),
    };
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            AraTopBar(title: 'Certificate', trailing: [IconTap(AraGlyph.share, label: 'Share certificate', onTap: () => copyText(context, 'ÀRÀ certificate: ${scentById(c.scentId).name}, ${c.volume.label}, serial ${c.serial}.', 'Certificate details copied.'))]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                const SizedBox(height: 8),
                SealStampBadge(color: badge, glyph: glyph),
                const SizedBox(height: 18),
                SerifTitle(title, size: 32, align: TextAlign.center),
                const SizedBox(height: 8),
                BodyText(body, align: TextAlign.center),
                const SizedBox(height: 22),
                PaperCard(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  child: Stack(clipBehavior: Clip.none, children: [
                    const Positioned(right: -46, top: -48, child: Opacity(opacity: 0.16, child: SealMark(size: 130, semanticLabel: null))),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Eyebrow('Certificate of authenticity', color: AraColors.brassText),
                      const SizedBox(height: 8),
                      Text(s.name, style: AraType.serif(24)),
                      const SizedBox(height: 14),
                      for (final (k, v) in [
                        ('Scent', '${s.name}, ${s.concentration.split(' ').first.toLowerCase()}'),
                        ('Size', c.volume.label),
                        ('Batch', c.batch),
                        ('Filled', c.filled),
                        ('Serial', c.serial),
                        ('First verified', c.firstVerified),
                      ])
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AraColors.line))),
                          child: Row(children: [
                            Text(k, style: AraType.sans(13.5, color: AraColors.stone)),
                            const SizedBox(width: 12),
                            Expanded(child: Text(v, textAlign: TextAlign.right, style: AraType.sans(13.5, weight: FontWeight.w700))),
                          ]),
                        ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 14),
                const InfoStrip(
                  glyph: AraGlyph.info,
                  tone: StripTone.heat,
                  child: Text("If this code is ever scanned again somewhere else, we'll tell you. A genuine serial is verified once, by its first owner."),
                ),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton(saved ? 'Saved to my certificates' : 'Save to my certificates', glyph: saved ? AraGlyph.check : AraGlyph.certificate,
            onPressed: saved || outcome == VerifyOutcome.seenElsewhere ? null : () => state.saveCertificate(c)),
        AraButton('Something looks wrong? Ask the concierge', kind: AraButtonKind.subtle, upper: false, glyph: AraGlyph.chat,
            onPressed: () => showConcierge(context)),
      ]),
    );
  }
}

/// The stamped result badge on the certificate (pops in with the seal spring).
class SealStampBadge extends StatelessWidget {
  const SealStampBadge({super.key, required this.color, required this.glyph});
  final Color color;
  final AraGlyph glyph;

  @override
  Widget build(BuildContext context) => RiseIn(
        distance: 12,
        child: Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: AraIcon(glyph, size: 40, color: Colors.white, accent: Colors.white, strokeWidth: 2.2),
        ),
      );
}

class _NotRecognised extends StatelessWidget {
  const _NotRecognised();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            const AraTopBar(title: 'Not recognised'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                const SizedBox(height: 20),
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(color: AraColors.lateriteTint, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const AraIcon(AraGlyph.info, size: 44, color: AraColors.laterite),
                ),
                const SizedBox(height: 22),
                const SerifTitle("We couldn't match this code", size: 28, align: TextAlign.center),
                const SizedBox(height: 10),
                const BodyText('Check the characters and try again. If it still fails, the bottle may not be ours.', align: TextAlign.center),
                const SizedBox(height: 24),
                const _IfItFails(),
              ]),
            ),
          ]),
        ),
        bottomNavigationBar: BottomActions(children: [
          AraButton('Try again', onPressed: () => Nav.replace<void>(context, const VerifyCodeScreen(), name: '/verify-code')),
          AraButton('Message the concierge', kind: AraButtonKind.subtle, upper: false, glyph: AraGlyph.chat,
              onPressed: () => showConcierge(context)),
        ]),
      );
}

class _IfItFails extends StatelessWidget {
  const _IfItFails();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow("If a code doesn't check out"),
          const SizedBox(height: 12),
          for (final (g, t) in const [
            (AraGlyph.lock, 'Keep the bottle sealed and unused.'),
            (AraGlyph.certificate, 'Keep the receipt and where you bought it.'),
            (AraGlyph.chat, 'Message the concierge. If it is not ours, we will help you report it.'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AraIcon(g, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(t, style: AraType.sans(14, height: 1.5))),
              ]),
            ),
        ],
      );
}

// ─────────────────────────────── 17 · Verify by code ───────────────────────────────

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _check() {
    final result = AppScope.read(context).verifySerial(_code.text);
    Nav.replace<void>(context, CertificateScreen(result: result), name: '/certificate');
  }

  @override
  Widget build(BuildContext context) {
    final clean = AppState.normaliseSerial(_code.text);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: 24 + homeInset(context)),
          children: [
            const AraTopBar(title: 'Verify by code'),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SerifTitle('Type the serial under the cap seal', size: 30),
                const SizedBox(height: 10),
                const BodyText("It's 8 characters, printed in two groups. Letters are not case-sensitive."),
                const SizedBox(height: 26),
                AraField(
                  label: 'Serial code',
                  hint: 'AR7K-Q2M9',
                  controller: _code,
                  autofocus: true,
                  maxLength: 9,
                  textCapitalization: TextCapitalization.characters,
                  style: AraType.mono(22, color: AraColors.ink, letterSpacing: 3),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 6),
                Text('Demo codes: AR7K-Q2M9 (genuine) · AR3P-X8L1 (seen elsewhere)', style: AraType.sans(12, color: AraColors.stone)),
                const SizedBox(height: 20),
                AraButton('Check code', onPressed: clean.length == 8 ? _check : null),
                const SizedBox(height: 34),
                const _IfItFails(),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
