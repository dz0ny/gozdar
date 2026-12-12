import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/map_mode.dart';

/// Icon and name of a [MapMode] on screen.
extension MapModeUi on MapMode {
  IconData get icon => switch (this) {
    MapMode.pregled => Icons.map_outlined,
    MapMode.parcele => Icons.grid_on,
    MapMode.teren => Icons.terrain,
    MapMode.varstvo => Icons.shield_outlined,
  };

  /// What the mode shows, in a few words.
  String description(AppLocalizations l10n) => switch (this) {
    MapMode.pregled => l10n.mapModeDescPregled,
    MapMode.parcele => l10n.mapModeDescParcele,
    MapMode.teren => l10n.mapModeDescTeren,
    MapMode.varstvo => l10n.mapModeDescVarstvo,
  };

  String label(AppLocalizations l10n) => switch (this) {
    MapMode.pregled => l10n.mapModePregled,
    MapMode.parcele => l10n.mapModeParcele,
    MapMode.teren => l10n.mapModeTeren,
    MapMode.varstvo => l10n.mapModeVarstvo,
  };
}
