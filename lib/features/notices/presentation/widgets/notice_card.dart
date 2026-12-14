import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../time_label.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.serverTime,
    required this.expanded,
    required this.onTap,
    required this.onSwipe,
    required this.onLinkTap,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onSwipe;
  final ValueChanged<String> onLinkTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.appColors;
    final theme = Theme.of(context);
    final lang = context.locale.languageCode;
    final unread = !notice.isRead;

    final meta =
        '${timeLabel(notice.publishedAt, serverTime, context.locale.toString())}'
        ' · ${'category.${notice.category.name}'.tr()}';

    final card = AnimatedOpacity(
      // Read notices fade back so unread ones stand out.
      opacity: unread || expanded ? 1 : context.sizes.readOpacity,
      duration: const Duration(milliseconds: 250),
      child: Material(
        color: theme.colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radius),
          side: BorderSide(
            color: unread ? colors.unread : colors.cardBorder,
            width: unread ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CategoryIcon(category: notice.category),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.title(lang),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: unread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              meta,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (unread) const _NewTag(),
                    ],
                  ),
                  if (expanded) ...[
                    SizedBox(height: spacing.md),
                    Text(notice.body(lang), style: theme.textTheme.bodyMedium),
                    if (notice.link != null) ...[
                      SizedBox(height: spacing.sm),
                      ActionChip(
                        avatar: Icon(
                          Icons.attach_file,
                          size: context.sizes.smallIcon,
                        ),
                        label: Text('notices.attachment'.tr()),
                        onPressed: () => onLinkTap(notice.link!),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      label: unread
          ? 'notices.unread_semantics'.tr()
          : 'notices.read_semantics'.tr(),
      expanded: expanded,
      child: Dismissible(
        key: ValueKey('swipe_${notice.id}'),
        // We never remove the card, the swipe just flips read / unread.
        confirmDismiss: (_) async {
          onSwipe();
          return false;
        },
        background: _SwipeBackground(unread: unread, alignLeft: true),
        secondaryBackground: _SwipeBackground(unread: unread, alignLeft: false),
        child: card,
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      NoticeCategory.exams => Icons.campaign_outlined,
      NoticeCategory.classes => Icons.videocam_outlined,
      NoticeCategory.general => Icons.description_outlined,
    };

    return Container(
      width: context.sizes.iconBox,
      height: context.sizes.iconBox,
      decoration: BoxDecoration(
        color: context.appColors.iconBackground,
        borderRadius: BorderRadius.circular(context.spacing.sm),
      ),
      child: Icon(
        icon,
        size: context.sizes.icon,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

/// A dot plus the word "New", so unread does not rely on colour alone.
class _NewTag extends StatelessWidget {
  const _NewTag();

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.unread;

    return Padding(
      padding: EdgeInsets.only(left: context.spacing.sm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: context.sizes.dot,
            height: context.sizes.dot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: context.spacing.xs),
          Text(
            'notices.new_tag'.tr(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.unread, required this.alignLeft});

  final bool unread;
  final bool alignLeft;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = Theme.of(context).colorScheme.primary;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.lg),
      alignment: alignLeft ? Alignment.centerLeft : Alignment.centerRight,
      decoration: BoxDecoration(
        color: context.appColors.iconBackground,
        borderRadius: BorderRadius.circular(spacing.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unread ? Icons.mark_email_read_outlined : Icons.markunread_outlined,
            color: color,
          ),
          SizedBox(width: spacing.sm),
          Text(
            unread ? 'save.swipe_read'.tr() : 'save.swipe_unread'.tr(),
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
