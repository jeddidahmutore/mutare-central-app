import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// The whole app uses three colours: deep blue, gold and white.
/// Softer shades are the same deep blue at lower opacity.
class Brand {
  static const blue = Color(0xFF0B3A30); // deep cool green (name kept for history)
  static const gold = Color(0xFFE8B04A); // gold
  static const white = Color(0xFFFFFFFF);

  static Color blueA(double opacity) => blue.withValues(alpha: opacity);
  static Color whiteA(double opacity) => white.withValues(alpha: opacity);

  static const page = Color(0xFFF6F8F6); // white with a hint of green
  static const lineFont = 'Lora'; // serif for hymns and scripture
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final fg = dark ? Brand.white : Brand.blue;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? Brand.gold : Brand.blue,
    onPrimary: dark ? Brand.blue : Brand.white,
    secondary: Brand.gold,
    onSecondary: Brand.blue,
    error: Brand.gold,
    onError: Brand.blue,
    surface: dark ? const Color(0xFF0F3A31) : Brand.white,
    onSurface: fg,
    onSurfaceVariant: fg.withValues(alpha: 0.65),
    outline: fg.withValues(alpha: 0.18),
    outlineVariant: fg.withValues(alpha: 0.10),
    surfaceContainerHighest: fg.withValues(alpha: 0.06),
  );
  const font = 'Jakarta';
  final base = ThemeData(brightness: brightness, fontFamily: font).textTheme;
  final text = base
      .copyWith(
        headlineSmall: base.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleLarge: base.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        bodyMedium: base.bodyMedium?.copyWith(height: 1.5),
      )
      .apply(bodyColor: fg, displayColor: fg);
  final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: font,
    textTheme: text,
    scaffoldBackgroundColor: dark ? const Color(0xFF071A44) : Brand.page,
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        // iOS-style slide with swipe-back from the screen edge, on every platform.
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Brand.blue,
      foregroundColor: Brand.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: font,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Brand.white,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: Brand.blue,
      unselectedLabelColor: Brand.whiteA(0.8),
      labelStyle: const TextStyle(
        fontFamily: font,
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: font,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      indicator: BoxDecoration(
        color: Brand.gold,
        borderRadius: BorderRadius.circular(20),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      overlayColor: WidgetStatePropertyAll(Brand.whiteA(0.08)),
      labelPadding: const EdgeInsets.symmetric(horizontal: 18),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shadowColor: Brand.blueA(0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: fg.withValues(alpha: 0.07)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Brand.gold,
        foregroundColor: Brand.blue,
        minimumSize: const Size(64, 54),
        shape: pill,
        elevation: 0,
        textStyle: const TextStyle(
          fontFamily: font,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size(64, 50),
        side: BorderSide(
          color: scheme.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
        shape: pill,
        textStyle: const TextStyle(
          fontFamily: font,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        textStyle: const TextStyle(
          fontFamily: font,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Brand.gold,
      foregroundColor: Brand.blue,
      elevation: 2,
      extendedTextStyle: const TextStyle(
        fontFamily: font,
        fontWeight: FontWeight.w800,
        fontSize: 15,
      ),
      shape: pill,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: TextStyle(
        color: fg.withValues(alpha: 0.65),
        fontWeight: FontWeight.w600,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: fg.withValues(alpha: 0.12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: Brand.gold,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? Brand.blue
              : fg.withValues(alpha: 0.55),
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: font,
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: s.contains(WidgetState.selected)
              ? fg
              : fg.withValues(alpha: 0.55),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surface,
      selectedColor: Brand.blue,
      labelStyle: TextStyle(
        fontFamily: font,
        fontWeight: FontWeight.w700,
        color: fg,
      ),
      secondaryLabelStyle: const TextStyle(
        fontFamily: font,
        fontWeight: FontWeight.w700,
        color: Brand.white,
      ),
      checkmarkColor: Brand.gold,
      side: BorderSide(color: fg.withValues(alpha: 0.12)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Brand.blue,
      contentTextStyle: TextStyle(
        fontFamily: font,
        color: Brand.white,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: Brand.gold,
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: Brand.gold,
      linearTrackColor: fg.withValues(alpha: 0.08),
    ),
    dividerTheme: DividerThemeData(color: fg.withValues(alpha: 0.08)),
  );
}
