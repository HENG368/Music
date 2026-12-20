import 'package:flutter/material.dart';

enum AppThemeOption {
  dark('Dark'),
  midnight('Midnight'),
  light('Light');

  const AppThemeOption(this.label);
  final String label;
}

class AppColors {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceInput,
    required this.border,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.liked,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.navBar,
    required this.miniPlayer,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceInput;
  final Color border;
  final Color accent;
  final Color accentStrong;
  final Color accentSoft;
  final Color liked;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color navBar;
  final Color miniPlayer;

  static const dark = AppColors(
    background: Color(0xFF0D0B14),
    surface: Color(0xFF171522),
    surfaceElevated: Color(0xFF211E30),
    surfaceInput: Color(0xFF1D1A2B),
    border: Color(0xFF2A263D),
    accent: Color(0xFFA78BFA),
    accentStrong: Color(0xFF9B5CFF),
    accentSoft: Color(0xFF2A2440),
    liked: Color(0xFFE5A8D8),
    textPrimary: Color(0xFFF4F3F8),
    textSecondary: Color(0xFFB3AEC4),
    textMuted: Color(0xFF7E7991),
    navBar: Color(0xFF161421),
    miniPlayer: Color(0xFF1E1B2D),
  );

  static const midnight = AppColors(
    background: Color(0xFF07070C),
    surface: Color(0xFF11111B),
    surfaceElevated: Color(0xFF1B1A2A),
    surfaceInput: Color(0xFF161524),
    border: Color(0xFF262438),
    accent: Color(0xFFB388FF),
    accentStrong: Color(0xFF8C52FF),
    accentSoft: Color(0xFF241E3A),
    liked: Color(0xFFF0A6CA),
    textPrimary: Color(0xFFF8F7FC),
    textSecondary: Color(0xFFAFAAC2),
    textMuted: Color(0xFF746F88),
    navBar: Color(0xFF0E0D16),
    miniPlayer: Color(0xFF181626),
  );

  static const light = AppColors(
    background: Color(0xFFF5F3FA),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFECE8F7),
    surfaceInput: Color(0xFFEBE7F5),
    border: Color(0xFFDCD6EC),
    accent: Color(0xFF7C4DFF),
    accentStrong: Color(0xFF6B35F5),
    accentSoft: Color(0xFFE9E2FF),
    liked: Color(0xFFD85B9F),
    textPrimary: Color(0xFF171422),
    textSecondary: Color(0xFF4F4A63),
    textMuted: Color(0xFF7B7690),
    navBar: Color(0xFFFFFFFF),
    miniPlayer: Color(0xFFEDE9F8),
  );

  static AppColors forOption(AppThemeOption option) {
    switch (option) {
      case AppThemeOption.dark:
        return dark;
      case AppThemeOption.midnight:
        return midnight;
      case AppThemeOption.light:
        return light;
    }
  }
}

class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension(this.colors);

  final AppColors colors;

  @override
  AppThemeExtension copyWith({AppColors? colors}) {
    return AppThemeExtension(colors ?? this.colors);
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}

extension AppThemeContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppThemeExtension>()?.colors ?? AppColors.dark;
}

class AppTheme {
  static ThemeData build(AppThemeOption option) {
    final colors = AppColors.forOption(option);
    final isLight = option == AppThemeOption.light;
    final brightness = isLight ? Brightness.light : Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accentStrong,
        brightness: brightness,
        primary: colors.accent,
        surface: colors.surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardColor: colors.surface,
      dividerColor: colors.border,
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.accent,
        inactiveTrackColor: colors.border,
        thumbColor: colors.textPrimary,
        overlayColor: colors.accent.withValues(alpha: 0.16),
        trackHeight: 3.5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.accent;
          }
          return colors.surfaceElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return colors.border;
        }),
      ),
      extensions: [AppThemeExtension(colors)],
    );
  }
}
