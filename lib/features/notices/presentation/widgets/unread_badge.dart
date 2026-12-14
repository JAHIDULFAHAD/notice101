import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final locale = context.locale.toString();
    final label = NumberFormat.decimalPattern(locale).format(count);

    return Semantics(
      label: 'notices.unread_count'.tr(args: [label]),
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Container(
          key: ValueKey(count),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm,
            vertical: context.sizes.badgeVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: context.appColors.unread,
            borderRadius: BorderRadius.circular(spacing.radius),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.surface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
