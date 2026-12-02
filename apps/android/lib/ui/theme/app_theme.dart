// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/material.dart';

@immutable
class VaultSemanticColors extends ThemeExtension<VaultSemanticColors> {
  const VaultSemanticColors({
    required this.cardBorder,
    required this.subtleSurface,
    required this.accentSoft,
    required this.warningBg,
    required this.warningFg,
    required this.dangerBg,
    required this.dangerFg,
    required this.successBg,
    required this.successFg,
  });

  final Color cardBorder;
  final Color subtleSurface;
  final Color accentSoft;
  final Color warningBg;
  final Color warningFg;
  final Color dangerBg;
  final Color dangerFg;
  final Color successBg;
  final Color successFg;

  @override
  VaultSemanticColors copyWith({
    Color? cardBorder,
    Color? subtleSurface,
    Color? accentSoft,
    Color? warningBg,
    Color? warningFg,
    Color? dangerBg,
    Color? dangerFg,
    Color? successBg,
    Color? successFg,
  }) {
    return VaultSemanticColors(
      cardBorder: cardBorder ?? this.cardBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      accentSoft: accentSoft ?? this.accentSoft,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerFg: dangerFg ?? this.dangerFg,
      successBg: successBg ?? this.successBg,
      successFg: successFg ?? this.successFg,
    );
  }

  @override
  VaultSemanticColors lerp(ThemeExtension<VaultSemanticColors>? other, double t) {
    if (other is! VaultSemanticColors) return this;
    return VaultSemanticColors(
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const Color _primaryLight = Color(0xFF0D7A67);
  static const Color _primaryDark = Color(0xFF2DD4BF);

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: _primaryLight,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD5F3EC),
      onPrimaryContainer: Color(0xFF063A31),
      secondary: Color(0xFF334155),
      onSecondary: Colors.white,
      surface: Color(0xFFF6F8FA),
      onSurface: Color(0xFF0F172A),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFFDFEFE),
      surfaceContainer: Color(0xFFEEF2F6),
      onSurfaceVariant: Color(0xFF475569),
      outline: Color(0xFFE2E8F0),
      error: Color(0xFFDC2626),
    );

    const semantic = VaultSemanticColors(
      cardBorder: Color(0xFFE4E9F0),
      subtleSurface: Color(0xFFF1F5F9),
      accentSoft: Color(0xFFE3F5F1),
      warningBg: Color(0xFFFEF3C7),
      warningFg: Color(0xFFB45309),
      dangerBg: Color(0xFFFEE2E2),
      dangerFg: Color(0xFFB91C1C),
      successBg: Color(0xFFDCFCE7),
      successFg: Color(0xFF15803D),
    );

    return _buildBaseTheme(scheme, semantic, Brightness.light);
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: _primaryDark,
      onPrimary: Color(0xFF042620),
      primaryContainer: Color(0xFF113C36),
      onPrimaryContainer: Color(0xFFB8F5EA),
      secondary: Color(0xFF94A3B8),
      onSecondary: Color(0xFF0F172A),
      surface: Color(0xFF0B1016),
      onSurface: Color(0xFFF1F5F9),
      surfaceContainerLowest: Color(0xFF121923),
      surfaceContainerLow: Color(0xFF151E2A),
      surfaceContainer: Color(0xFF1B2533),
      onSurfaceVariant: Color(0xFF94A3B8),
      outline: Color(0xFF243041),
      error: Color(0xFFF87171),
    );

    const semantic = VaultSemanticColors(
      cardBorder: Color(0xFF1F2A3A),
      subtleSurface: Color(0xFF182230),
      accentSoft: Color(0xFF10312C),
      warningBg: Color(0xFF3A280A),
      warningFg: Color(0xFFFBBF24),
      dangerBg: Color(0xFF3B1518),
      dangerFg: Color(0xFFFCA5A5),
      successBg: Color(0xFF103321),
      successFg: Color(0xFF4ADE80),
    );

    return _buildBaseTheme(scheme, semantic, Brightness.dark);
  }

  static ThemeData _buildBaseTheme(
    ColorScheme scheme,
    VaultSemanticColors semantic,
    Brightness brightness,
  ) {
    final baseText = Typography.material2021(platform: TargetPlatform.android)
        .englishLike
        .apply(
          fontFamily: 'Vazirmatn',
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Vazirmatn',
      scaffoldBackgroundColor: scheme.surface,
      textTheme: baseText.copyWith(
        headlineMedium: baseText.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          height: 1.3,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          height: 1.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: semantic.cardBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: semantic.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: semantic.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: semantic.cardBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      extensions: [semantic],
    );
  }
}

extension VaultThemeContext on BuildContext {
  VaultSemanticColors get vaultColors =>
      Theme.of(this).extension<VaultSemanticColors>()!;
}
