import 'package:flutter/material.dart';

/// Unified Margly Brand Color Tokens (Google Material 3 compatible)
/// Derived from Logo.png (#0D2864 Navy, #FF6000 Orange) & Tech Stack / Admin Blueprints.
abstract final class MarglyColors {
  static const Color royalBlue = Color(0xFF0A2463);
  static const Color logoNavy = Color(0xFF0D2864);
  static const Color midnightSlate = Color(0xFF0F172A);
  static const Color slateSurface = Color(0xFF1E293B);
  static const Color slateBorder = Color(0xFF334155);

  static const Color highwayOrange = Color(0xFFFF5722);
  static const Color flameOrange = Color(0xFFFF6000);
  static const Color orangeTint = Color(0xFFFFF1EC);

  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF059669);
  static const Color emeraldTint = Color(0xFFECFDF5);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerTint = Color(0xFFFEF2F2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningTint = Color(0xFFFFFBEB);

  static const Color pearlCanvas = Color(0xFFF4F6F9);
  static const Color cleanWhite = Color(0xFFF8FAFC);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
}

abstract final class MarglyTheme {
  static const String _fontFallback = 'Noto Sans Devanagari';

  /// Expressive Google Material 3 Light Theme optimized for highway sunlight.
  static ThemeData light({bool isPartner = false}) {
    final primaryAccent = isPartner ? MarglyColors.emeraldDark : MarglyColors.royalBlue;
    final indicatorTint = isPartner ? MarglyColors.emeraldTint : MarglyColors.orangeTint;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryAccent,
      primary: primaryAccent,
      secondary: MarglyColors.highwayOrange,
      tertiary: MarglyColors.emerald,
      surface: MarglyColors.pearlCanvas,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: MarglyColors.cleanWhite,
      surfaceContainer: const Color(0xFFEEF2F6),
      surfaceContainerHigh: const Color(0xFFE6ECF2),
      error: MarglyColors.danger,
      brightness: Brightness.light,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);

    return base.copyWith(
      scaffoldBackgroundColor: MarglyColors.pearlCanvas,
      splashFactory: InkSparkle.splashFactory,
      textTheme: base.textTheme.apply(
        bodyColor: MarglyColors.textPrimary,
        displayColor: MarglyColors.textPrimary,
        fontFamilyFallback: const [_fontFallback, 'Inter', 'Roboto'],
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        height: 70,
        indicatorColor: indicatorTint,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? MarglyColors.textPrimary : MarglyColors.textMuted,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: MarglyColors.cardWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: MarglyColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MarglyColors.cleanWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MarglyColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MarglyColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primaryAccent, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          elevation: 0,
          animationDuration: const Duration(milliseconds: 140),
          splashFactory: InkSparkle.splashFactory,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return Colors.white.withValues(alpha: 0.22);
            }
            return null;
          }),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          animationDuration: const Duration(milliseconds: 140),
          splashFactory: InkSparkle.splashFactory,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return Colors.white.withValues(alpha: 0.20);
            }
            return null;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          side: const BorderSide(color: MarglyColors.border),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          animationDuration: const Duration(milliseconds: 140),
          splashFactory: InkSparkle.splashFactory,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return primaryAccent.withValues(alpha: 0.12);
            }
            return null;
          }),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          animationDuration: const Duration(milliseconds: 120),
          splashFactory: InkSparkle.splashFactory,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return primaryAccent.withValues(alpha: 0.12);
            }
            return null;
          }),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          splashFactory: InkSparkle.splashFactory,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: MarglyColors.border),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  /// Dark high-urgency M3 theme for Mechanic Incoming SOS Alert modal.
  static ThemeData darkUrgent() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: MarglyColors.highwayOrange,
      primary: MarglyColors.highwayOrange,
      secondary: MarglyColors.emerald,
      surface: MarglyColors.slateSurface,
      brightness: Brightness.dark,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    return base.copyWith(
      scaffoldBackgroundColor: MarglyColors.midnightSlate,
      textTheme: base.textTheme.apply(
        bodyColor: MarglyColors.cleanWhite,
        displayColor: Colors.white,
        fontFamilyFallback: const [_fontFallback, 'Inter', 'Roboto'],
      ),
    );
  }
}
