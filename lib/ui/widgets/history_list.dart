import 'package:flutter/material.dart';

import '../../l10n/l10n_text.dart';
import '../../models/recording.dart';
import '../share_transcript.dart';

class HistoryList extends StatefulWidget {
  const HistoryList({
    super.key,
    required this.recordings,
    required this.onTapCopy,
    required this.onDelete,
    required this.onRetranscribe,
    this.editable = true,
  });

  final List<Recording> recordings;

  /// When false (recording/transcribing in progress), swipe-to-delete and
  /// the long-press actions are disabled; copying still works.
  final bool editable;
  final void Function(Recording) onTapCopy;
  final void Function(Recording) onDelete;
  final void Function(Recording) onRetranscribe;

  @override
  State<HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<HistoryList> {
  /// Recordings shown with their full text instead of a one-line preview.
  final _expandedIds = <String>{};

  void _toggle(Recording recording) {
    setState(() {
      if (!_expandedIds.remove(recording.id)) _expandedIds.add(recording.id);
    });
  }

  String _dayLabel(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(date.year, date.month, date.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return context.l10n.today;
    if (diff == 1) return context.l10n.yesterday;
    return MaterialLocalizations.of(context).formatShortDate(date);
  }

  String _timeLabel(BuildContext context, DateTime date) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(date),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recordings = widget.recordings;
    final editable = widget.editable;
    if (recordings.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final children = <Widget>[];
    String? lastGroup;

    for (final recording in recordings) {
      final group = _dayLabel(context, recording.updatedAt);
      if (group != lastGroup) {
        if (lastGroup != null) children.add(const SizedBox(height: 8));
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
            child: Text(
              group,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
        lastGroup = group;
      }

      final preview = recording.text.replaceAll('\n', ' ').trim();
      final expandable = preview.isNotEmpty;
      final expanded = expandable && _expandedIds.contains(recording.id);

      children.add(
        Semantics(
          identifier: 'history_item_${recording.id}',
          expanded: expandable ? expanded : null,
          child: Dismissible(
            key: ValueKey(recording.id),
            direction: editable
                ? DismissDirection.endToStart
                : DismissDirection.none,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.delete_outline,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
            onDismissed: (_) => widget.onDelete(recording),
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                onTap: expandable ? () => _toggle(recording) : null,
                onLongPress: editable
                    ? () => _showActions(context, recording)
                    : null,
                title: Text(
                  !expandable
                      ? context.l10n.noTextRecognized
                      : expanded
                      ? recording.text.trim()
                      : preview,
                  maxLines: expanded ? null : 1,
                  overflow: expanded ? null : TextOverflow.ellipsis,
                ),
                subtitle: Row(
                  children: [
                    Text(_timeLabel(context, recording.updatedAt)),
                    if (expandable)
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        size: 20,
                      ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (preview.isNotEmpty)
                      Builder(
                        builder: (buttonContext) => IconButton(
                          icon: Icon(Icons.adaptive.share),
                          tooltip: context.l10n.share,
                          onPressed: () =>
                              shareTranscript(buttonContext, recording.text),
                        ),
                      ),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded),
                      tooltip: context.l10n.copy,
                      onPressed: () => widget.onTapCopy(recording),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  void _showActions(BuildContext context, Recording recording) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: Text(context.l10n.retranscribe),
              onTap: () {
                Navigator.pop(sheetContext);
                widget.onRetranscribe(recording);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(context.l10n.delete),
              onTap: () {
                Navigator.pop(sheetContext);
                widget.onDelete(recording);
              },
            ),
          ],
        ),
      ),
    );
  }
}
