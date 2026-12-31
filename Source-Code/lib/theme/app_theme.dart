import 'package:material_ui/material_ui.dart';

/// Official KADHORA heritage palette tokens.
abstract final class KadhoraColors {
  static const Color ivoryCanvas = Color(0xFFFFF9ED); // #FFF9ED
  static const Color parchment = Color(0xFFF7EBD8); // #F7EBD8
  static const Color marigoldGold = Color(0xFFE8B437); // #E8B437
  static const Color templeCrimson = Color(0xFF8F3026); // #8F3026
  static const Color terracottaOchre = Color(0xFFB76B38); // #B76B38
  static const Color inkEspresso = Color(0xFF302820); // #302820
  static const Color mutedTaupe = Color(0xFF81766A); // #81766A
  static const Color cardWhite = Color(0xFFFFFFFF); // #FFFFFF
  static const Color borderParchment = Color(0xFFE9DFCF); // #E9DFCF

  // Harmonized dark-mode counterparts preserving the same heritage warmth
  static const Color darkCanvas = Color(0xFF1D1712);
  static const Color darkSurface = Color(0xFF28201A);
  static const Color darkCard = Color(0xFF2F261F);
  static const Color darkBorder = Color(0xFF42362C);
  static const Color darkText = Color(0xFFF7EBD8);
  static const Color darkMuted = Color(0xFFB6A89A);

  /// Subtle warm shadow derived from Deep Ink (#302820).
  static List<BoxShadow> get cardShadow => const [
        BoxShadow(
          color: Color(0x0F302820),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
        BoxShadow(
          color: Color(0x08302820),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get softShadow => const [
        BoxShadow(
          color: Color(0x0A302820),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ];
}

abstract final class AppTheme {
  static TextTheme _buildTextTheme(TextTheme base, Color ink, Color muted) {
    const serif = 'Georgia';
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontFamily: serif,
        color: ink,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.18,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontFamily: serif,
        color: ink,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.2,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontFamily: serif,
        color: ink,
        fontWeight: FontWeight.w700,
        height: 1.24,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontFamily: serif,
        color: ink,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontFamily: serif,
        color: ink,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleSmall: base.titleSmall?.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontFamily: serif,
        color: ink,
        fontSize: 16.5,
        height: 1.72,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: ink,
        height: 1.5,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: muted,
        height: 1.4,
      ),
      labelLarge: base.labelLarge?.copyWith(
        color: ink,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelMedium: base.labelMedium?.copyWith(
        color: muted,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: base.labelSmall?.copyWith(
        color: muted,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: KadhoraColors.templeCrimson,
      onPrimary: KadhoraColors.cardWhite,
      primaryContainer: KadhoraColors.parchment,
      onPrimaryContainer: KadhoraColors.templeCrimson,
      secondary: KadhoraColors.terracottaOchre,
      onSecondary: KadhoraColors.cardWhite,
      secondaryContainer: KadhoraColors.parchment,
      onSecondaryContainer: KadhoraColors.inkEspresso,
      tertiary: KadhoraColors.marigoldGold,
      onTertiary: KadhoraColors.inkEspresso,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: KadhoraColors.ivoryCanvas,
      onSurface: KadhoraColors.inkEspresso,
      surfaceContainerLowest: KadhoraColors.cardWhite,
      surfaceContainerLow: KadhoraColors.ivoryCanvas,
      surfaceContainer: KadhoraColors.parchment,
      surfaceContainerHigh: KadhoraColors.borderParchment,
      surfaceContainerHighest: KadhoraColors.borderParchment,
      onSurfaceVariant: KadhoraColors.mutedTaupe,
      outline: KadhoraColors.borderParchment,
      outlineVariant: KadhoraColors.borderParchment,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: KadhoraColors.ivoryCanvas,
      textTheme: _buildTextTheme(
        base.textTheme,
        KadhoraColors.inkEspresso,
        KadhoraColors.mutedTaupe,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: KadhoraColors.ivoryCanvas,
        foregroundColor: KadhoraColors.inkEspresso,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: KadhoraColors.borderParchment,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: KadhoraColors.cardWhite,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KadhoraColors.borderParchment, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: KadhoraColors.cardWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: KadhoraColors.parchment,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: KadhoraColors.borderParchment),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: KadhoraColors.templeCrimson, size: 22);
          }
          return const IconThemeData(color: KadhoraColors.mutedTaupe, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: KadhoraColors.templeCrimson,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            );
          }
          return const TextStyle(
            color: KadhoraColors.mutedTaupe,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          );
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: KadhoraColors.cardWhite,
        selectedColor: KadhoraColors.templeCrimson,
        secondarySelectedColor: KadhoraColors.templeCrimson,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: const BorderSide(color: KadhoraColors.borderParchment),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          color: KadhoraColors.inkEspresso,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: KadhoraColors.cardWhite,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: KadhoraColors.cardWhite,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: KadhoraColors.templeCrimson,
          foregroundColor: KadhoraColors.cardWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: KadhoraColors.templeCrimson,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: KadhoraColors.templeCrimson,
        unselectedLabelColor: KadhoraColors.mutedTaupe,
        indicatorColor: KadhoraColors.templeCrimson,
        dividerColor: KadhoraColors.borderParchment,
        labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KadhoraColors.cardWhite,
        hintStyle: const TextStyle(color: KadhoraColors.mutedTaupe, fontSize: 14),
        prefixIconColor: KadhoraColors.terracottaOchre,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KadhoraColors.borderParchment),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KadhoraColors.borderParchment),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KadhoraColors.templeCrimson, width: 1.4),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: KadhoraColors.templeCrimson,
        inactiveTrackColor: KadhoraColors.borderParchment,
        thumbColor: KadhoraColors.marigoldGold,
        overlayColor: Color(0x29E8B437),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: KadhoraColors.templeCrimson,
        linearTrackColor: KadhoraColors.borderParchment,
      ),
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: KadhoraColors.marigoldGold,
      onPrimary: KadhoraColors.inkEspresso,
      primaryContainer: Color(0xFF423124),
      onPrimaryContainer: KadhoraColors.marigoldGold,
      secondary: KadhoraColors.terracottaOchre,
      onSecondary: KadhoraColors.cardWhite,
      secondaryContainer: KadhoraColors.darkSurface,
      onSecondaryContainer: KadhoraColors.darkText,
      tertiary: KadhoraColors.templeCrimson,
      onTertiary: KadhoraColors.cardWhite,
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: KadhoraColors.darkCanvas,
      onSurface: KadhoraColors.darkText,
      surfaceContainerLowest: KadhoraColors.darkCard,
      surfaceContainerLow: KadhoraColors.darkCanvas,
      surfaceContainer: KadhoraColors.darkSurface,
      surfaceContainerHigh: KadhoraColors.darkBorder,
      surfaceContainerHighest: KadhoraColors.darkBorder,
      onSurfaceVariant: KadhoraColors.darkMuted,
      outline: KadhoraColors.darkBorder,
      outlineVariant: KadhoraColors.darkBorder,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: KadhoraColors.darkCanvas,
      textTheme: _buildTextTheme(
        base.textTheme,
        KadhoraColors.darkText,
        KadhoraColors.darkMuted,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: KadhoraColors.darkCanvas,
        foregroundColor: KadhoraColors.darkText,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: KadhoraColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: KadhoraColors.darkCard,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KadhoraColors.darkBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: KadhoraColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: const Color(0xFF423124),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: KadhoraColors.darkBorder),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: KadhoraColors.marigoldGold, size: 22);
          }
          return const IconThemeData(color: KadhoraColors.darkMuted, size: 22);
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: KadhoraColors.darkCard,
        selectedColor: KadhoraColors.marigoldGold,
        secondarySelectedColor: KadhoraColors.marigoldGold,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: const BorderSide(color: KadhoraColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          color: KadhoraColors.darkText,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: KadhoraColors.inkEspresso,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        checkmarkColor: KadhoraColors.inkEspresso,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: KadhoraColors.marigoldGold,
          foregroundColor: KadhoraColors.inkEspresso,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KadhoraColors.darkCard,
        hintStyle: const TextStyle(color: KadhoraColors.darkMuted, fontSize: 14),
        prefixIconColor: KadhoraColors.marigoldGold,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KadhoraColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KadhoraColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KadhoraColors.marigoldGold, width: 1.4),
        ),
      ),
    );
  }
}
