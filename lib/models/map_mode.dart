import 'map_layer.dart';

/// Base layer and overlays the map shows in one [MapMode].
typedef ModeLayers = ({MapLayerType base, Set<MapLayerType> overlays});

/// What the map is used for. Each mode offers the layers that fit the job
/// and remembers what the user turned on in it, so switching modes is one
/// tap and switching back restores the previous look.
///
/// Stored by [name]: rename a value only with a migration.
enum MapMode {
  pregled(
    // The country's own orthophoto (HR DOF in Croatia, [defaultsFor]).
    defaultBase: MapLayerType.ortofoto,
    defaultOverlays: {
      MapLayerType.kataster,
      MapLayerType.katasterNazivi,
      MapLayerType.plastnice,
      MapLayerType.glavneCeste,
      MapLayerType.drzavnaMeja,
    },
    bases: [
      MapLayer.ortofoto,
      MapLayer.hrDof2023,
      MapLayer.esriWorldImagery,
      MapLayer.openStreetMap,
      MapLayer.openTopoMap,
    ],
    overlays: [
      MapLayer.kataster,
      MapLayer.katasterNazivi,
      MapLayer.drzavnaMeja,
      MapLayer.plastnice,
      MapLayer.glavneCeste,
      MapLayer.naselja,
      MapLayer.obcine,
      MapLayer.hrKataster,
      MapLayer.hrKatasterNazivi,
    ],
  ),
  parcele(
    defaultBase: MapLayerType.ortofoto,
    // One boundary layer: more of them draw the same lines in other colours.
    defaultOverlays: {
      MapLayerType.kataster,
      MapLayerType.katasterNazivi,
      MapLayerType.drzavnaMeja,
    },
    bases: [
      MapLayer.ortofoto,
      MapLayer.ortofoto2023,
      MapLayer.ortofoto2022,
      MapLayer.esriWorldImagery,
      MapLayer.hrDof2023,
    ],
    overlays: [
      MapLayer.kataster,
      MapLayer.katasterNazivi,
      MapLayer.drzavnaMeja,
      MapLayer.katastrskObcine,
      MapLayer.hisnestevilke,
      MapLayer.hrKatasterNazivi,
      MapLayer.hrKataster,
      MapLayer.hrKatastarskeOpcine,
    ],
  ),
  teren(
    defaultBase: MapLayerType.dtk50,
    defaultOverlays: {
      MapLayerType.kataster,
      MapLayerType.katasterNazivi,
      MapLayerType.plastnice,
      MapLayerType.gozdneCeste,
      MapLayerType.drzavnaMeja,
    },
    bases: [
      MapLayer.dtk50,
      MapLayer.ttn,
      MapLayer.lidar,
      MapLayer.dmr,
      MapLayer.openTopoMap,
      MapLayer.esriTopoMap,
    ],
    overlays: [
      MapLayer.kataster,
      MapLayer.katasterNazivi,
      MapLayer.drzavnaMeja,
      MapLayer.plastnice,
      MapLayer.vode,
      MapLayer.gozdneCeste,
      MapLayer.planinskePoti,
      MapLayer.elektrovodi,
      MapLayer.zicnice,
    ],
  ),
  varstvo(
    defaultBase: MapLayerType.ortofoto,
    defaultOverlays: {
      MapLayerType.kataster,
      MapLayerType.katasterNazivi,
      MapLayerType.natura2000,
      MapLayerType.varovalniGozdovi,
      MapLayerType.gozdniRezervati,
      MapLayerType.drzavnaMeja,
    },
    bases: [
      MapLayer.ortofoto,
      MapLayer.dofIr,
      MapLayer.esriWorldImagery,
      MapLayer.dtk50,
    ],
    overlays: [
      MapLayer.kataster,
      MapLayer.katasterNazivi,
      MapLayer.drzavnaMeja,
      MapLayer.natura2000,
      MapLayer.varovalniGozdovi,
      MapLayer.gozdniRezervati,
      MapLayer.zavarovanaObmocja,
      MapLayer.naravneVrednote,
      MapLayer.ekoloskoObmocja,
      MapLayer.koridorji,
      MapLayer.ekocelice,
      MapLayer.habitatnaDrevesa,
      MapLayer.pozarnaOgrozenost,
      MapLayer.gozdniPozari,
      MapLayer.protipozarnePreseke,
      MapLayer.vetrolom2017,
      MapLayer.vetrolom2018,
      MapLayer.zled2014,
      MapLayer.podlubniki,
      MapLayer.krcitve,
      MapLayer.lovisca,
    ],
  );

  const MapMode({
    required this.defaultBase,
    required this.defaultOverlays,
    required this.bases,
    required this.overlays,
  });

  /// What a mode shows before the user changes anything in it.
  final MapLayerType defaultBase;
  final Set<MapLayerType> defaultOverlays;

  /// Layers offered for this purpose in the layer selector. Every layer stays
  /// reachable under "all layers" too.
  final List<MapLayer> bases;
  final List<MapLayer> overlays;

  ModeLayers get defaults =>
      (base: defaultBase, overlays: {...defaultOverlays});

  /// Base maps offered in the Croatian UI: Slovenian maps don't cover
  /// Croatia, so they are left out.
  List<MapLayer> basesFor({required bool croatian}) =>
      croatian ? [...bases.where((l) => !l.isSlovenian)] : bases;

  List<MapLayer> overlaysFor({required bool croatian}) =>
      croatian ? [...overlays.where((l) => !l.isSlovenian)] : overlays;

  /// Whether the mode is offered in that UI. Varstvo is made of Slovenian
  /// layers only.
  bool availableFor({required bool croatian}) => !croatian || this != varstvo;

  /// The modes offered in that UI.
  static List<MapMode> valuesFor({required bool croatian}) => [
    for (final m in values)
      if (m.availableFor(croatian: croatian)) m,
  ];

  /// [defaults], with Croatian layers in place of Slovenian ones.
  ModeLayers defaultsFor({required bool croatian}) {
    if (!croatian) return defaults;
    final base = MapMode.baseLayerOf(defaultBase);
    return (
      base: base == null
          ? basesFor(croatian: true).first.type
          : (MapLayer.counterpartIn(base, croatia: true) ?? base).type,
      overlays: {
        for (final t in defaultOverlays)
          if (!_isSlovenian(t)) t,
        ...croatianOverlays,
      },
    );
  }

  static bool _isSlovenian(MapLayerType type) =>
      MapLayer.allLayers.any((l) => l.type == type && l.isSlovenian);

  /// What a mode adds in the Croatian UI.
  Set<MapLayerType> get croatianOverlays => switch (this) {
    pregled || parcele => {MapLayerType.hrKatasterNazivi},
    _ => const {},
  };

  /// The mode stored as [name], or null.
  static MapMode? byName(String? name) {
    for (final mode in values) {
      if (mode.name == name) return mode;
    }
    return null;
  }

  /// Base layer of [type], or null if it is not a base layer.
  static MapLayer? baseLayerOf(MapLayerType type) {
    for (final layer in MapLayer.baseLayers) {
      if (layer.type == type) return layer;
    }
    return null;
  }
}
