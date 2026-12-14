import 'package:material_ui/material_ui.dart';

class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.radius = 12,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double radius;

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? radius,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      radius: radius ?? this.radius,
    );
  }

  // Spacing is the same in light and dark, so no real lerp needed.
  @override
  AppSpacing lerp(AppSpacing? other, double t) => other ?? this;
}
