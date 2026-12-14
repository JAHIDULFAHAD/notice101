import 'package:material_ui/material_ui.dart';

/// Fixed sizes used by the notice widgets, kept here so no widget
/// has its own magic numbers.
class AppSizes extends ThemeExtension<AppSizes> {
  const AppSizes({
    this.iconBox = 40,
    this.icon = 22,
    this.smallIcon = 18,
    this.dot = 8,
    this.badgeVerticalPadding = 2,
    this.messageIconRadius = 36,
    this.messageIcon = 32,
    this.skeletonBox = 48,
    this.skeletonLine = 12,
    this.skeletonShortLine = 110,
    this.readOpacity = 0.55,
    this.skeletonMinOpacity = 0.45,
  });

  final double iconBox;
  final double icon;
  final double smallIcon;
  final double dot;
  final double badgeVerticalPadding;
  final double messageIconRadius;
  final double messageIcon;
  final double skeletonBox;
  final double skeletonLine;
  final double skeletonShortLine;

  /// How much read notices fade back.
  final double readOpacity;
  final double skeletonMinOpacity;

  @override
  AppSizes copyWith({double? iconBox, double? dot, double? readOpacity}) {
    return AppSizes(
      iconBox: iconBox ?? this.iconBox,
      icon: icon,
      smallIcon: smallIcon,
      dot: dot ?? this.dot,
      badgeVerticalPadding: badgeVerticalPadding,
      messageIconRadius: messageIconRadius,
      messageIcon: messageIcon,
      skeletonBox: skeletonBox,
      skeletonLine: skeletonLine,
      skeletonShortLine: skeletonShortLine,
      readOpacity: readOpacity ?? this.readOpacity,
      skeletonMinOpacity: skeletonMinOpacity,
    );
  }

  // Same sizes in light and dark mode.
  @override
  AppSizes lerp(AppSizes? other, double t) => other ?? this;
}
