import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Grey placeholder rows that slowly pulse while notices load.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key});

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return FadeTransition(
      opacity: Tween<double>(
        begin: context.sizes.skeletonMinOpacity,
        end: 1,
      ).animate(_controller),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(spacing.lg),
        itemCount: 6,
        separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
        itemBuilder: (_, _) => const _SkeletonRow(),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = context.appColors.skeleton;
    final sizes = context.sizes;

    Widget box(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(spacing.sm),
      ),
    );

    return Row(
      children: [
        box(sizes.skeletonBox, sizes.skeletonBox),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              box(double.infinity, sizes.skeletonLine),
              SizedBox(height: spacing.sm),
              box(sizes.skeletonShortLine, sizes.skeletonLine),
            ],
          ),
        ),
      ],
    );
  }
}
