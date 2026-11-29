import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/cut_entry.dart';
import '../utils/decimal_input.dart';
import '../utils/formats.dart';

/// What the owner did in [CutEntryDialog].
sealed class CutEntryResult {
  const CutEntryResult();
}

class CutEntrySaved extends CutEntryResult {
  final CutEntry entry;
  const CutEntrySaved(this.entry);
}

class CutEntryDeleted extends CutEntryResult {
  const CutEntryDeleted();
}

/// Adds or edits one Posekano entry: the day, m³ and trees. Editing also
/// offers Izbriši.
class CutEntryDialog extends StatefulWidget {
  final CutEntry initial;
  final bool isEdit;

  /// Puts the cursor in the trees field instead of m³.
  final bool focusTrees;

  const CutEntryDialog({
    super.key,
    required this.initial,
    this.isEdit = false,
    this.focusTrees = false,
  });

  static Future<CutEntryResult?> show(
    BuildContext context, {
    required CutEntry initial,
    bool isEdit = false,
    bool focusTrees = false,
  }) => showDialog<CutEntryResult>(
    context: context,
    builder: (_) => CutEntryDialog(
      initial: initial,
      isEdit: isEdit,
      focusTrees: focusTrees,
    ),
  );

  @override
  State<CutEntryDialog> createState() => _CutEntryDialogState();
}

class _CutEntryDialogState extends State<CutEntryDialog> {
  late final _volume = TextEditingController(
    text: widget.initial.volume > 0 ? Fmt.num(widget.initial.volume, 2) : '',
  );
  late final _trees = TextEditingController(
    text: widget.initial.trees > 0 ? '${widget.initial.trees}' : '',
  );
  late DateTime _date = widget.initial.createdAt;
  String? _error;

  @override
  void dispose() {
    _volume.dispose();
    _trees.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    // Keep the time of day so entries of one day stay in order.
    setState(
      () => _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
      ),
    );
  }

  void _save() {
    final volume = _volume.text.trim().isEmpty
        ? 0.0
        : parseDecimal(_volume.text);
    final trees = _trees.text.trim().isEmpty ? 0 : int.tryParse(_trees.text);
    if (volume == null || volume < 0 || trees == null || trees < 0) {
      setState(() => _error = context.l10n.parcelCutInvalidAmount);
      return;
    }
    if (volume == 0 && trees == 0) {
      setState(() => _error = context.l10n.cutEntryEmpty);
      return;
    }
    Navigator.of(context).pop(
      CutEntrySaved(
        widget.initial.copyWith(createdAt: _date, volume: volume, trees: trees),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.isEdit ? l10n.cutEntryEditTitle : l10n.parcelLogCutTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event),
            label: Text(Fmt.date(_date)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _volume,
            autofocus: !widget.focusTrees,
            decoration: InputDecoration(
              labelText: l10n.cutEntryVolumeLabel,
              border: const OutlineInputBorder(),
              suffixText: 'm³',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [DecimalTextInputFormatter()],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _trees,
            autofocus: widget.focusTrees,
            decoration: InputDecoration(
              labelText: l10n.parcelTreesCountLabel,
              border: const OutlineInputBorder(),
              suffixText: l10n.parcelTreesUnit,
            ),
            keyboardType: TextInputType.number,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        if (widget.isEdit)
          TextButton(
            onPressed: () => Navigator.of(context).pop(const CutEntryDeleted()),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.commonDelete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.isEdit ? l10n.commonSave : l10n.commonAdd),
        ),
      ],
    );
  }
}
