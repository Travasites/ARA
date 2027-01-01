import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/nav.dart';
import '../data/city.dart';
import '../motion/routes.dart';
import '../motion/signature.dart';
import '../services/services.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';
import '../ui/widgets/kit.dart';
import 'business/business_screen.dart';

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
                      AraButton('Enter the maison', kind: AraButtonKind.onDark, onPressed: () {
                        // Coming back: go straight in.
                        final state = AppScope.read(context);
                        if (state.live && state.welcomed) {
                          Nav.toShell(context);
                        } else {
                          Nav.replace<void>(context, const WelcomeScreen(), name: '/welcome');
                        }
                      }),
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
                    ClipRRect(borderRadius: AraRadii.small, child: AraPhoto(c.name, width: 72, height: 84)),
                    const SizedBox(width: 14),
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
  const SignInScreen({super.key, this.returnAfter = false});

  /// True when opened part-way through something, such as checkout: closes with
  /// `true` after signing in, instead of opening the app's first tab.
  final bool returnAfter;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

enum _Busy { none, form, demo, business }

class _SignInScreenState extends State<SignInScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;
  bool _showPassword = false;
  _Busy _busy = _Busy.none;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(_Busy which, Future<bool> Function(AppState) action, {bool business = false}) async {
    if (_busy != _Busy.none) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = which;
      _error = _notice = null;
    });
    final state = AppScope.read(context);
    try {
      final done = await action(state);
      if (!mounted) return;
      if (!done) {
        setState(() {
          _creating = false;
          _password.clear();
          _notice = 'Almost there. Open the link we sent to ${_email.text.trim()}, then sign in here.';
        });
      } else if (widget.returnAfter && !business) {
        Navigator.of(context).pop(true);
      } else {
        final nav = Navigator.of(context);
        Nav.toShell(context, tab: business ? Tabs.me : Tabs.maison);
        if (business) nav.push(AraRoute<void>(builder: (_) => const BusinessScreen(), settings: const RouteSettings(name: '/business'))).ignore();
      }
    } on AraFailure catch (f) {
      if (mounted) setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  void _submit() {
    final email = _email.text.trim();
    final password = _password.text;
    final problem = _creating && _name.text.trim().isEmpty
        ? 'Tell us your name, so the maison knows who the order is for.'
        : !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
            ? AraProblem.badEmail.message
            : password.isEmpty
                ? 'Enter your password.'
                : _creating && password.length < 8
                    ? AraProblem.weakPassword.message
                    : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    _run(_Busy.form, (s) async {
      if (_creating) return s.signUp(name: _name.text.trim(), email: email, password: password);
      await s.signIn(email, password);
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final demo = state.services?.demo;
    final idle = _busy == _Busy.none;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: homeInset(context)),
          children: [
            const AraTopBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SerifTitle(_creating ? 'Create your account' : 'Sign in to the maison', size: 34),
                    const SizedBox(height: 10),
                    BodyText(widget.returnAfter ? 'Your bag is saved. Sign in to place your order and follow it to your door.' : 'Place orders, follow them to your door and use your sample credit on any device.', size: 15),
                    const SizedBox(height: 28),
                    if (_creating) ...[
                      AraField(label: 'Name', hint: 'Tolu Adeyemi', controller: _name, maxLength: 80, textCapitalization: TextCapitalization.words, autofill: const [AutofillHints.name]),
                      const SizedBox(height: 16),
                    ],
                    AraField(label: 'Email', hint: 'you@example.com', controller: _email, keyboardType: TextInputType.emailAddress, autofill: const [AutofillHints.email]),
                    const SizedBox(height: 16),
                    AraField(
                      label: 'Password',
                      hint: _creating ? 'At least 8 characters' : 'Your password',
                      controller: _password,
                      obscure: !_showPassword,
                      autofill: [_creating ? AutofillHints.newPassword : AutofillHints.password],
                      onSubmitted: (_) => _submit(),
                      suffix: AraButton(_showPassword ? 'Hide' : 'Show', kind: AraButtonKind.quiet, upper: false, expand: false, height: 36, fontSize: 13,
                          onPressed: () => setState(() => _showPassword = !_showPassword)),
                    ),
                    if (_error ?? _notice case final message?) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: InfoStrip(glyph: _error != null ? AraGlyph.info : AraGlyph.check, tone: _error != null ? StripTone.laterite : StripTone.lagoon, child: Text(message)),
                      ),
                    ],
                    const SizedBox(height: 20),
                    AraButton(_busy == _Busy.form ? 'One moment…' : (_creating ? 'Create account' : 'Sign in'), kind: AraButtonKind.primary, onPressed: idle ? _submit : null),
                    const SizedBox(height: 10),
                    AraButton(_creating ? 'I already have an account' : 'Create an account', kind: AraButtonKind.subtle, upper: false,
                        onPressed: idle
                            ? () => setState(() {
                                  _creating = !_creating;
                                  _error = _notice = null;
                                })
                            : null),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Row(children: [
                        const Expanded(child: Divider(color: AraColors.line)),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: AraType.sans(12.5, color: AraColors.stone))),
                        const Expanded(child: Divider(color: AraColors.line)),
                      ]),
                    ),
                    if (demo != null) ...[
                      AraButton(_busy == _Busy.demo ? 'Opening the demo…' : 'Try it with a demo account', upper: false,
                          onPressed: idle
                              ? () => _run(_Busy.demo, (s) async {
                                    await s.signIn(demo.customerEmail, demo.password);
                                    return true;
                                  })
                              : null),
                      const SizedBox(height: 10),
                      AraButton(_busy == _Busy.business ? 'Opening the business side…' : 'See the business side', kind: AraButtonKind.subtle, upper: false,
                          onPressed: idle
                              ? () => _run(_Busy.business, business: true, (s) async {
                                    await s.signIn(demo.ownerEmail, demo.password);
                                    return true;
                                  })
                              : null),
                      const SizedBox(height: 10),
                    ],
                    if (!widget.returnAfter)
                      AraButton('Browse as a guest', kind: AraButtonKind.quiet, upper: false,
                          onPressed: idle
                              ? () {
                                  state.continueAsGuest();
                                  Nav.toShell(context);
                                }
                              : null),
                    const SizedBox(height: 20),
                    Text('ÀRÀ is a concept brand. No real orders are sent and no money is taken.', textAlign: TextAlign.center, style: AraType.sans(11.5, color: AraColors.stone, height: 1.5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
