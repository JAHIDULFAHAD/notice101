import 'package:material_ui/material_ui.dart';

/// The four colours from the brief.
class Palette {
  static const teal = Color(0xFF0891B2);
  static const tealLight = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const red = Color(0xFFE5484D);
}

/// Extra colours that Material's ColorScheme doesn't have a slot for.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.unread,
    required this.iconBackground,
    required this.cardBorder,
    required this.skeleton,
    required this.mutedText,
    required this.errorBackground,
    required this.snackAction,
  });

  final Color unread;
  final Color iconBackground;
  final Color cardBorder;
  final Color skeleton;
  final Color mutedText;
  final Color errorBackground;
  final Color snackAction;

  static const light = AppColors(
    unread: Palette.teal,
    iconBackground: Palette.tealLight,
    cardBorder: Color(0xFFDDE3EA),
    skeleton: Color(0xFFDDE2EC),
    mutedText: Color(0xFF64748B),
    errorBackground: Color(0xFFFBE4E1),
    snackAction: Color(0xFFF5A524),
  );

  static const dark = AppColors(
    unread: Color(0xFF38BDF8),
    iconBackground: Color(0xFF16394A),
    cardBorder: Color(0xFF26404D),
    skeleton: Color(0xFF233845),
    mutedText: Color(0xFF94A3B8),
    errorBackground: Color(0xFF3D1F22),
    snackAction: Color(0xFFF5A524),
  );

  @override
  AppColors copyWith({
    Color? unread,
    Color? iconBackground,
    Color? cardBorder,
    Color? skeleton,
    Color? mutedText,
    Color? errorBackground,
    Color? snackAction,
  }) {
    return AppColors(
      unread: unread ?? this.unread,
      iconBackground: iconBackground ?? this.iconBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      skeleton: skeleton ?? this.skeleton,
      mutedText: mutedText ?? this.mutedText,
      errorBackground: errorBackground ?? this.errorBackground,
      snackAction: snackAction ?? this.snackAction,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      unread: Color.lerp(unread, other.unread, t)!,
      iconBackground: Color.lerp(iconBackground, other.iconBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      errorBackground: Color.lerp(errorBackground, other.errorBackground, t)!,
      snackAction: Color.lerp(snackAction, other.snackAction, t)!,
    );
  }
}
