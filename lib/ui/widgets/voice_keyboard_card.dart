import 'package:flutter/material.dart';

import '../../l10n/l10n_text.dart';
import '../../services/overlay_setup_service.dart';
import '../../services/settings_service.dart';

/// Android: points out that Talkpuppy can be a voice keyboard, which is
/// turned on in the system settings. Takes no space once it is on, or after
/// "Later"; the row in the settings remains.
class VoiceKeyboardCard extends StatefulWidget {
  const VoiceKeyboardCard({
    super.key,
    required this.settings,
    this.isEnabled = OverlaySetupService.isImeEnabled,
    this.openSettings = OverlaySetupService.openImeSettings,
    this.supported,
  });

  final SettingsService settings;

  /// The Android side; replaced in tests.
  final Future<bool> Function() isEnabled;
  final Future<void> Function() openSettings;
  final bool? supported;

  @override
  State<VoiceKeyboardCard> createState() => _VoiceKeyboardCardState();
}

class _VoiceKeyboardCardState extends State<VoiceKeyboardCard> {
  late final AppLifecycleListener _lifecycle;

  /// Null until asked, so the card doesn't flash up for those who have it on.
  bool? _enabled;

  bool get _supported => widget.supported ?? OverlaySetupService.isSupported;

  @override
  void initState() {
    super.initState();
    // Turned on in the system settings, so look again on the way back.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!_supported) return;
    final enabled = await widget.isEnabled();
    if (mounted) setState(() => _enabled = enabled);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        if (_enabled != false || widget.settings.voiceKeyboardHintDismissed) {
          return const SizedBox.shrink();
        }
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final textStyle = TextStyle(color: scheme.onSecondaryContainer);

        return Semantics(
          identifier: 'voice_keyboard_card',
          child: Card(
            color: scheme.secondaryContainer,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.voiceKeyboardHintTitle,
                    style: theme.textTheme.titleMedium?.merge(textStyle),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.voiceKeyboardHintBody, style: textStyle),
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () =>
                            widget.settings.voiceKeyboardHintDismissed = true,
                        child: Text(l10n.later),
                      ),
                      FilledButton(
                        onPressed: widget.openSettings,
                        child: Text(l10n.voiceKeyboardTurnOn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
