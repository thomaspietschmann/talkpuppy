import 'package:flutter/material.dart';

import '../l10n/l10n_text.dart';
import '../models/catalog.dart';
import '../models/model_spec.dart';
import '../services/model_manager.dart';
import '../state/controller_scope.dart';

/// Full model management screen: download, delete, and pick the active
/// model. Reached from the home screen's model chip or the "install a
/// model" prompt when none is ready yet.
class ModelsScreen extends StatefulWidget {
  const ModelsScreen({super.key});

  @override
  State<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends State<ModelsScreen> {
  String? _busyId;
  DownloadProgress? _progress;

  Future<void> _download(ModelSpec model) async {
    final scope = ControllerScope.of(context);
    setState(() {
      _busyId = model.id;
      _progress = null;
    });
    try {
      await scope.modelManager.download(
        model,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      final selected = scope.settings.selectedModelId;
      if (selected == null || selected == model.id) {
        scope.settings.selectedModelId = model.id;
        await scope.controller.ensureCurrentModelLoaded();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(downloadErrorText(context.l10n, e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _select(ModelSpec model) async {
    final scope = ControllerScope.of(context);
    scope.settings.selectedModelId = model.id;
    await scope.controller.ensureCurrentModelLoaded();
  }

  Future<void> _delete(ModelSpec model) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteModelTitle),
        content: Text(
          [
            context.l10n.deleteModelBody(
              model.displayName,
              megabytes(model.totalSizeBytes),
            ),
            if (model.replacedBy != null) _retiredNote(context, model),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final scope = ControllerScope.of(context);
    await scope.modelManager.delete(model);
    if (scope.settings.selectedModelId == model.id) {
      scope.settings.selectedModelId = null;
      await scope.controller.ensureCurrentModelLoaded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ControllerScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.modelsTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          scope.modelManager,
          scope.settings,
          scope.controller,
        ]),
        builder: (context, _) {
          return RadioGroup<String>(
            groupValue: scope.settings.selectedModelId,
            onChanged: (id) {
              if (id != null) _select(modelById(id));
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Retired models only show up while they're still installed.
                for (final model in [
                  ...kModelCatalog,
                  ...kRetiredModels.where(
                    (m) => scope.modelManager.downloadedIds.contains(m.id),
                  ),
                ])
                  _ModelRow(
                    model: model,
                    installed: scope.modelManager.downloadedIds.contains(
                      model.id,
                    ),
                    // The upgrade card on the start screen downloads, too.
                    busy:
                        _busyId == model.id ||
                        scope.modelManager.isDownloading(model),
                    progress: _busyId == model.id ? _progress : null,
                    onDownload: () => _download(model),
                    onCancel: () => scope.modelManager.cancelDownload(model),
                    // The loaded model must stay while a recording runs.
                    onDelete: scope.controller.isBusy
                        ? null
                        : () => _delete(model),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _retiredNote(BuildContext context, ModelSpec model) =>
    context.l10n.modelRetiredNote(replacementFor(model).displayName);

class _ModelRow extends StatelessWidget {
  const _ModelRow({
    required this.model,
    required this.installed,
    required this.busy,
    required this.progress,
    required this.onDownload,
    required this.onCancel,
    required this.onDelete,
  });

  final ModelSpec model;
  final bool installed;
  final bool busy;
  final DownloadProgress? progress;
  final VoidCallback onDownload;
  final VoidCallback onCancel;
  /// Null disables deleting (while a recording or transcription runs).
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (installed) Radio<String>(value: model.id),
                Expanded(
                  child: Text(
                    model.displayName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (installed && !busy)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: context.l10n.delete,
                    onPressed: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              model.replacedBy == null
                  ? modelDescription(context.l10n, model)
                  : _retiredNote(context, model),
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.sizeMb(megabytes(model.totalSizeBytes)),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (busy) ...[
              LinearProgressIndicator(value: progress?.fraction),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      progress == null
                          ? context.l10n.preparing
                          : context.l10n.downloadProgress(
                              megabytes(progress!.receivedBytes),
                              megabytes(progress!.totalBytes),
                            ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(onPressed: onCancel, child: Text(context.l10n.cancel)),
                ],
              ),
            ] else if (!installed)
              Semantics(
                identifier: 'model_download_${model.id}',
                child: FilledButton(
                  onPressed: onDownload,
                  child: Text(context.l10n.download),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
