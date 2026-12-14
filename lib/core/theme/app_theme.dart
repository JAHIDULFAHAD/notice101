import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_sizes.dart';
import 'app_spacing.dart';

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: Palette.teal,
      primary: Palette.teal,
      error: Palette.red,
      surface: Colors.white,
      onSurface: Palette.ink,
    );
    return _build(scheme, AppColors.light);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: Palette.teal,
      brightness: Brightness.dark,
      primary: const Color(0xFF38BDF8),
      error: Palette.red,
      surface: const Color(0xFF0B1A22),
      onSurface: const Color(0xFFE6F0F4),
    );
    return _build(scheme, AppColors.dark);
  }

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    const spacing = AppSpacing();
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [colors, spacing, const AppSizes()],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.cardBorder),
        showCheckmark: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Palette.ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: colors.snackAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radius),
        ),
      ),
    );
  }
}

/// Short helpers so widgets can write `context.spacing.md`.
extension ThemeX on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
  AppSizes get sizes => Theme.of(this).extension<AppSizes>()!;
}
