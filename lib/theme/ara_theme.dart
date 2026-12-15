import 'dart:ui' show FontVariation;

import 'package:flutter/material.dart';

/// ÀRÀ palette: after-dark Lagos. Values match the design canvas brand board.
abstract final class AraColors {
  static const ink = Color(0xFF141B30); // Adire indigo
  static const ink2 = Color(0xFF1E2742);
  static const ivory = Color(0xFFF4EEE4); // Shea ivory
  static const paper = Color(0xFFFBF8F2);
  static const line = Color(0xFFE2D8C8);
  static const brass = Color(0xFFB8914F);
  static const brassText = Color(0xFF7A5A26); // brass that passes 4.5:1 on ivory
  static const brassLight = Color(0xFFD4B47A); // brass for text on indigo
  static const brassDeep = Color(0xFF8C6B33);
  static const laterite = Color(0xFFA4482B);
  static const hibiscus = Color(0xFF7A1E3A);
  static const lagoon = Color(0xFF2E6B5E);
  static const stone = Color(0xFF6E665D);
  static const mist = Color(0xFFB9B2A6);
  static const sand = Color(0xFFEADCC8);
  static const lagoonTint = Color(0xFFE6EFEA);
  static const lagoonDeep = Color(0xFF1F4A41);
  static const heatTint = Color(0xFFF6E7D3);
  static const heatDeep = Color(0xFF4D3A22);
  static const lateriteTint = Color(0xFFF6E1DA);
  static const body = Color(0xFF2E3448);
  static const warm = Color(0xFF4D463E);
  static const ivorySoft = Color(0xFFCFC7B8);
  static const scanBlack = Color(0xFF0B1020);
  static const notesTop = Color(0xFFF3E3CF);
  static const notesHeart = Color(0xFFD9B98E);
}

/// Type: Bodoni Moda for display, Manrope for the interface. Both are variable fonts,
/// so weight is also set through the `wght` axis.
abstract final class AraType {
  static const display = 'BodoniModa';
  static const ui = 'Manrope';

  static TextStyle serif(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    bool italic = false,
    double? height,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: display,
        fontSize: size,
        fontWeight: weight,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        fontVariations: [
          FontVariation('wght', weight.value.toDouble()),
          FontVariation('opsz', size.clamp(6, 96).toDouble()),
        ],
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) =>
      TextStyle(
        fontFamily: ui,
        fontSize: size,
        fontWeight: weight,
        fontVariations: [FontVariation('wght', weight.value.toDouble())],
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        decoration: decoration,
        decorationColor: color,
      );

  /// 11 px uppercase label with wide tracking. Pass text already upper-cased.
  static TextStyle eyebrow({Color color = AraColors.stone}) =>
      sans(11, weight: FontWeight.w700, letterSpacing: 1.76, color: color);

  static TextStyle button({Color? color}) =>
      sans(14, weight: FontWeight.w600, letterSpacing: 1.1, color: color);

  static TextStyle mono(double size, {Color? color, double letterSpacing = 1.2}) => TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['Menlo', 'Consolas', 'Roboto Mono'],
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: letterSpacing,
        color: color,
      );
}

abstract final class AraRadii {
  static const card = BorderRadius.all(Radius.circular(22));
  static const tile = BorderRadius.all(Radius.circular(18));
  static const small = BorderRadius.all(Radius.circular(14));
  static const sheet = BorderRadius.vertical(top: Radius.circular(28));
}

ThemeData araTheme() {
  const scheme = ColorScheme.light(
    primary: AraColors.ink,
    onPrimary: AraColors.ivory,
    secondary: AraColors.laterite,
    onSecondary: Colors.white,
    tertiary: AraColors.brass,
    surface: AraColors.ivory,
    onSurface: AraColors.ink,
    surfaceContainerHighest: AraColors.paper,
    outline: AraColors.line,
    error: AraColors.laterite,
    onError: Colors.white,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AraColors.ivory,
    fontFamily: AraType.ui,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AraColors.ink, displayColor: AraColors.ink),
    iconTheme: const IconThemeData(color: AraColors.ink, size: 24),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AraColors.ink,
      selectionColor: AraColors.brassLight.withValues(alpha: 0.45),
      selectionHandleColor: AraColors.ink,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AraColors.laterite,
      inactiveTrackColor: AraColors.line,
      thumbColor: AraColors.laterite,
      overlayColor: Color(0x22A4482B),
      trackHeight: 3,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AraColors.ink,
      contentTextStyle: AraType.sans(14, color: AraColors.ivory),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: AraRadii.small),
    ),
  );
}
