import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'sheet_parts.dart';

/// Colour of saved-point pins, here and in the saved locations sheet.
const pointPinColor = Color(0xFFD4A574);

/// Panel docked at the bottom of the map while adding one point: aim the
/// crosshair, edit the name, Končaj saves it. Like the sečnja panel, no
/// dialog. Back closes without saving.
class PointPlacingPanel extends StatefulWidget {
  /// Name the point gets unless edited, e.g. "Točka 6".
  final String defaultName;

  /// Saves the point under the crosshair with this name.
  final ValueChanged<String> onSave;
  final VoidCallback onLocate;
  final VoidCallback onCancel;

  const PointPlacingPanel({
    super.key,
    required this.defaultName,
    required this.onSave,
    required this.onLocate,
    required this.onCancel,
  });

  @override
  State<PointPlacingPanel> createState() => _PointPlacingPanelState();
}

class _PointPlacingPanelState extends State<PointPlacingPanel> {
  late final _name = TextEditingController(text: widget.defaultName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final typed = _name.text.trim();
    widget.onSave(typed.isEmpty ? widget.defaultName : typed);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Material(
      elevation: 8,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      color: cs.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          // Stay above the keyboard while the name is edited.
          padding: EdgeInsets.fromLTRB(
            12,
            0,
            12,
            12 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              SheetHeader(
                icon: Icons.location_on,
                color: pointPinColor,
                title: l10n.pointPlaceTitle,
                onBack: widget.onCancel,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _name,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: l10n.pointPlaceName,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              SheetTileRow([
                SheetTile(
                  icon: Icons.my_location,
                  label: l10n.secnjaHere,
                  color: cs.onSurfaceVariant,
                  onTap: widget.onLocate,
                ),
                SheetTile(
                  icon: Icons.check,
                  label: l10n.secnjaFinish,
                  color: Colors.green.shade400,
                  onTap: _save,
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
