import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../l10n/l10n_text.dart';
import '../../models/recording.dart';
import '../share_transcript.dart';

class TranscriptCard extends StatefulWidget {
  const TranscriptCard({
    super.key,
    required this.recording,
    required this.onCopy,
    required this.onRetranscribe,
  });

  final Recording? recording;
  final VoidCallback onCopy;

  /// Null disables the button (e.g. while a recording is running).
  final VoidCallback? onRetranscribe;

  @override
  State<TranscriptCard> createState() => _TranscriptCardState();
}

class _TranscriptCardState extends State<TranscriptCard> {
  // Shared by the Scrollbar and the scroll view so the thumb is always
  // visible when the transcript is longer than the box.
  final _scrollController = ScrollController();
  final _textKey = GlobalKey();

  /// What was shown last. [Recording]s are changed in place, so the old
  /// widget can't tell.
  String? _shownId;
  int _shownClips = 0;

  @override
  void initState() {
    super.initState();
    // After a live preview this card is new, but the recording may be a
    // continued one.
    _trackRecording(appended: (widget.recording?.clips.length ?? 0) > 1);
  }

  @override
  void didUpdateWidget(TranscriptCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final recording = widget.recording;
    _trackRecording(
      appended:
          recording != null &&
          recording.id == _shownId &&
          recording.clips.length > _shownClips,
    );
  }

  void _trackRecording({required bool appended}) {
    _shownId = widget.recording?.id;
    _shownClips = widget.recording?.clips.length ?? 0;
    if (appended) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showLastClip());
    }
  }

  /// Scrolls to where the text of a continued recording's last clip starts.
  void _showLastClip() {
    final recording = widget.recording;
    if (!mounted || recording == null || !_scrollController.hasClients) return;
    final added = recording.clips.last.text.trim();
    if (added.isEmpty) return;
    final editable = _findEditable(_textKey.currentContext);
    if (editable == null) return;
    final start = editable.getLocalRectForCaret(
      TextPosition(offset: recording.text.length - added.length),
    );
    _scrollController.animateTo(
      start.top.clamp(0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  static RenderEditable? _findEditable(BuildContext? context) {
    RenderEditable? found;
    void visit(Element element) {
      if (found != null) return;
      if (element is StatefulElement && element.state is EditableTextState) {
        found = (element.state as EditableTextState).renderEditable;
        return;
      }
      element.visitChildren(visit);
    }

    context?.visitChildElements(visit);
    return found;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final recording = widget.recording;

    if (recording == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            l10n.emptyTranscript,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final lang = recording.latestLanguage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.transcriptLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (lang.isNotEmpty)
                  Chip(
                    label: Text(lang.toUpperCase()),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  // Keep text clear of the scrollbar thumb.
                  padding: const EdgeInsets.only(right: 12),
                  child: Semantics(
                    identifier: 'transcript_text',
                    child: SelectableText(
                      key: _textKey,
                      recording.text.isEmpty
                          ? l10n.noTextRecognized
                          : recording.text,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    identifier: 'copy_button',
                    child: FilledButton.icon(
                      onPressed: widget.onCopy,
                      icon: const Icon(Icons.copy_rounded),
                      label: Text(l10n.copy),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  identifier: 'share_button',
                  child: Builder(
                    builder: (buttonContext) => IconButton.filledTonal(
                      onPressed: recording.text.trim().isEmpty
                          ? null
                          : () =>
                                shareTranscript(buttonContext, recording.text),
                      icon: Icon(Icons.adaptive.share),
                      tooltip: l10n.share,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Semantics(
                  identifier: 'retranscribe_button',
                  child: IconButton.filledTonal(
                    onPressed: widget.onRetranscribe,
                    icon: const Icon(Icons.translate_rounded),
                    tooltip: l10n.retranscribe,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
