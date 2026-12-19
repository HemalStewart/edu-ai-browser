import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Monochrome theme palette aligned with Quantum Universe's
/// OLED Dark (#000000 / #FFFFFF) & Plain-White Light (#FFFFFF / #000000) UI.
@immutable
class BrowserPalette extends ThemeExtension<BrowserPalette> {
  const BrowserPalette({
    required this.canvas,
    required this.pane,
    required this.card,
    required this.raised,
    required this.line,
    required this.lineStrong,
    required this.fg,
    required this.fg2,
    required this.fg3,
    required this.accent,
    required this.accentFg,
    required this.ok,
    required this.warn,
    required this.danger,
    required this.isDark,
  });

  final Color canvas;
  final Color pane;
  final Color card;
  final Color raised;
  final Color line;
  final Color lineStrong;
  final Color fg;
  final Color fg2;
  final Color fg3;
  final Color accent;
  final Color accentFg;
  final Color ok;
  final Color warn;
  final Color danger;
  final bool isDark;

  static const BrowserPalette dark = BrowserPalette(
    canvas: Color(0xFF000000),
    pane: Color(0xFF09090B),
    card: Color(0xFF111114),
    raised: Color(0xFF17171B),
    line: Color(0xFF26262A),
    lineStrong: Color(0xFF52525B),
    fg: Color(0xFFFFFFFF),
    fg2: Color(0xFFD4D4D8),
    fg3: Color(0xFF8E8E93),
    accent: Color(0xFFFFFFFF),
    accentFg: Color(0xFF000000),
    ok: Color(0xFF4ADE80),
    warn: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    isDark: true,
  );

  static const BrowserPalette light = BrowserPalette(
    canvas: Color(0xFFFFFFFF),
    pane: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    raised: Color(0xFFFAFAFA),
    line: Color(0xFFE4E4E7),
    lineStrong: Color(0xFF000000),
    fg: Color(0xFF000000),
    fg2: Color(0xFF000000),
    fg3: Color(0xFF3F3F46),
    accent: Color(0xFF000000),
    accentFg: Color(0xFFFFFFFF),
    ok: Color(0xFF15803D),
    warn: Color(0xFFB45309),
    danger: Color(0xFFDC2626),
    isDark: false,
  );

  @override
  BrowserPalette copyWith({
    Color? canvas,
    Color? pane,
    Color? card,
    Color? raised,
    Color? line,
    Color? lineStrong,
    Color? fg,
    Color? fg2,
    Color? fg3,
    Color? accent,
    Color? accentFg,
    Color? ok,
    Color? warn,
    Color? danger,
    bool? isDark,
  }) {
    return BrowserPalette(
      canvas: canvas ?? this.canvas,
      pane: pane ?? this.pane,
      card: card ?? this.card,
      raised: raised ?? this.raised,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      fg: fg ?? this.fg,
      fg2: fg2 ?? this.fg2,
      fg3: fg3 ?? this.fg3,
      accent: accent ?? this.accent,
      accentFg: accentFg ?? this.accentFg,
      ok: ok ?? this.ok,
      warn: warn ?? this.warn,
      danger: danger ?? this.danger,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  BrowserPalette lerp(ThemeExtension<BrowserPalette>? other, double t) {
    if (other is! BrowserPalette) return this;
    return BrowserPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      pane: Color.lerp(pane, other.pane, t)!,
      card: Color.lerp(card, other.card, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      fg: Color.lerp(fg, other.fg, t)!,
      fg2: Color.lerp(fg2, other.fg2, t)!,
      fg3: Color.lerp(fg3, other.fg3, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentFg: Color.lerp(accentFg, other.accentFg, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

class AppTheme {
  static const String fontFamily = 'Swiss721';
  static const String condensedFontFamily = 'Swiss721Condensed';

  static BrowserPalette of(BuildContext context) {
    return Theme.of(context).extension<BrowserPalette>() ?? BrowserPalette.dark;
  }

  static const Color primaryBlue = Color(0xFFFFFFFF);
  static const Color accentIndigo = Color(0xFFD4D4D8);
  static const Color accentPurple = Color(0xFF8E8E93);
  static const Color accentGreen = Color(0xFF4ADE80);
  static const Color accentAmber = Color(0xFFFBBF24);
  static const Color accentRose = Color(0xFFF87171);

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF09090B);
  static const Color darkCard = Color(0xFF111114);
  static const Color darkBorder = Color(0xFF26262A);

  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE4E4E7);

  static ThemeData build(Brightness brightness) {
    final p = brightness == Brightness.dark ? BrowserPalette.dark : BrowserPalette.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.accentFg,
      secondary: p.fg2,
      onSecondary: p.canvas,
      error: p.danger,
      onError: p.accentFg,
      surface: p.card,
      onSurface: p.fg,
      outline: p.line,
      outlineVariant: p.lineStrong,
      surfaceContainerHighest: p.raised,
    );

    final baseTextTheme = TextTheme(
      displayLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w300, color: p.fg, letterSpacing: -0.9),
      displayMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w300, color: p.fg, letterSpacing: -0.7),
      headlineLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 28, color: p.fg, letterSpacing: -0.5),
      headlineMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 21, color: p.fg, letterSpacing: -0.3),
      headlineSmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 17, color: p.fg, letterSpacing: -0.2),
      titleLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 16, color: p.fg),
      titleMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 14, color: p.fg),
      titleSmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500, fontSize: 13, color: p.fg),
      bodyLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w400, fontSize: 14, color: p.fg, height: 1.45),
      bodyMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w400, fontSize: 13, color: p.fg2, height: 1.4),
      bodySmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w400, fontSize: 11.5, color: p.fg3),
      labelLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 12.5, color: p.fg),
      labelMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500, fontSize: 11.5, color: p.fg2),
      labelSmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 10, color: p.fg3, letterSpacing: 0.7),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.canvas,
      canvasColor: p.canvas,
      cardColor: p.card,
      dividerColor: p.line,
      textTheme: baseTextTheme,
      primaryTextTheme: baseTextTheme,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.fg,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: brightness,
          statusBarIconBrightness: p.isDark ? Brightness.light : Brightness.dark,
        ),
        iconTheme: IconThemeData(color: p.fg),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: p.fg,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.line, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.isDark ? p.pane : p.canvas,
        hintStyle: TextStyle(fontFamily: fontFamily, fontSize: 13, color: p.fg3),
        labelStyle: TextStyle(fontFamily: fontFamily, fontSize: 12, color: p.fg3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.lineStrong, width: 1.4),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.pane,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: p.line),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.accentFg;
          return p.fg3;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.accent;
          return p.raised;
        }),
        trackOutlineColor: WidgetStateProperty.all(p.line),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.raised,
        contentTextStyle: TextStyle(fontFamily: fontFamily, color: p.fg, fontSize: 12.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: p.line),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData get darkTheme => build(Brightness.dark);

  static ThemeData get lightTheme => build(Brightness.light);
}
