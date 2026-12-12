import 'package:material_ui/material_ui.dart';

/// Deep blue and gold brand palette.
class Brand {
  static const navy = Color(0xFF0A1F44); // deepest blue, headers
  static const blue = Color(0xFF0D3B8C); // primary deep blue
  static const royal = Color(0xFF1A56C4); // lighter accent blue
  static const gold = Color(0xFFE8B04A); // highlight
  static const paper = Color(0xFFF3F6FB); // page background
  static const ink = Color(0xFF0E1A2F);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, blue, royal],
  );

  /// One tint per section, used for icon chips.
  static const sectionColors = <Color>[
    Color(0xFF1A56C4), Color(0xFF7A4FD6), Color(0xFF0E8C7E), Color(0xFFD9534F),
    Color(0xFFC98A12), Color(0xFF2F7D32), Color(0xFF3A5BA0), Color(0xFFC2185B),
  ];
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.blue,
    brightness: brightness,
    primary: dark ? const Color(0xFF9DB9FF) : Brand.blue,
    secondary: Brand.gold,
    surface: dark ? const Color(0xFF0B1424) : Colors.white,
  );
  final radius = BorderRadius.circular(18);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: dark ? const Color(0xFF060D19) : Brand.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: Brand.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontFamily: 'Roboto', fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Color(0xB3FFFFFF),
      indicatorColor: Brand.gold,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.label,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: dark ? const Color(0xFF1C2A44) : const Color(0xFFE3E9F3)),
      ),
    ),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: dark ? scheme.primary : Brand.blue,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF111D33) : Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: dark ? const Color(0xFF1C2A44) : const Color(0xFFD5DDEA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF0B1424) : Colors.white,
      indicatorColor: dark ? const Color(0xFF1C2A44) : const Color(0xFFDCE6FA),
      elevation: 3,
      labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontFamily: 'Roboto', fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onSurface)),
    ),
    chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
  );
}
