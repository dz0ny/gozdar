import 'package:material_ui/material_ui.dart';

import '../models/cut_entry.dart';
import '../models/parcel.dart';
import '../l10n/l10n.dart';
import '../utils/external_url.dart';
import '../utils/formats.dart';

/// Wood tracking card showing allowance, cut amount, progress, and action buttons
class ParcelWoodTrackingCard extends StatelessWidget {
  final Parcel parcel;
  final VoidCallback onEditAllowance;
  final VoidCallback onResetCut;
  final VoidCallback onResetTrees;
  final VoidCallback onLogWoodCut;

  /// Posekano history, newest first.
  final List<CutEntry> history;

  /// Opens an entry to change or delete it.
  final ValueChanged<CutEntry>? onEditEntry;

  /// ZGS report for this parcel (growing stock and allowed cut by the
  /// forest plan). Null hides the link, e.g. for Croatian parcels.
  final Uri? zgsReportUrl;

  const ParcelWoodTrackingCard({
    super.key,
    required this.parcel,
    required this.onEditAllowance,
    required this.onResetCut,
    required this.onResetTrees,
    required this.onLogWoodCut,
    this.history = const [],
    this.onEditEntry,
    this.zgsReportUrl,
  });

  /// "1,25 m³ · 3 drevesa", leaving out what is zero.
  String _summary(BuildContext context, CutEntry e) => [
    if (e.volume > 0) Fmt.m3(e.volume),
    if (e.trees > 0) context.l10n.secnjaMarkedCount(e.trees),
  ].join(' · ');

  Widget _history(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Theme(
      // No divider lines around the tile; the card has its own.
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        leading: Icon(Icons.history, color: muted),
        title: Text(
          context.l10n.cutHistoryTitle(history.length),
          style: theme.textTheme.titleSmall,
        ),
        children: [
          for (final e in history)
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(left: 40),
              title: Text(
                '+ ${_summary(context, e)}',
                style: theme.textTheme.bodyLarge,
              ),
              subtitle: Text(
                [Fmt.date(e.createdAt), ?e.note].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              trailing: onEditEntry == null
                  ? null
                  : Icon(Icons.edit, size: 18, color: muted),
              onTap: onEditEntry == null ? null : () => onEditEntry!(e),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final divider = Divider(color: theme.colorScheme.outlineVariant);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.forest, color: Color(0xFFD4A574)),
                const SizedBox(width: 8),
                Text(
                  context.l10n.parcelWoodTitle,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Allowance
            InkWell(
              onTap: onEditAllowance,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.parcelAllowanceTitle,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: muted),
                          ),
                          Text(
                            parcel.woodAllowance > 0
                                ? Fmt.m3(parcel.woodAllowance)
                                : context.l10n.parcelNotSet,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.edit, color: muted),
                  ],
                ),
              ),
            ),
            if (zgsReportUrl != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => openExternalUrl(zgsReportUrl!),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(context.l10n.parcelZgsReport),
                ),
              ),

            divider,

            // Cut amount with progress
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.parcelCutLabel,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: muted),
                      ),
                      Text(
                        Fmt.m3(parcel.woodCut),
                        // Neutral at zero; colour only once something is cut.
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: parcel.woodCut > 0 ? Colors.orange[700] : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (parcel.woodCut > 0)
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: context.l10n.parcelReset,
                    onPressed: onResetCut,
                  ),
              ],
            ),

            // Progress bar if allowance is set
            if (parcel.woodAllowance > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: parcel.woodUsedPercent / 100,
                  minHeight: 12,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    parcel.woodUsedPercent >= 100
                        ? Colors.red
                        : parcel.woodUsedPercent >= 80
                        ? Colors.orange
                        : Colors.green,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.parcelWoodUsed(
                      Fmt.num(parcel.woodUsedPercent, 0),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    context.l10n.parcelCutRemaining(
                      Fmt.num(parcel.woodRemaining, 2),
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.green[300],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],

            divider,

            // Trees cut
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.parcelTreesCutLabel,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: muted),
                      ),
                      Text(
                        '${parcel.treesCut}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: parcel.treesCut > 0 ? Colors.green[300] : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (parcel.treesCut > 0)
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: context.l10n.parcelReset,
                    onPressed: onResetTrees,
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // One button: the dialog takes m³ and trees together.
            // Tonal, so the page has one filled primary (Navigiraj).
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: onLogWoodCut,
                icon: const Icon(Icons.add),
                label: Text(context.l10n.parcelLogCutButton),
              ),
            ),
            if (history.isNotEmpty) ...[
              const SizedBox(height: 8),
              _history(context),
            ],
          ],
        ),
      ),
    );
  }
}
