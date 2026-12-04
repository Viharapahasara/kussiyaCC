import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTextStyles {
  static final displayLg = GoogleFonts.alata(fontSize: 40, height: 48 / 40, fontWeight: FontWeight.w400, letterSpacing: -0.5);
  static final displayLgMobile = GoogleFonts.alata(fontSize: 30, height: 36 / 30, fontWeight: FontWeight.w400, letterSpacing: -0.25);
  static final headlineLg = GoogleFonts.alata(fontSize: 34, height: 40 / 34, fontWeight: FontWeight.w400, letterSpacing: -0.25);
  static final headlineLgMobile = GoogleFonts.alata(fontSize: 24, height: 30 / 24, fontWeight: FontWeight.w400, letterSpacing: 0);
  static final headlineMd = GoogleFonts.alata(fontSize: 20, height: 26 / 20, fontWeight: FontWeight.w400, letterSpacing: 0);

  static final titleLg = GoogleFonts.instrumentSans(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600, letterSpacing: 0);
  static final titleMd = GoogleFonts.instrumentSans(fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w600, letterSpacing: 0);
  static final bodyLg = GoogleFonts.instrumentSans(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400, letterSpacing: 0);
  static final bodyMd = GoogleFonts.instrumentSans(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w400, letterSpacing: 0);
  static final bodySm = GoogleFonts.instrumentSans(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w400, letterSpacing: 0.1);
  static final labelLg = GoogleFonts.instrumentSans(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600, letterSpacing: 0.1);
  static final labelMd = GoogleFonts.instrumentSans(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w600, letterSpacing: 0.2);
  static final labelSm = GoogleFonts.instrumentSans(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w600, letterSpacing: 0.25);

  static final monoSm = GoogleFonts.sourceCodePro(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLg,
    headlineLarge: headlineLg,
    headlineMedium: headlineMd,
    titleLarge: titleLg,
    titleMedium: titleMd,
    bodyLarge: bodyLg,
    bodyMedium: bodyMd,
    bodySmall: bodySm,
    labelLarge: labelLg,
    labelMedium: labelMd,
    labelSmall: labelSm,
  );

  static const customTitle = TextStyle(
  fontFamily: 'logo',
  fontSize: 46,
  height: 30 / 22,
  fontWeight: FontWeight.w500,
);

 static const customTitle2 = TextStyle(
  fontFamily: 'logo',
  fontSize: 36,
  height: 30 / 22,
  fontWeight: FontWeight.w500,
);
}