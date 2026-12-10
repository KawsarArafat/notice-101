import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/notice_providers.dart';
import '../providers/notice_list_controller.dart';

class NoticeDebugPanel extends ConsumerStatefulWidget {
  const NoticeDebugPanel({super.key});

  @override
  ConsumerState<NoticeDebugPanel> createState() => _NoticeDebugPanelState();
}

class _NoticeDebugPanelState extends ConsumerState<NoticeDebugPanel> {
  bool _failLoad = false;
  bool _failSave = false;
  bool _delayLoad = false;
  bool _emptyLoad = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(noticeListControllerProvider, (previous, next) {
      if (previous?.valueOrNull?.isRefreshing == true &&
          next.valueOrNull?.isRefreshing != true) {
        final controls = ref.read(noticeDebugControlsProvider);
        controls.failNextLoad = false;
        controls.delayNextLoad = null;
        controls.emptyNextLoad = false;
        if (mounted) {
          setState(() {
            _failLoad = false;
            _delayLoad = false;
            _emptyLoad = false;
          });
        }
      }
      if (previous?.valueOrNull?.isSaving == true &&
          next.valueOrNull?.isSaving != true) {
        final controls = ref.read(noticeDebugControlsProvider);
        controls.failNextSave = false;
        if (mounted) setState(() => _failSave = false);
      }
    });
    final controls = ref.read(noticeDebugControlsProvider);
    final asyncState = ref.watch(noticeListControllerProvider);
    final state = asyncState.valueOrNull;
    final busy =
        asyncState.isLoading ||
        state?.isRefreshing == true ||
        state?.isSaving == true;

    return Card(
      child: ExpansionTile(
        key: const ValueKey('notice-debug-panel'),
        leading: const Icon(Icons.bug_report_outlined),
        title: Text(context.tr('debug.title')),
        subtitle: Text(context.tr('debug.hint')),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          SwitchListTile.adaptive(
            key: const ValueKey('debug-fail-load'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('debug.failLoad')),
            value: _failLoad,
            onChanged: busy
                ? null
                : (value) => setState(() {
                    _failLoad = value;
                    controls.failNextLoad = value;
                  }),
          ),
          SwitchListTile.adaptive(
            key: const ValueKey('debug-fail-save'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('debug.failSave')),
            value: _failSave,
            onChanged: busy
                ? null
                : (value) => setState(() {
                    _failSave = value;
                    controls.failNextSave = value;
                  }),
          ),
          SwitchListTile.adaptive(
            key: const ValueKey('debug-delay-load'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('debug.delayLoad')),
            value: _delayLoad,
            onChanged: busy
                ? null
                : (value) => setState(() {
                    _delayLoad = value;
                    controls.delayNextLoad = value
                        ? const Duration(seconds: 5)
                        : null;
                  }),
          ),
          SwitchListTile.adaptive(
            key: const ValueKey('debug-empty-load'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('debug.emptyLoad')),
            value: _emptyLoad,
            onChanged: busy
                ? null
                : (value) => setState(() {
                    _emptyLoad = value;
                    controls.emptyNextLoad = value;
                  }),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              key: const ValueKey('debug-run-load'),
              onPressed: busy
                  ? null
                  : () async {
                      await ref
                          .read(noticeListControllerProvider.notifier)
                          .refresh();
                      if (!mounted) return;
                      setState(() {
                        _failLoad = false;
                        _delayLoad = false;
                        _emptyLoad = false;
                      });
                    },
              icon: const Icon(Icons.play_arrow),
              label: Text(context.tr('debug.runLoad')),
            ),
          ),
        ],
      ),
    );
  }
}
