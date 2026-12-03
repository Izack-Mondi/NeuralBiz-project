import 'package:flutter/material.dart';

import 'neuralbiz_colors.dart';
import 'neuralbiz_motion.dart';
import 'neuralbiz_radius.dart';
import 'neuralbiz_shadows.dart';
import 'neuralbiz_spacing.dart';
import 'neuralbiz_typography.dart';

class NeuralBizTheme {
  NeuralBizTheme._();

  static ThemeData get dark {
    final textTheme = ThemeData.dark().textTheme.copyWith(
      displayLarge: NeuralBizTypography.headlineLarge.copyWith(color: NeuralBizColors.textPrimary),
      displayMedium: NeuralBizTypography.headlineMedium.copyWith(color: NeuralBizColors.textPrimary),
      headlineLarge: NeuralBizTypography.headlineLarge.copyWith(color: NeuralBizColors.textPrimary),
      headlineMedium: NeuralBizTypography.headlineMedium.copyWith(color: NeuralBizColors.textPrimary),
      titleLarge: NeuralBizTypography.titleLarge.copyWith(color: NeuralBizColors.textPrimary),
      titleMedium: NeuralBizTypography.titleMedium.copyWith(color: NeuralBizColors.textPrimary),
      bodyLarge: NeuralBizTypography.bodyLarge.copyWith(color: NeuralBizColors.textSecondary),
      bodyMedium: NeuralBizTypography.bodyMedium.copyWith(color: NeuralBizColors.textSecondary),
      bodySmall: NeuralBizTypography.bodySmall.copyWith(color: NeuralBizColors.textMuted),
      labelLarge: NeuralBizTypography.labelLarge.copyWith(color: NeuralBizColors.textPrimary),
      labelMedium: NeuralBizTypography.labelMedium.copyWith(color: NeuralBizColors.textSecondary),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NeuralBizColors.background,
      primaryColor: NeuralBizColors.brandPrimary,
      colorScheme: const ColorScheme.dark(
        primary: NeuralBizColors.brandPrimary,
        secondary: NeuralBizColors.brandPrimaryDark,
        surface: NeuralBizColors.backgroundSurface,
        onSurface: NeuralBizColors.textPrimary,
        onPrimary: NeuralBizColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: NeuralBizColors.background,
        foregroundColor: NeuralBizColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: NeuralBizColors.border,
        thickness: 1,
      ),
      iconTheme: const IconThemeData(
        color: NeuralBizColors.textPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: NeuralBizColors.backgroundSurface,
        contentTextStyle: NeuralBizTypography.bodyMedium.copyWith(
          color: NeuralBizColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NeuralBizRadius.sm),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: NeuralBizColors.brandPrimary,
        foregroundColor: NeuralBizColors.background,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NeuralBizColors.backgroundElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NeuralBizRadius.md),
          borderSide: const BorderSide(color: NeuralBizColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NeuralBizRadius.md),
          borderSide: const BorderSide(color: NeuralBizColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NeuralBizRadius.md),
          borderSide: const BorderSide(color: NeuralBizColors.brandPrimary),
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        NeuralBizTokens(),
      ],
    );
  }
}

class NeuralBizTokens extends ThemeExtension<NeuralBizTokens> {
  const NeuralBizTokens();

  Color get brandPrimary => NeuralBizColors.brandPrimary;
  Color get surface => NeuralBizColors.backgroundSurface;
  Color get surfaceElevated => NeuralBizColors.backgroundElevated;
  Color get border => NeuralBizColors.border;
  Color get textPrimary => NeuralBizColors.textPrimary;
  Color get textSecondary => NeuralBizColors.textSecondary;
  double get spacingXs => NeuralBizSpacing.xs;
  double get spacingMd => NeuralBizSpacing.md;
  double get radiusMd => NeuralBizRadius.md;
  List<BoxShadow> get cardShadow => NeuralBizShadows.card;
  Duration get motionStandard => NeuralBizMotion.standard;

  @override
  NeuralBizTokens copyWith({
    Color? brandPrimary,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    double? spacingXs,
    double? spacingMd,
    double? radiusMd,
    List<BoxShadow>? cardShadow,
    Duration? motionStandard,
  }) {
    return NeuralBizTokens();
  }

  @override
  NeuralBizTokens lerp(ThemeExtension<NeuralBizTokens>? other, double t) {
    if (other is! NeuralBizTokens) {
      return this;
    }
    return NeuralBizTokens();
  }
}
