import 'package:material_ui/material_ui.dart';

/// Material 3 White & Blue design system for LICENSIA.
abstract final class LicensiaTheme {
  // Core White & Blue brand palette
  static const Color primaryBlue = Color(0xFF155EEF);
  static const Color deepBlue = Color(0xFF0B3B8C);
  static const Color skyBlue = Color(0xFF0EA5E9);
  static const Color iceSurface = Color(0xFFF4F8FF);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color borderBlue = Color(0xFFD8E4F8);
  static const Color slateText = Color(0xFF0F172A);
  static const Color mutedSlate = Color(0xFF475569);

  // Semantic status accents
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF155EEF);

  static const LinearGradient heroGradient = LinearGradient(
    colors: <Color>[deepBlue, primaryBlue, Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static TextTheme _buildTextTheme(TextTheme base, Color bodyColor, Color muted) {
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: bodyColor,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: bodyColor,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: bodyColor,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: bodyColor,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: bodyColor,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: bodyColor,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        height: 1.45,
        color: bodyColor,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        height: 1.45,
        color: muted,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }

  static ThemeData get light {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.light,
    );
    final scheme = baseScheme.copyWith(
      primary: primaryBlue,
      onPrimary: pureWhite,
      primaryContainer: const Color(0xFFE0ECFF),
      onPrimaryContainer: deepBlue,
      secondary: skyBlue,
      onSecondary: pureWhite,
      secondaryContainer: const Color(0xFFE0F2FE),
      onSecondaryContainer: const Color(0xFF0C4A6E),
      surface: pureWhite,
      onSurface: slateText,
      onSurfaceVariant: mutedSlate,
      outline: const Color(0xFFBBD0F5),
      outlineVariant: borderBlue,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: iceSurface,
      textTheme: _buildTextTheme(base.textTheme, slateText, mutedSlate),
      appBarTheme: AppBarTheme(
        backgroundColor: pureWhite,
        surfaceTintColor: Colors.transparent,
        foregroundColor: slateText,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: slateText,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: pureWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: borderBlue),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: borderBlue, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pureWhite,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFE0ECFF),
        elevation: 2,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primaryBlue);
          }
          return const IconThemeData(color: mutedSlate);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primaryBlue : mutedSlate,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: pureWhite,
        indicatorColor: const Color(0xFFE0ECFF),
        selectedIconTheme: const IconThemeData(color: primaryBlue),
        unselectedIconTheme: const IconThemeData(color: mutedSlate),
        selectedLabelTextStyle: const TextStyle(
          color: primaryBlue,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: mutedSlate,
          fontWeight: FontWeight.w500,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderBlue),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderBlue),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 1.6),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderBlue,
        thickness: 1,
      ),
    );
  }

  static ThemeData get dark {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.dark,
    );
    final scheme = baseScheme.copyWith(
      primary: const Color(0xFF60A5FA),
      onPrimary: const Color(0xFF062047),
      primaryContainer: const Color(0xFF173663),
      onPrimaryContainer: const Color(0xFFDBEAFE),
      secondary: const Color(0xFF38BDF8),
      surface: const Color(0xFF101B2E),
      onSurface: const Color(0xFFF1F5F9),
      onSurfaceVariant: const Color(0xFF94A3B8),
      outlineVariant: const Color(0xFF1E3252),
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFF0A1220),
      textTheme: _buildTextTheme(
        base.textTheme,
        const Color(0xFFF1F5F9),
        const Color(0xFF94A3B8),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF101B2E),
        surfaceTintColor: Colors.transparent,
        foregroundColor: const Color(0xFFF1F5F9),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF101B2E),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF1E3252)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF101B2E),
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF173663),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Color(0xFF101B2E),
        indicatorColor: Color(0xFF173663),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF101B2E),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E3252)),
        ),
      ),
    );
  }

  /// WCAG AAA High-Contrast Light theme (> 10:1 foreground/background ratio).
  static ThemeData get highContrastLight {
    const hcPrimary = Color(0xFF003399);
    const hcBlack = Color(0xFF000000);
    final base = light;
    final scheme = base.colorScheme.copyWith(
      primary: hcPrimary,
      onPrimary: pureWhite,
      primaryContainer: const Color(0xFFD6E4FF),
      onPrimaryContainer: hcBlack,
      secondary: const Color(0xFF004C7A),
      onSecondary: pureWhite,
      surface: pureWhite,
      onSurface: hcBlack,
      onSurfaceVariant: const Color(0xFF1E293B),
      outline: hcBlack,
      outlineVariant: const Color(0xFF334155),
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: pureWhite,
      textTheme: _buildTextTheme(base.textTheme, hcBlack, const Color(0xFF1E293B)),
      cardTheme: CardThemeData(
        elevation: 0,
        color: pureWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: hcBlack, width: 1.8),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: hcPrimary, width: 2.0),
          foregroundColor: hcPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  /// WCAG AAA High-Contrast Dark theme.
  static ThemeData get highContrastDark {
    const hcBlack = Color(0xFF000000);
    const hcPrimary = Color(0xFF93C5FD);
    final base = dark;
    final scheme = base.colorScheme.copyWith(
      primary: hcPrimary,
      onPrimary: hcBlack,
      primaryContainer: const Color(0xFF1E3A8A),
      onPrimaryContainer: pureWhite,
      surface: hcBlack,
      onSurface: pureWhite,
      onSurfaceVariant: const Color(0xFFE2E8F0),
      outline: pureWhite,
      outlineVariant: const Color(0xFF94A3B8),
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: hcBlack,
      textTheme: _buildTextTheme(base.textTheme, pureWhite, const Color(0xFFE2E8F0)),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF0A0F1A),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: pureWhite, width: 1.6),
        ),
      ),
    );
  }
}
