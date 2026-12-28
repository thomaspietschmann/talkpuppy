import 'package:flutter/material.dart';

import '../../l10n/l10n_text.dart';
import '../../models/catalog.dart';
import '../../state/app_error.dart';
import '../../state/controller_scope.dart';

/// Tells users of a retired model that there is a replacement, and lets them
/// download it when it suits them. Takes no space when there is nothing to
/// offer.
class ModelUpgradeCard extends StatelessWidget {
  const ModelUpgradeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final upgrades = ControllerScope.of(context).modelUpgrades;
    return ListenableBuilder(
      listenable: upgrades,
      builder: (context, _) {
        final old = upgrades.retired;
        if (!upgrades.visible || old == null) return const SizedBox.shrink();
        final replacement = replacementFor(old);
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final textStyle = TextStyle(color: scheme.onSecondaryContainer);
        final progress = upgrades.progress;
        final error = upgrades.error;

        return Semantics(
          identifier: 'model_upgrade_card',
          child: Card(
            color: scheme.secondaryContainer,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.modelUpgradeTitle,
                    style: theme.textTheme.titleMedium?.merge(textStyle),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.modelUpgradeBody(
                      replacement.displayName,
                      old.displayName,
                      megabytes(replacement.totalSizeBytes),
                    ),
                    style: textStyle,
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error is AppError
                          ? appErrorText(l10n, error)
                          : downloadErrorText(l10n, error),
                      style: TextStyle(color: scheme.error),
                    ),
                  ],
                  if (upgrades.isBusy) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: progress?.fraction),
                    const SizedBox(height: 8),
                    Text(
                      progress == null
                          ? l10n.preparing
                          : l10n.downloadProgress(
                              megabytes(progress.receivedBytes),
                              megabytes(progress.totalBytes),
                            ),
                      style: theme.textTheme.bodySmall?.merge(textStyle),
                    ),
                  ],
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    children: upgrades.isBusy
                        ? [
                            if (upgrades.canCancel)
                              TextButton(
                                onPressed: upgrades.cancel,
                                child: Text(l10n.cancel),
                              ),
                          ]
                        : [
                            TextButton(
                              onPressed: upgrades.dismiss,
                              child: Text(l10n.later),
                            ),
                            FilledButton(
                              onPressed: upgrades.start,
                              child: Text(l10n.download),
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
