import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/map_location.dart';
import '../services/cadastral_service.dart';
import '../services/owner_lookup_service.dart';
import '../services/si_valuation_service.dart';
import '../utils/text_fit.dart';
import 'auction_sheet.dart';
import 'owner_list.dart';
import 'parcel_info_widgets.dart';

/// Helper class for map-related dialogs
class MapDialogs {
  MapDialogs._(); // Private constructor - static methods only

  /// Show dialog to confirm location deletion
  /// Returns true if confirmed, false if cancelled
  static Future<bool> showDeleteLocationDialog({
    required BuildContext context,
    required MapLocation location,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.mapwDeleteLocationTitle),
        content: Text(context.l10n.mapwDeleteLocationSure(location.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  /// Show dialog to edit location name
  /// Returns new name if confirmed, null if cancelled
  static Future<String?> showEditLocationDialog({
    required BuildContext context,
    required MapLocation location,
  }) async {
    final controller = TextEditingController(text: location.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.mapwRenameLocationTitle),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: context.l10n.mapwNameLabel,
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.l10n.commonSave),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty && newName != location.name) {
      return newName;
    }
    return null;
  }

  /// Details of a parcel about to be imported, laid out like the long-press
  /// quick view: one line each for the parcel ([title]), its KO, the area, the owners (tap for all) and,
  /// for Slovenian parcels, the GURS value (tap for the breakdown).
  static Widget importParcelDetails(
    BuildContext context,
    CadastralParcel cadastralParcel, {
    required String title,
    required String koLine,
  }) {
    final ko = cadastralParcel.cadastralMunicipality;
    final owner = OwnerLookupService.instance.lookup(
      ko,
      cadastralParcel.parcelNumber,
    );
    final manyOwners = owner != null && owner.hasDetails;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoLine(context, Icons.terrain, title, bold: true),
        _infoLine(context, Icons.location_city, koLine),
        _infoLine(context, Icons.straighten, cadastralParcel.formattedArea),
        if (owner != null)
          _infoLine(
            context,
            Icons.person,
            ownerSummary(owner.owners),
            onTap: manyOwners
                ? () => OwnersSheet.show(
                    context,
                    owners: owner.owners,
                    info: owner,
                  )
                : null,
          ),
        if (SiValuationService.covers(ko))
          FutureBuilder<ParcelValuation?>(
            future: SiValuationService.instance.lookup(
              ko,
              cadastralParcel.parcelNumber,
            ),
            builder: (context, snapshot) {
              final v = snapshot.data;
              if (v == null || v.isUnvalued) return const SizedBox.shrink();
              return _infoLine(
                context,
                Icons.euro,
                valuationSummary(context, v),
                onTap: () => ParcelValuationCard.show(context, v),
              );
            },
          ),
        if (SiValuationService.covers(ko))
          ParcelAuctionLine(sifko: ko, parcela: cadastralParcel.parcelNumber),
      ],
    );
  }

  /// One quick-view line: an accent icon and the text, with a chevron when
  /// it opens more.
  static Widget _infoLine(
    BuildContext context,
    IconData icon,
    String text, {
    VoidCallback? onTap,
    bool bold = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                maxLines: needsRoomyLayout(context) ? null : 2,
                overflow: needsRoomyLayout(context)
                    ? null
                    : TextOverflow.ellipsis,
                style: bold
                    ? Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)
                    : Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right, size: 20, color: cs.primary),
          ],
        ),
      ),
    );
  }
}
