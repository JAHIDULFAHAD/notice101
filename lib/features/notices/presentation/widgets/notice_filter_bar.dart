import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../notice_filter.dart';

class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final NoticeFilter selected;
  final ValueChanged<NoticeFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: context.spacing.sm,
      runSpacing: context.spacing.xs,
      children: [
        for (final filter in NoticeFilter.values)
          ChoiceChip(
            label: Text(filter.labelKey.tr()),
            selected: filter == selected,
            onSelected: (_) => onChanged(filter),
            selectedColor: scheme.primary,
            labelStyle: TextStyle(
              color: filter == selected ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
      ],
    );
  }
}
