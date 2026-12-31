import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/city.dart';
import '../motion/routes.dart';
import '../motion/signature.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';

// ─────────────────────────────── 1 · Splash ───────────────────────────────

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AraColors.ink,
        body: Stack(
          children: [
            const Positioned.fill(child: AdirePattern(opacity: 0.09)),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SealReveal(size: 168),
                            const SizedBox(height: 36),
                            RiseIn(
                              index: 8,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 16.6),
                                child: Text('ÀRÀ', style: AraType.serif(52, color: AraColors.ivory, letterSpacing: 16.6)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            RiseIn(
                              index: 9,
                              child: Text('MAISON DE PARFUM · LAGOS', style: AraType.eyebrow(color: AraColors.brassLight).copyWith(letterSpacing: 3.3)),
                            ),
                            const SizedBox(height: 44),
                            RiseIn(
                              index: 12,
                              child: Text(
                                'Made for the heat.\nWorn as a wonder.',
                                textAlign: TextAlign.center,
                                style: AraType.serif(19, italic: true, color: const Color(0xFFE9E1D2), height: 1.45),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  RiseIn(
                    index: 13,
                    child: BottomActions(children: [
                      AraButton('Enter the maison', kind: AraButtonKind.onDark, onPressed: () => Nav.replace<void>(context, const WelcomeScreen(), name: '/welcome')),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────── 2 · Welcome & city ───────────────────────────────

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          children: [
            Row(children: [
              const SealMark(size: 34, semanticLabel: null),
              const SizedBox(width: 10),
              Text('ÀRÀ', style: AraType.serif(18, letterSpacing: 5)),
            ]),
            const SizedBox(height: 40),
            const SerifTitle('Where should we\ndeliver your scent?', size: 36, height: 1.12),
            const SizedBox(height: 12),
            const BodyText('Your city sets prices, payment options and the delivery promise. You can change it any time in Settings.', size: 15),
            const SizedBox(height: 28),
            for (final c in City.values) ...[
              PaperCard(
                selected: state.city == c,
                onTap: () => state.setCity(c),
                semanticLabel: '${c.label}. ${c.currencyLine}. ${c.deliveryPromise}',
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                radius: AraRadii.tile,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.label, style: AraType.serif(24)),
                          const SizedBox(height: 2),
                          Text(c.currencyLine, style: AraType.sans(13, color: AraColors.stone)),
                          const SizedBox(height: 8),
                          Row(children: [
                            const AraIcon(AraGlyph.rider, size: 16, color: AraColors.lagoon),
                            const SizedBox(width: 6),
                            Flexible(child: Text(c.deliveryPromise, style: AraType.sans(12.5, weight: FontWeight.w600, color: AraColors.lagoon))),
                          ]),
                        ],
                      ),
                    ),
                    TickDot(on: state.city == c, size: 24),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            Row(children: [
              const AraIcon(AraGlyph.seal, size: 18, color: AraColors.stone),
              const SizedBox(width: 8),
              Expanded(child: Text('Every bottle ships sealed with a serial you can verify.', style: AraType.sans(12.5, color: AraColors.stone))),
            ]),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(children: [
        AraButton('Continue in ${state.city.label}', onPressed: () => Nav.push<void>(context, const SignInScreen(), name: '/sign-in')),
      ]),
    );
  }
}

// ─────────────────────────────── 3 · Sign in ───────────────────────────────

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _done({bool guest = false}) {
    final state = AppScope.read(context);
    if (guest) {
      state.continueAsGuest();
    } else {
      state.signIn();
    }
    Nav.toShell(context);
  }

  Future<void> _sendCode() async {
    final ok = await showAraSheet<bool>(context, (_) => const _CodeSheet(), heightFactor: 0.62);
    if (ok == true && mounted) _done();
  }

  @override
  Widget build(BuildContext context) {
    final city = AppScope.of(context).city;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: homeInset(context)),
          children: [
            const AraTopBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SerifTitle('Sign in to the maison', size: 34),
                  const SizedBox(height: 10),
                  const BodyText('Track orders, keep your certificates and use your sample credit on any device.', size: 15),
                  const SizedBox(height: 28),
                  AraField(
                    label: 'Phone number',
                    hint: city.phoneHint,
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    prefix: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      child: Align(widthFactor: 1, child: Text(city.dialCode, style: AraType.sans(15, weight: FontWeight.w600))),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text("We'll text a 6-digit code. Standard SMS rates may apply.", style: AraType.sans(12.5, color: AraColors.stone)),
                  const SizedBox(height: 20),
                  AraButton('Send code', kind: AraButtonKind.primary, onPressed: _sendCode),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Row(children: [
                      const Expanded(child: Divider(color: AraColors.line)),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: AraType.sans(12.5, color: AraColors.stone))),
                      const Expanded(child: Divider(color: AraColors.line)),
                    ]),
                  ),
                  AraButton('Continue with Apple', kind: AraButtonKind.subtle, upper: false, onPressed: _done),
                  const SizedBox(height: 10),
                  AraButton('Continue with Google', kind: AraButtonKind.subtle, upper: false, onPressed: _done),
                  const SizedBox(height: 10),
                  AraButton('Browse as a guest', kind: AraButtonKind.quiet, upper: false, onPressed: () => _done(guest: true)),
                  const SizedBox(height: 20),
                  Text('By continuing you agree to the Terms and Privacy Policy.', textAlign: TextAlign.center, style: AraType.sans(11.5, color: AraColors.stone, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeSheet extends StatefulWidget {
  const _CodeSheet();

  @override
  State<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<_CodeSheet> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        children: [
          const SerifTitle('Enter your code', size: 28),
          const SizedBox(height: 8),
          const BodyText('Demo build: any 6 digits work.'),
          const SizedBox(height: 20),
          AraField(
            label: 'Six-digit code',
            hint: '000000',
            keyboardType: TextInputType.number,
            maxLength: 6,
            autofocus: true,
            style: AraType.mono(24, color: AraColors.ink, letterSpacing: 8),
            onChanged: (v) => setState(() => _code = v.replaceAll(RegExp(r'\D'), '')),
          ),
          const SizedBox(height: 24),
          AraButton('Verify and continue', onPressed: _code.length == 6 ? () => Navigator.of(context).pop(true) : null),
        ],
      ),
    );
  }
}
