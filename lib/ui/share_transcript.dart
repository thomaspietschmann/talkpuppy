import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the system share sheet with [text], so it can be sent straight to
/// a messenger. [context] should belong to the tapped button: iPads (and
/// newer iOS versions) anchor the sheet to it.
Future<void> shareTranscript(BuildContext context, String text) async {
  if (text.trim().isEmpty) return;
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      sharePositionOrigin: box == null || !box.hasSize
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}
