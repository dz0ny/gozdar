import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'sheet_parts.dart';

/// What the owner picked after marking trees.
enum SecnjaFinishChoice { share, openParcel }

/// Shown on Končaj when trees were marked on a parcel: the forester is still
/// standing there, so it offers to send the list to the logger right away.
class SecnjaFinishSheet extends StatelessWidget {
  final int marked;
  final String parcelLabel;

  const SecnjaFinishSheet({
    super.key,
    required this.marked,
    required this.parcelLabel,
  });

  /// Returns null when the owner leaves it for later.
  static Future<SecnjaFinishChoice?> show(
    BuildContext context, {
    required int marked,
    required String parcelLabel,
  }) => showModalBottomSheet<SecnjaFinishChoice>(
    context: context,
    useRootNavigator: true,
    builder: (context) =>
        SecnjaFinishSheet(marked: marked, parcelLabel: parcelLabel),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            Row(
              children: [
                const Icon(Icons.carpenter, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.secnjaMarkedSnack(marked),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.secnjaFinishHint(parcelLabel),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(SecnjaFinishChoice.share),
              style: FilledButton.styleFrom(backgroundColor: Colors.deepOrange),
              icon: const Icon(Icons.ios_share),
              label: Text(l10n.secnjaShareAction),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pop(SecnjaFinishChoice.openParcel),
              child: Text(l10n.secnjaOpenParcel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.secnjaLater),
            ),
          ],
        ),
      ),
    );
  }
}
