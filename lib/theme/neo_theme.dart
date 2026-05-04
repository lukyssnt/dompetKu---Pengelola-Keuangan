import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ══════════════════════════════════════════════════════════════════
/// NEO-BRUTALISM DESIGN SYSTEM
/// ══════════════════════════════════════════════════════════════════
/// High contrast, thick borders, hard drop shadows, sharp corners,
/// bold typography, and vibrant electric colors.
/// ══════════════════════════════════════════════════════════════════

class NeoColors {
  // Primary palette
  static const Color electricYellow = Color(0xFFFFF000);
  static const Color neonGreen = Color(0xFFADFF2F);
  static const Color skyBlue = Color(0xFF87CEEB);

  // Extended palette
  static const Color hotPink = Color(0xFFFF69B4);
  static const Color electricOrange = Color(0xFFFF6B35);
  static const Color lavender = Color(0xFFE6E6FA);
  static const Color mintCream = Color(0xFFF5FFFA);
  static const Color peach = Color(0xFFFFDAB9);
  static const Color coral = Color(0xFFFF7F7F);

  // Neutrals
  static const Color black = Color(0xFF1A1A1A);
  static const Color darkGray = Color(0xFF333333);
  static const Color mediumGray = Color(0xFF666666);
  static const Color lightGray = Color(0xFFE8E8E8);
  static const Color offWhite = Color(0xFFF5F5F5);
  static const Color white = Color(0xFFFFFFFF);

  // Semantic
  static const Color income = Color(0xFF00E676);
  static const Color expense = Color(0xFFFF5252);
  static const Color modal = Color(0xFFFFAB00);
  static const Color titipan = Color(0xFF7C4DFF);

  // Fund type card backgrounds
  static const Color physicalBg = skyBlue;
  static const Color modalBg = electricYellow;
  static const Color titipanBg = hotPink;
  static const Color netWorthBg = neonGreen;
}

class NeoBorder {
  static const double thin = 2.0;
  static const double medium = 3.0;
  static const double thick = 4.0;
  static const double extraThick = 5.0;

  static Border all({double width = medium, Color color = NeoColors.black}) {
    return Border.all(color: color, width: width);
  }
}

class NeoShadow {
  static const Offset small = Offset(3, 3);
  static const Offset medium = Offset(5, 5);
  static const Offset large = Offset(8, 8);

  static List<BoxShadow> drop({
    Offset offset = medium,
    Color color = NeoColors.black,
  }) {
    return [
      BoxShadow(
        color: color,
        offset: offset,
        blurRadius: 0, // Hard shadow - no blur!
        spreadRadius: 0,
      ),
    ];
  }
}

class NeoRadius {
  static const double none = 0;
  static const double tiny = 2;

  static BorderRadius get zero => BorderRadius.circular(none);
}

class NeoTheme {
  /// Full Neo-Brutalism ThemeData
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: NeoColors.offWhite,
      colorScheme: const ColorScheme.light(
        primary: NeoColors.black,
        secondary: NeoColors.electricYellow,
        surface: NeoColors.white,
        error: NeoColors.coral,
        onPrimary: NeoColors.white,
        onSecondary: NeoColors.black,
        onSurface: NeoColors.black,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: NeoColors.electricYellow,
        foregroundColor: NeoColors.black,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: NeoColors.black,
        ),
        shape: const Border(
          bottom: BorderSide(color: NeoColors.black, width: 3),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: NeoColors.white,
        selectedItemColor: NeoColors.black,
        unselectedItemColor: NeoColors.mediumGray,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: NeoColors.electricYellow,
        foregroundColor: NeoColors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: NeoColors.black, width: 3),
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: NeoColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: NeoColors.black, width: 3),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NeoColors.white,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: NeoColors.black, width: 3),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: NeoColors.black, width: 3),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: NeoColors.black, width: 4),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: NeoColors.coral, width: 3),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: NeoColors.darkGray,
        ),
        hintStyle: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          color: NeoColors.mediumGray,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NeoColors.electricYellow,
          foregroundColor: NeoColors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(color: NeoColors.black, width: 3),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: NeoColors.black,
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: NeoColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: NeoColors.black, width: 3),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: NeoColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: NeoColors.black, width: 3),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: NeoColors.black,
        thickness: 2,
      ),
    );
  }
}

// ─── TEXT STYLES ──────────────────────────────────────────────────

class NeoText {
  /// Extra bold sans-serif for headings
  static TextStyle heading1 = GoogleFonts.spaceGrotesk(
    fontSize: 36,
    fontWeight: FontWeight.w800,
    color: NeoColors.black,
    height: 1.1,
  );

  static TextStyle heading2 = GoogleFonts.spaceGrotesk(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: NeoColors.black,
  );

  static TextStyle heading3 = GoogleFonts.spaceGrotesk(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: NeoColors.black,
  );

  static TextStyle body = GoogleFonts.spaceGrotesk(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: NeoColors.black,
  );

  static TextStyle bodyBold = GoogleFonts.spaceGrotesk(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: NeoColors.black,
  );

  static TextStyle label = GoogleFonts.spaceGrotesk(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: NeoColors.mediumGray,
    letterSpacing: 1.2,
  );

  /// Monospace for financial numbers
  static TextStyle moneyLarge = GoogleFonts.jetBrainsMono(
    fontSize: 42,
    fontWeight: FontWeight.w800,
    color: NeoColors.black,
    height: 1.0,
  );

  static TextStyle moneyMedium = GoogleFonts.jetBrainsMono(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: NeoColors.black,
  );

  static TextStyle moneySmall = GoogleFonts.jetBrainsMono(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: NeoColors.black,
  );

  static TextStyle moneyTiny = GoogleFonts.jetBrainsMono(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: NeoColors.black,
  );
}
