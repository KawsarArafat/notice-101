import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.expanded,
    required this.onTap,
    super.key,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale.languageCode == 'bn';
    final title = isBangla ? notice.titleBn : notice.titleEn;
    final body = isBangla ? notice.bodyBn : notice.bodyEn;
    final category = context.tr('notices.categories.${notice.category}');
    final readLabel = context.tr(
      notice.isRead ? 'notices.read' : 'notices.unread',
    );
    final time = notice.publishedAt.substring(0, 5);
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      expanded: expanded,
      label: context.tr(
        'notices.cardSemantics',
        namedArgs: {
          'title': title,
          'category': category,
          'status': readLabel,
          'time': time,
        },
      ),
      child: Card(
        key: ValueKey('notice-card-surface-${notice.id}'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(
            color: notice.isRead
                ? theme.colorScheme.outlineVariant
                : theme.colorScheme.primary,
            width: notice.isRead ? 1 : 1.5,
          ),
        ),
        child: InkWell(
          key: ValueKey('notice-card-${notice.id}'),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: AppSpacing.xxl,
                      height: AppSpacing.xxl,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.controlRadius,
                        ),
                      ),
                      child: Icon(
                        _categoryIcon(notice.category),
                        color: theme.colorScheme.primary,
                        semanticLabel: context.tr(
                          'notices.categories.${notice.category}',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: notice.isRead
                                ? theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  )
                                : theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _CategoryLabel(label: category),
                              Text(
                                context.tr(
                                  'notices.publishedAt',
                                  namedArgs: {'time': time},
                                ),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _ReadIndicator(isRead: notice.isRead),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeInOut,
                  child: expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                body,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: notice.isRead
                                      ? theme.colorScheme.onSurfaceVariant
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'classes' => Icons.menu_book_outlined,
      'exams' => Icons.assignment_outlined,
      _ => Icons.campaign_outlined,
    };
  }
}

class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      ),
      child: Text(label, style: theme.textTheme.labelSmall),
    );
  }
}

class _ReadIndicator extends StatelessWidget {
  const _ReadIndicator({required this.isRead});

  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (isRead) {
      return Column(
        children: [
          Icon(
            Icons.mark_email_read_outlined,
            color: theme.colorScheme.onSurfaceVariant,
            semanticLabel: context.tr('notices.read'),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.tr('notices.read'),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Icon(
          Icons.circle,
          size: AppSpacing.md,
          color: theme.colorScheme.primary,
          semanticLabel: context.tr('notices.unread'),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          context.tr('notices.new'),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
