import 'package:flutter/rendering.dart' show RenderSliverList;
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/log_batch.dart';
import '../models/log_entry.dart';
import '../providers/logs_provider.dart';
import '../router/app_router.dart';
import '../router/route_names.dart';
import 'batch_detail_screen.dart';
import '../services/species_service.dart';
import '../theme/motion.dart';
import '../utils/text_fit.dart';
import '../utils/formats.dart';
import '../utils/haptics.dart';
import '../widgets/log_card.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/inline_add_log.dart';
import '../widgets/conversion_settings_sheet.dart';
import '../widgets/save_batch_sheet.dart';
import '../widgets/saved_batches_sheet.dart';
import '../widgets/species_management_sheet.dart';

class LogsTab extends ConsumerStatefulWidget {
  const LogsTab({super.key});

  @override
  ConsumerState<LogsTab> createState() => _LogsTabState();
}

class _LogsTabState extends ConsumerState<LogsTab> {
  int? _shownLastId;

  /// PRM preset matching a species, so picking "Bukev" also selects the
  /// beech/oak factor. Only presets; a custom factor is left alone.
  static const Map<String, double> _speciesPrm = {
    'bukev': 0.67,
    'bukva': 0.67,
    'hrast': 0.67,
    'smreka': 0.57,
    'jelka': 0.57,
    'jela': 0.57,
  };
  static const List<double> _prmPresets = [0.65, 0.67, 0.57, 0.60];

  /// Small picker for the species newly added logs get. Opened from the
  /// species chip in the total card; conversion factors stay in their own
  /// sheet (tap the rest of the card).
  Future<void> _showSpeciesPicker(BuildContext context) async {
    final provider = ref.read(logsNotifierProvider.notifier);
    final species = await SpeciesService().getSpecies();
    if (!context.mounted) return;
    final current = species.contains(provider.currentSpecies)
        ? provider.currentSpecies
        : null;

    void select(BuildContext sheetContext, String? value) {
      provider.setCurrentSpecies(value);
      final prm = value == null ? null : _speciesPrm[value.toLowerCase()];
      final factors = provider.conversionFactors;
      if (prm != null && _prmPresets.contains(factors.prm)) {
        provider.setConversionFactors(prm, factors.nm);
      }
      Navigator.pop(sheetContext);
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(
                  sheetContext.l10n.logsSpeciesLabel,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                subtitle: Text(sheetContext.l10n.logsConvSpeciesHint),
              ),
              RadioGroup<String?>(
                groupValue: current,
                onChanged: (value) => select(sheetContext, value),
                child: Column(
                  children: [
                    ...species.map(
                      (s) => RadioListTile<String?>(
                        value: s,
                        title: Text(s),
                        secondary: Icon(Icons.forest, color: Colors.green[600]),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(sheetContext.l10n.logsMenuManageSpecies),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showSpeciesManagement(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showConversionDialog(BuildContext context) async {
    final provider = ref.read(logsNotifierProvider.notifier);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: false,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          // ListTiles paint their background and ink on the nearest
          // Material; this one sits above the sheet's colour.
          type: MaterialType.transparency,
          child: ConversionSettingsSheet(
            totalVolume: provider.totalVolume,
            prmFactor: provider.conversionFactors.prm,
            nmFactor: provider.conversionFactors.nm,
            onChanged: (prm, nm) {
              provider.setConversionFactors(prm, nm);
            },
          ),
        ),
      ),
    );
  }

  /// Inline quick-add bar pinned under the list (no popup).
  Widget _buildInlineAdd(BuildContext context) {
    final provider = ref.read(logsNotifierProvider.notifier);
    return InlineAddLog(
      species: provider.currentSpecies,
      onAdd: (entry) async {
        final added = await provider.addLogEntry(entry);
        if (added) Haptics.confirm();
        return added;
      },
    );
  }

  void _editLogEntry(BuildContext context, LogEntry entry) {
    final provider = ref.read(logsNotifierProvider.notifier);

    context.push(
      AppRoutes.logEdit(entry.id),
      extra: LogEntryFormParams(
        logEntry: entry,
        onSave: (result) async {
          final success = await provider.updateLogEntry(result);
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.logsEntryUpdated)),
            );
          } else if (!success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  context.l10n.logsErrorWithDetail('${provider.error}'),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _deleteLogEntry(BuildContext context, LogEntry entry) async {
    final provider = ref.read(logsNotifierProvider.notifier);
    Haptics.remove();
    final success = await provider.deleteLogEntry(entry);

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.logsEntryDeleted),
          action: SnackBarAction(
            label: context.l10n.logsUndo,
            onPressed: () async {
              await provider.restoreLogEntry(entry);
            },
          ),
        ),
      );
    } else if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.logsErrorWithDetail('${provider.error}')),
        ),
      );
    }
  }

  Future<void> _showExportMenu(BuildContext context) async {
    final provider = ref.read(logsNotifierProvider.notifier);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.logsExportTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: Text(context.l10n.logsExportExcel),
              onTap: () => Navigator.of(context).pop('excel'),
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: Text(context.l10n.logsExportJson),
              onTap: () => Navigator.of(context).pop('json'),
            ),
          ],
        ),
      ),
    );

    if (result != null && context.mounted) {
      bool success;
      if (result == 'excel') {
        success = await provider.exportToExcel();
      } else {
        success = await provider.exportToJson();
      }

      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.logsExportSuccess)),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.l10n.logsErrorWithDetail('${provider.error}'),
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteAllLogs(BuildContext context) async {
    final provider = ref.read(logsNotifierProvider.notifier);

    if (!provider.hasEntries) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.logsNoEntriesToDelete)),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.logsDeleteAllTitle),
        content: Text(
          context.l10n.logsDeleteAllConfirm(
            provider.entryCount,
            Fmt.num(provider.totalVolume, 2),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(context.l10n.logsMenuDeleteAll),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success = await provider.deleteAllLogEntries();
      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.logsAllEntriesRemoved)),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.l10n.logsErrorWithDetail('${provider.error}'),
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _saveBatch(BuildContext context) async {
    final provider = ref.read(logsNotifierProvider.notifier);

    if (!provider.hasEntries) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.logsNoEntriesToSave)));
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SaveBatchSheet(
        totalVolume: provider.totalVolume,
        logCount: provider.entryCount,
        onSave: (batch) async {
          final success = await provider.saveBatch(batch);
          if (context.mounted) {
            if (success) {
              // Say where the logs went and offer to open the new batch
              // (batches load newest first; the highest id is the new one).
              final batches = provider.batches;
              final LogBatch? saved = batches.isEmpty
                  ? null
                  : batches.reduce((a, b) => a.id >= b.id ? a : b);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    context.l10n.logsSavedToBatch(
                      batch.name ?? context.l10n.batchDefaultTitle,
                    ),
                  ),
                  duration: const Duration(seconds: 6),
                  action: SnackBarAction(
                    label: context.l10n.logsOpenAction,
                    onPressed: () {
                      if (!context.mounted) return;
                      if (saved == null) {
                        SavedBatchesSheet.show(context);
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BatchDetailScreen(batch: saved),
                          ),
                        );
                      }
                    },
                  ),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.logsSaveError)),
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _showSavedBatches(BuildContext context) async {
    await SavedBatchesSheet.show(context);
  }

  Future<void> _showSpeciesManagement(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const SpeciesManagementSheet(),
    );
    // The selected species may have been removed or the list was empty.
    if (context.mounted) {
      await ref.read(logsNotifierProvider.notifier).ensureValidSpecies();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.logsHeaderTitle),
        actions: [
          Consumer(
            builder: (context, ref, _) => IconButton(
              icon: const Icon(Icons.save),
              tooltip: context.l10n.commonSave,
              onPressed:
                  ref.watch(logsNotifierProvider.select((s) => s.hasEntries))
                  ? () => _saveBatch(context)
                  : null,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.folder),
            tooltip: context.l10n.logsSavedTooltip,
            onPressed: () => _showSavedBatches(context),
          ),
          PopupMenuButton<String>(
            tooltip: context.l10n.logsMoreOptionsTooltip,
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'export') {
                _showExportMenu(context);
              } else if (value == 'delete_all') {
                _deleteAllLogs(context);
              } else if (value == 'manage_species') {
                _showSpeciesManagement(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'manage_species',
                child: Row(
                  children: [
                    const Icon(Icons.forest, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(context.l10n.logsMenuManageSpecies),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    const Icon(Icons.file_download),
                    const SizedBox(width: 8),
                    Text(context.l10n.logsMenuExport),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete_all',
                child: Row(
                  children: [
                    const Icon(Icons.delete_forever, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(context.l10n.logsMenuDeleteAll),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, _) {
          final provider = ref.watch(logsNotifierProvider);
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // A slow reload can replace the list with the loading indicator.
          final added = provider.lastAddedId != _shownLastId;
          _shownLastId = provider.lastAddedId;
          final roomy = needsRoomyLayout(context);
          final totals = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedNumber(
                value: provider.totalVolume,
                format: Fmt.m3,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green[400],
                ),
              ),
              const SizedBox(height: 4),
              // PRM and NM follow the m³ total, so one
              // number drives both.
              AnimatedNumber(
                value: provider.totalVolume,
                format: (m3) {
                  final f = provider.conversionFactors;
                  return '${Fmt.num(f.toPrm(m3), 2)} PRM  •  '
                      '${Fmt.num(f.toNm(m3), 2)} NM';
                },
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: Colors.grey[400]),
              ),
            ],
          );
          final species = Column(
            crossAxisAlignment: roomy
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: [
              Text(
                context.l10n.logsCountLogs(provider.entryCount),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: Colors.grey[400]),
              ),
              const SizedBox(height: 4),
              // Species for new logs: a chip with a caret so it
              // reads as a picker, not as status.
              Material(
                color: Colors.transparent,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _showSpeciesPicker(context),
                  child: Tooltip(
                    message: context.l10n.logsSpeciesLabel,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.forest,
                            size: 18,
                            color: Colors.green[400],
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              provider.currentSpecies ??
                                  context.l10n.logsSpeciesLabel,
                              maxLines: roomy ? null : 1,
                              overflow: roomy ? null : TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
          // Volume summary card
          final summary = Card(
            margin: const EdgeInsets.all(12),
            child: InkWell(
              onTap: () => _showConversionDialog(context),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: roomy
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [totals, const SizedBox(height: 8), species],
                      )
                    : Row(
                        children: [
                          totals,
                          const SizedBox(width: 12),
                          Expanded(child: species),
                        ],
                      ),
              ),
            ),
          );
          final list = provider.logEntries.isEmpty
              ? _buildEmptyState(context, header: roomy ? summary : null)
              : _LogsList(
                  header: roomy ? summary : null,
                  entries: provider.logEntries,
                  lastAddedId: provider.lastAddedId,
                  added: added,
                  onTap: (entry) => _editLogEntry(context, entry),
                  onDismissed: (entry) => _deleteLogEntry(context, entry),
                );
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(logsNotifierProvider.notifier).loadLogEntries(),
            child: roomy
                // Enlarged text: the summary scrolls with the logs, and the
                // quick-add bar scrolls when it would push them out. With the
                // keyboard open it may take all the height.
                ? LayoutBuilder(
                    builder: (context, constraints) => Column(
                      children: [
                        Expanded(child: list),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight < 400
                                ? constraints.maxHeight
                                : constraints.maxHeight * 0.6,
                          ),
                          child: SingleChildScrollView(
                            child: _buildInlineAdd(context),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      summary,
                      Expanded(child: list),
                      // Quick-add bar (always visible, no popup)
                      _buildInlineAdd(context),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, {Widget? header}) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          ?header,
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.forest_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.logsEmptyTitle,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: Colors.grey[400]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.logsEmptyHint,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The working list of logs, grouped by species once there are two or more.
///
/// After a log is added it scrolls to that log and marks it, since the list
/// is newest-first (or grouped) while the add bar sits at the bottom.
class _LogsList extends StatefulWidget {
  /// Scrolls away above the logs.
  final Widget? header;

  final List<LogEntry> entries;
  final int? lastAddedId;
  final bool added;
  final void Function(LogEntry entry) onTap;
  final void Function(LogEntry entry) onDismissed;

  const _LogsList({
    this.header,
    required this.entries,
    required this.lastAddedId,
    required this.added,
    required this.onTap,
    required this.onDismissed,
  });

  @override
  State<_LogsList> createState() => _LogsListState();
}

class _LogsListState extends State<_LogsList> {
  final _lastAddedKey = GlobalKey();

  final _listKey = GlobalKey();
  final _scroll = ScrollController();
  final _indices = <int, int>{};
  int? _enteringId;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.added) _showAdded();
  }

  @override
  void didUpdateWidget(covariant _LogsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lastAddedId != oldWidget.lastAddedId) _showAdded();
  }

  void _showAdded() {
    final id = _enteringId = widget.lastAddedId;
    if (id == null) return;

    // A few corrections reach any row; the limit stops an estimate that
    // never settles from jumping on every frame.
    var jumps = 0;
    void reveal(Duration _) {
      if (!mounted || _enteringId != id || !_scroll.hasClients) return;
      final index = _indices[id];
      if (index == null) return;
      final target = _lastAddedKey.currentContext;
      if (target != null && target.mounted) {
        _enteringId = null;
        Scrollable.ensureVisible(
          target,
          duration: Motion.of(target, Motion.medium),
          curve: Motion.emphasized,
          alignment: 0.5,
        );
        return;
      }

      // Estimate from the laid-out rows. Correct after layout if headers or
      // text scaling made the estimate miss the viewport.
      final list =
          _listKey.currentContext!.findRenderObject() as RenderSliverList;
      final first = list.firstChild;
      final last = list.lastChild;
      if (first == null || last == null) return;
      final start = list.childScrollOffset(first)!;
      final end = list.childScrollOffset(last)! + last.size.height;
      final height =
          (end - start) / (list.indexOf(last) - list.indexOf(first) + 1);
      final pos = _scroll.position;
      final offset =
          list.constraints.precedingScrollExtent +
          start +
          (index - list.indexOf(first) + 0.5) * height -
          pos.viewportDimension / 2;
      final next = offset.clamp(0.0, pos.maxScrollExtent).toDouble();
      if (next == pos.pixels || ++jumps > 5) return;
      _scroll.jumpTo(next);
      WidgetsBinding.instance.addPostFrameCallback(reveal);
    }

    WidgetsBinding.instance.addPostFrameCallback(reveal);
  }

  Widget _card(LogEntry entry) {
    final isLast = entry.id == widget.lastAddedId;
    return RowEntrance(
      key: ValueKey(entry.id),
      animate: entry.id == _enteringId,
      child: LogCard(
        key: isLast ? _lastAddedKey : null,
        logEntry: entry,
        highlighted: isLast,
        onTap: () => widget.onTap(entry),
        onDismissed: () => widget.onDismissed(entry),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unknownSpecies = context.l10n.logsUnknownSpecies;
    final groupedLogs = <String, List<LogEntry>>{};
    for (final entry in widget.entries) {
      groupedLogs
          .putIfAbsent(entry.species ?? unknownSpecies, () => [])
          .add(entry);
    }

    final rows = <Object>[];
    _indices.clear();
    void addEntries(List<LogEntry> entries) {
      for (final entry in entries) {
        _indices[entry.id] = rows.length;
        rows.add(entry);
      }
    }

    if (groupedLogs.length <= 1) {
      addEntries(widget.entries);
    } else {
      // Species alphabetically, "Neznana vrsta" last.
      final sortedSpecies = groupedLogs.keys.toList()
        ..sort((a, b) {
          if (a == unknownSpecies) return 1;
          if (b == unknownSpecies) return -1;
          return a.compareTo(b);
        });
      for (final species in sortedSpecies) {
        final entries = groupedLogs[species]!;
        final totalVolume = entries.fold<double>(
          0,
          (sum, entry) => sum + entry.volume,
        );
        rows.add((species, entries.length, totalVolume));
        addEntries(entries);
      }
    }

    return CustomScrollView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (widget.header case final header?) SliverToBoxAdapter(child: header),
        SliverList.builder(
          key: _listKey,
          itemCount: rows.length,
          findChildIndexCallback: (key) =>
              key is ValueKey<int> ? _indices[key.value] : null,
          itemBuilder: (context, index) {
            final row = rows[index];
            if (row is LogEntry) return _card(row);
            final (species, count, totalVolume) = row as (String, int, double);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Row(
                children: [
                  Icon(Icons.forest, size: 20, color: Colors.green[400]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          species,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        Text(
                          context.l10n.logsGroupSummary(
                            count,
                            Fmt.num(totalVolume, 2),
                          ),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
