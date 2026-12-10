import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../providers/notice_list_controller.dart';
import '../providers/notice_list_state.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_debug_panel.dart';

class NoticeBoardScreen extends ConsumerWidget {
  const NoticeBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(noticeListControllerProvider);
    final controller = ref.read(noticeListControllerProvider.notifier);
    final state = asyncState.valueOrNull;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            children: [
              _NoticeListHeader(
                filter: state?.filter ?? NoticeFilter.all,
                unreadCount: state?.unreadCount ?? 0,
                canMarkAllRead: (state?.unreadCount ?? 0) > 0,
                isSaving: state?.isSaving ?? false,
                onFilterChanged: controller.setFilter,
                onMarkAllRead: () => _markAllRead(context, ref),
              ),
              const SizedBox(height: AppSpacing.md),
              const NoticeDebugPanel(),
            ],
          ),
        ),
        Expanded(child: _buildList(context, ref, asyncState, state)),
      ],
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<NoticeListState> asyncState,
    NoticeListState? state,
  ) {
    if (asyncState.isLoading && state == null) {
      return const _LoadingNoticeList();
    }

    if (asyncState.hasError || state?.hasLoadError == true) {
      return _LoadErrorView(
        onRetry: () =>
            ref.read(noticeListControllerProvider.notifier).retryLoad(),
      );
    }

    if (state == null) return const _LoadingNoticeList();

    if (state.isRefreshing) return const _LoadingNoticeList();

    if (state.notices.isEmpty) {
      return _refreshable(
        context,
        ref,
        _EmptyNoticeList(
          title: context.tr('notices.emptyTitle'),
          message: context.tr('notices.emptyMessage'),
        ),
      );
    }

    if (state.visibleNotices.isEmpty && state.filter == NoticeFilter.unread) {
      return _refreshable(
        context,
        ref,
        _EmptyNoticeList(
          title: context.tr('notices.caughtUp'),
          message: context.tr('notices.caughtUpMessage'),
        ),
      );
    }

    return _refreshable(
      context,
      ref,
      ListView.separated(
        key: const ValueKey('notice-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        itemCount: state.visibleNotices.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final notice = state.visibleNotices[index];
          return NoticeCard(
            notice: notice,
            expanded: state.expandedNoticeId == notice.id,
            onTap: () => _openNotice(context, ref, notice.id),
          );
        },
      ),
    );
  }

  Widget _refreshable(BuildContext context, WidgetRef ref, Widget child) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(noticeListControllerProvider.notifier).refresh();
        if (!context.mounted) return;
        final refreshed = ref.read(noticeListControllerProvider).valueOrNull;
        if (refreshed?.hasLoadError == true) {
          _showMessage(context, context.tr('notices.refreshFailed'));
        }
      },
      child: child,
    );
  }

  Future<void> _openNotice(
    BuildContext context,
    WidgetRef ref,
    String noticeId,
  ) async {
    final result = await ref
        .read(noticeListControllerProvider.notifier)
        .toggleExpandedNotice(noticeId);
    if (!context.mounted || result != NoticeOperationResult.failed) return;

    final state = ref.read(noticeListControllerProvider).valueOrNull;
    _showSaveFailure(
      context,
      ref,
      isBulk: state?.failedOperation?.kind == NoticeSaveKind.markAllRead,
    );
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(noticeListControllerProvider.notifier)
        .markAllRead();
    if (!context.mounted) return;

    if (result == NoticeOperationResult.failed) {
      _showSaveFailure(context, ref, isBulk: true);
    } else if (result == NoticeOperationResult.succeeded) {
      _showMessage(context, context.tr('notices.markAllSucceeded'));
    }
  }

  void _showSaveFailure(
    BuildContext context,
    WidgetRef ref, {
    required bool isBulk,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              isBulk ? 'notices.markAllFailed' : 'notices.markReadFailed',
            ),
          ),
          action: SnackBarAction(
            label: context.tr('common.retry'),
            onPressed: () => _retrySave(context, ref, isBulk: isBulk),
          ),
        ),
      );
  }

  Future<void> _retrySave(
    BuildContext context,
    WidgetRef ref, {
    required bool isBulk,
  }) async {
    final result = await ref
        .read(noticeListControllerProvider.notifier)
        .retryFailedOperation();
    if (!context.mounted) return;

    if (result == NoticeOperationResult.failed) {
      _showSaveFailure(context, ref, isBulk: isBulk);
    } else if (result == NoticeOperationResult.succeeded) {
      _showMessage(
        context,
        context.tr(
          isBulk ? 'notices.markAllSucceeded' : 'notices.markReadSucceeded',
        ),
      );
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _NoticeListHeader extends StatelessWidget {
  const _NoticeListHeader({
    required this.filter,
    required this.unreadCount,
    required this.canMarkAllRead,
    required this.isSaving,
    required this.onFilterChanged,
    required this.onMarkAllRead,
  });

  final NoticeFilter filter;
  final int unreadCount;
  final bool canMarkAllRead;
  final bool isSaving;
  final ValueChanged<NoticeFilter> onFilterChanged;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.tr('notices.heading'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            if (canMarkAllRead)
              TextButton.icon(
                key: const ValueKey('mark-all-read'),
                onPressed: isSaving ? null : onMarkAllRead,
                icon: const Icon(Icons.done_all),
                label: Text(context.tr('notices.markAllRead')),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            FilterChip(
              key: const ValueKey('filter-all'),
              selected: filter == NoticeFilter.all,
              label: Text(context.tr('notices.filterAll')),
              onSelected: (_) => onFilterChanged(NoticeFilter.all),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilterChip(
              key: const ValueKey('filter-unread'),
              selected: filter == NoticeFilter.unread,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr('notices.filterUnread')),
                  const SizedBox(width: AppSpacing.sm),
                  Badge(
                    label: Text('$unreadCount'),
                    isLabelVisible: unreadCount > 0,
                  ),
                ],
              ),
              onSelected: (_) => onFilterChanged(NoticeFilter.unread),
            ),
          ],
        ),
      ],
    );
  }
}

class _LoadingNoticeList extends StatelessWidget {
  const _LoadingNoticeList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: const ValueKey('notice-loading-skeleton'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      itemCount: 5,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => const _NoticeCardSkeleton(),
    );
  }
}

class _NoticeCardSkeleton extends StatelessWidget {
  const _NoticeCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final skeletonColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSpacing.xxl,
              height: AppSpacing.xxl,
              decoration: BoxDecoration(
                color: skeletonColor,
                borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBar(width: double.infinity, color: skeletonColor),
                  const SizedBox(height: AppSpacing.sm),
                  _SkeletonBar(width: 140, color: skeletonColor),
                  const SizedBox(height: AppSpacing.md),
                  _SkeletonBar(width: 95, color: skeletonColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: AppSpacing.md,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
    );
  }
}

class _EmptyNoticeList extends StatelessWidget {
  const _EmptyNoticeList({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 320,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.campaign_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                    semanticLabel: context.tr('notices.emptyIcon'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadErrorView extends StatelessWidget {
  const _LoadErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 320,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.wifi_off_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                    semanticLabel: context.tr('notices.errorIcon'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    context.tr('notices.loadErrorTitle'),
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    context.tr('notices.loadErrorMessage'),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.tr('common.retry')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
