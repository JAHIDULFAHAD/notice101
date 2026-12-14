import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/debug/debug_flags.dart';
import '../../../core/settings/theme_mode_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/notice.dart';
import 'notice_filter.dart';
import 'notices_controller.dart';
import 'widgets/message_view.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_filter_bar.dart';
import 'widgets/notice_skeleton_list.dart';
import 'widgets/unread_badge.dart';

enum _MenuItem { language, theme, failLoad, failSave, emptyResponse }

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  NoticeFilter _filter = NoticeFilter.all;
  String? _expandedId;

  NoticesController get _controller =>
      ref.read(noticesControllerProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final noticesAsync = ref.watch(noticesControllerProvider);
    final feed = noticesAsync.value;
    final showActions =
        !noticesAsync.isLoading &&
        !noticesAsync.hasError &&
        feed != null &&
        feed.notices.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('notices.title'.tr()),
            if (showActions && feed.unreadCount > 0) ...[
              SizedBox(width: context.spacing.sm),
              UnreadBadge(count: feed.unreadCount),
            ],
          ],
        ),
        actions: [
          if (showActions)
            TextButton(
              onPressed: feed.unreadCount > 0 ? _markAllRead : null,
              child: Text('notices.mark_all_read'.tr()),
            ),
          _buildMenu(),
        ],
      ),
      body: noticesAsync.when(
        // Show the skeleton again when Retry is pressed.
        skipLoadingOnRefresh: false,
        loading: () => const NoticeSkeletonList(),
        error: (_, _) => Center(
          child: MessageView(
            icon: Icons.warning_amber_rounded,
            iconBackground: context.appColors.errorBackground,
            title: 'error.title'.tr(),
            message: 'error.message'.tr(),
            buttonLabel: 'error.retry'.tr(),
            onPressed: () => ref.invalidate(noticesControllerProvider),
          ),
        ),
        data: _buildList,
      ),
    );
  }

  Widget _buildList(NoticeFeed feed) {
    final spacing = context.spacing;

    if (feed.notices.isEmpty) {
      return _refreshable(
        MessageView(
          icon: Icons.campaign_outlined,
          iconBackground: context.appColors.iconBackground,
          title: 'empty.title'.tr(),
          message: 'empty.message'.tr(),
        ),
      );
    }

    final visible = feed.notices
        .where((n) => _filter.matches(n, keepId: _expandedId))
        .toList();

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.lg),
          child: Align(
            alignment: Alignment.centerLeft,
            child: NoticeFilterBar(
              selected: _filter,
              onChanged: (filter) => setState(() {
                _filter = filter;
                _expandedId = null;
              }),
            ),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? _refreshable(_emptyForFilter())
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(spacing.lg),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
                    itemBuilder: (context, index) {
                      final notice = visible[index];
                      return NoticeCard(
                        key: ValueKey(notice.id),
                        notice: notice,
                        serverTime: feed.serverTime,
                        expanded: notice.id == _expandedId,
                        onTap: () => _onTap(notice),
                        onSwipe: () => _changeRead(
                          notice.id,
                          isRead: !notice.isRead,
                          offerUndo: true,
                        ),
                        onLinkTap: _copyLink,
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _emptyForFilter() {
    final caughtUp = _filter == NoticeFilter.unread;
    return MessageView(
      icon: caughtUp ? Icons.done_all_rounded : Icons.inbox_outlined,
      iconBackground: context.appColors.iconBackground,
      title: caughtUp
          ? 'empty.caught_up_title'.tr()
          : 'empty.category_title'.tr(),
      message: caughtUp
          ? 'empty.caught_up_message'.tr()
          : 'empty.category_message'.tr(),
    );
  }

  /// Empty views still need to be scrollable for pull to refresh to work.
  Widget _refreshable(Widget child) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: constraints.maxHeight,
              child: Center(child: child),
            ),
          ],
        ),
      ),
    );
  }

  void _onTap(Notice notice) {
    setState(() {
      _expandedId = _expandedId == notice.id ? null : notice.id;
    });
    if (!notice.isRead) _changeRead(notice.id, isRead: true);
  }

  Future<void> _changeRead(
    String id, {
    required bool isRead,
    bool offerUndo = false,
  }) async {
    final result = isRead
        ? await _controller.markRead(id)
        : await _controller.markUnread(id);
    if (!mounted) return;

    if (result == SaveResult.failed) {
      _showSnack(
        isRead ? 'save.mark_read_failed'.tr() : 'save.mark_unread_failed'.tr(),
        actionLabel: 'save.retry'.tr(),
        onAction: () => _changeRead(id, isRead: isRead, offerUndo: offerUndo),
      );
    } else if (result == SaveResult.saved && offerUndo) {
      _showSnack(
        isRead ? 'save.marked_read'.tr() : 'save.marked_unread'.tr(),
        actionLabel: 'save.undo'.tr(),
        onAction: () => _changeRead(id, isRead: !isRead),
      );
    }
  }

  Future<void> _markAllRead() async {
    final result = await _controller.markAllRead();
    if (!mounted) return;
    if (result == SaveResult.failed) {
      _showSnack(
        'save.mark_all_failed'.tr(),
        actionLabel: 'save.retry'.tr(),
        onAction: _markAllRead,
      );
    }
  }

  Future<void> _refresh() async {
    final ok = await _controller.refresh();
    if (!ok && mounted && ref.read(noticesControllerProvider).hasValue) {
      _showSnack('error.refresh_failed'.tr());
    }
  }

  Future<void> _copyLink(String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (mounted) _showSnack('notices.link_copied'.tr());
  }

  void _showSnack(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 4),
          action: actionLabel == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: onAction!),
        ),
      );
  }

  Widget _buildMenu() {
    final flags = ref.read(debugFlagsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<_MenuItem>(
      tooltip: 'menu.more'.tr(),
      onSelected: _onMenu,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _MenuItem.language,
          child: Text('menu.language'.tr()),
        ),
        PopupMenuItem(
          value: _MenuItem.theme,
          child: Text(isDark ? 'menu.light_mode'.tr() : 'menu.dark_mode'.tr()),
        ),
        // Debug switches are only in debug builds.
        if (kDebugMode) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _MenuItem.failLoad,
            child: Text('menu.debug_fail_load'.tr()),
          ),
          PopupMenuItem(
            value: _MenuItem.failSave,
            child: Text(
              _debugLabel('menu.debug_fail_save', flags.failNextSave),
            ),
          ),
          PopupMenuItem(
            value: _MenuItem.emptyResponse,
            child: Text(_debugLabel('menu.debug_empty', flags.emptyResponse)),
          ),
        ],
      ],
    );
  }

  /// Plain items (no checkbox) so all debug items line up.
  /// A switch that is on gets "(on)" after its name.
  String _debugLabel(String key, bool isOn) {
    final label = key.tr();
    return isOn ? 'menu.debug_on'.tr(args: [label]) : label;
  }

  void _onMenu(_MenuItem item) {
    final flags = ref.read(debugFlagsProvider);
    switch (item) {
      case _MenuItem.language:
        final isBangla = context.locale.languageCode == 'bn';
        context.setLocale(Locale(isBangla ? 'en' : 'bn'));
      case _MenuItem.theme:
        ref
            .read(appThemeModeProvider.notifier)
            .toggle(Theme.of(context).brightness);
      case _MenuItem.failLoad:
        flags.failNextLoad = true;
        ref.invalidate(noticesControllerProvider);
      case _MenuItem.failSave:
        setState(() => flags.failNextSave = !flags.failNextSave);
      case _MenuItem.emptyResponse:
        flags.emptyResponse = !flags.emptyResponse;
        ref.invalidate(noticesControllerProvider);
    }
  }
}
