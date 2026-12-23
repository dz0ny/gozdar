import 'package:latlong2/latlong.dart';

import 'address_lookup_service.dart';
import 'hr_owner_service.dart';
import 'ko_locator.dart';
import 'owner_lookup_service.dart';
import 'parcel_lookup_service.dart';
import 'place_search_service.dart';
import '../l10n/l10n.dart';
import '../utils/coordinate_query.dart';

/// [address] is a house number with a map point; [street] is a street name
/// that completes the typed words; [point] is a typed coordinate;
/// [place] is an OpenStreetMap place.
enum ParcelSuggestionKind { parcel, owner, ko, address, street, point, place }

/// One row in the parcel-search suggestion list.
class ParcelSuggestion {
  final ParcelSuggestionKind kind;

  /// Primary line, e.g. "Parcela 123/4" or "BABNO POLJE".
  final String title;

  /// Secondary line, e.g. the KO for a parcel or the owners of an owner hit.
  final String? subtitle;

  /// Cadastral key (parcel and owner suggestions).
  final int? sifko;
  final String? parcela;

  /// The KO to select (KO suggestions).
  final KoInfo? ko;

  /// The house number (address suggestions).
  final AddressHit? address;

  /// The typed coordinate or the place (point and place suggestions).
  final LatLng? coordinate;

  const ParcelSuggestion({
    required this.kind,
    required this.title,
    this.subtitle,
    this.sifko,
    this.parcela,
    this.ko,
    this.address,
    this.coordinate,
  });

  /// Where the suggestion lies on the map (address, point and
  /// place suggestions).
  LatLng? get point => coordinate ?? address?.point;

  @override
  bool operator ==(Object other) =>
      other is ParcelSuggestion &&
      other.kind == kind &&
      other.sifko == sifko &&
      other.parcela == parcela &&
      other.address == address &&
      other.coordinate == coordinate &&
      other.title == title;

  @override
  int get hashCode =>
      Object.hash(kind, sifko, parcela, address, coordinate, title);
}

/// A search query split into its parcel-number token and the remaining words.
class ParsedParcelQuery {
  const ParsedParcelQuery(this.words, this.parcelNumber);

  /// Free text (KO or owner name), without the parcel number.
  final String words;

  /// "123", "123/4" or "123/4a", or null when the query has none.
  final String? parcelNumber;

  /// A parcel number; "123-4" counts as "123/4" (phone keyboards put the
  /// dash where the slash is hard to reach).
  static final _parcelToken = RegExp(r'^\d+(?:[/-]\d+)?[A-Za-z]?$');

  /// [token] in the register's form: lower case, "/" between the numbers.
  static String _normalizeNumber(String token) =>
      token.toLowerCase().replaceFirst('-', '/');

  factory ParsedParcelQuery.parse(String input) {
    final tokens = input
        .trim()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty);
    String? number;
    final words = <String>[];
    for (final t in tokens) {
      if (number == null && _parcelToken.hasMatch(t)) {
        number = _normalizeNumber(t);
      } else {
        words.add(t);
      }
    }
    return ParsedParcelQuery(words.join(' '), number);
  }
}

/// Builds autocomplete suggestions for the parcel search from the bundled KO
/// index and the owners database.
class ParcelSearchService {
  const ParcelSearchService._();

  /// Fewest characters worth matching against KO names.
  static const minKoQueryLength = 2;

  /// The row for typed WGS84 coordinates (see [parseCoordinates]), or null
  /// when [query] is something else.
  static ParcelSuggestion? point(String query) {
    final point = parseCoordinates(query);
    if (point == null) return null;
    final ko = KoLocator.instance.koAt(point);
    return ParcelSuggestion(
      kind: ParcelSuggestionKind.point,
      title:
          '${point.latitude.toStringAsFixed(6)}, '
          '${point.longitude.toStringAsFixed(6)}',
      subtitle: ko == null ? null : L10n.current.parcelFoundKo(ko.label),
      coordinate: point,
    );
  }

  /// Places called [query] in OpenStreetMap. Sends the text to its server, so
  /// call it only when the user asks for it. Throws without an answer.
  static Future<List<ParcelSuggestion>> places(String query) async {
    final hits = await PlaceSearchService.instance.search(
      query,
      language: L10n.current.localeName,
    );
    return [
      for (final hit in hits)
        ParcelSuggestion(
          kind: ParcelSuggestionKind.place,
          title: hit.title,
          subtitle: [
            '${hit.point.latitude.toStringAsFixed(5)}, '
                '${hit.point.longitude.toStringAsFixed(5)}',
            if (hit.context.isNotEmpty) hit.context,
          ].join(' • '),
          coordinate: hit.point,
        ),
    ];
  }

  /// Suggestions that need no I/O: the parcel number in the selected KO (or in
  /// the KOs the typed words name) and matching KO names.
  static List<ParcelSuggestion> instant(String query, {KoInfo? ko}) {
    final parsed = ParsedParcelQuery.parse(query);
    final locator = KoLocator.instance;
    final out = <ParcelSuggestion>[];

    final number = parsed.parcelNumber;
    final wordsKos = parsed.words.length >= minKoQueryLength
        ? locator.search(parsed.words, limit: 6)
        : const <KoInfo>[];

    // "1650 1000" or "1650 100/2": KO code, then the parcel number, the way
    // GURS writes it. A typed code beats the selected KO, so it comes first;
    // the other reading follows.
    final codeFirst = _koCodeThenParcel(query);
    if (codeFirst != null) out.add(_parcelFor(codeFirst.$1, codeFirst.$2));

    if (number != null) {
      final targets = ko != null ? [ko] : wordsKos.take(3).toList();
      for (final k in targets) {
        out.add(_parcelFor(k, number));
      }
      // A bare number may also be a KO code ("1651").
      if (parsed.words.isEmpty && number.length >= minKoQueryLength) {
        for (final k in locator.search(number, limit: 4)) {
          out.add(_koSuggestion(k));
        }
      }
    }
    if (number == null || parsed.words.isNotEmpty) {
      for (final k in wordsKos) {
        if (number != null && ko == null) continue; // already a parcel row
        out.add(_koSuggestion(k));
      }
    }
    return out;
  }

  /// Owner matches for the free text of [query]: every word may match the
  /// owner name, the address or (with several words) the KO name, in any
  /// order. Searches the Croatian holders cached from earlier lookups (DGU
  /// cannot search by owner) and the Slovenian owners database when one is
  /// open. Empty when nothing long enough was typed or a parcel number was
  /// typed.
  static Future<List<ParcelSuggestion>> owners(
    String query, {
    KoInfo? ko,
    int limit = 15,
  }) async {
    final parsed = ParsedParcelQuery.parse(query);
    if (parsed.parcelNumber != null ||
        parsed.words.length < OwnerLookupService.minQueryLength) {
      return const [];
    }
    final words = parsed.words.split(RegExp(r'\s+'));
    final out = <ParcelSuggestion>[];

    // Few and only ever looked up on purpose, so they go first.
    final hr = await HrOwnerService.instance.searchCached(
      words,
      onlySifko: ko?.sifko,
      limit: limit,
    );
    for (final hit in hr) {
      out.add(
        _ownerSuggestion(
          sifko: hit.sifko,
          parcela: hit.parcela,
          koName: hit.info.koName,
          owners: hit.info.owners,
          address: hit.info.address,
        ),
      );
    }

    if (out.length >= limit || !OwnerLookupService.instance.isAvailable) {
      return out;
    }
    final terms = [
      for (final w in words)
        OwnerSearchTerm(
          w,
          // A lone word is better served by the KO suggestion row.
          words.length > 1 && w.length >= 3
              ? [
                  for (final k in KoLocator.instance.search(w, limit: 40))
                    k.sifko,
                ]
              : const [],
        ),
    ];
    final result = await OwnerLookupService.instance.searchAnyAsync(
      terms,
      onlySifko: ko?.sifko,
      limit: limit,
    );
    for (final hit in result.hits) {
      out.add(
        _ownerSuggestion(
          sifko: hit.sifko,
          parcela: hit.parcela,
          koName: hit.koName,
          owners: hit.owners,
          address: hit.address,
        ),
      );
      if (out.length >= limit) break;
    }
    return out;
  }

  /// Address rows for [query]: the house number on the streets or in the
  /// settlements the words name ("Poljska ulica 15", "Babno Polje 12"), or,
  /// without a number, the streets the words start ("Poljska ulica"). Empty
  /// until the address database is on the device. Hits in [ko] come first.
  static List<ParcelSuggestion> addresses(
    String query, {
    KoInfo? ko,
    int limit = 10,
  }) {
    final addresses = AddressLookupService.instance;
    if (!addresses.isAvailable) return const [];
    final parsed = ParsedParcelQuery.parse(query);
    if (parsed.words.length < AddressLookupService.minQueryLength) {
      return const [];
    }
    final number = parsed.parcelNumber;
    if (number == null) {
      return [
        for (final s in addresses.streets(parsed.words))
          ParcelSuggestion(
            kind: ParcelSuggestionKind.street,
            title: s.name,
            subtitle: s.settlement,
          ),
      ];
    }
    if (!AddressLookupService.houseNumber.hasMatch(number)) return const [];
    return [
      for (final hit in addresses.search(
        parsed.words,
        number,
        preferKo: ko,
        limit: limit,
      ))
        ParcelSuggestion(
          kind: ParcelSuggestionKind.address,
          title: hit.title,
          subtitle: hit.subtitle,
          address: hit,
        ),
    ];
  }

  static ParcelSuggestion _ownerSuggestion({
    required int sifko,
    required String parcela,
    required String? koName,
    required List<String> owners,
    required String? address,
  }) {
    final ko = koName ?? KoLocator.instance.bySifko(sifko)?.name;
    final names = owners.take(2).join(', ');
    return ParcelSuggestion(
      kind: ParcelSuggestionKind.owner,
      title: L10n.current.parcelFoundTitle(parcela),
      subtitle: [
        L10n.current.parcelFoundKo(ko ?? '$sifko'),
        if (names.isNotEmpty) names,
        ?address,
      ].join(' • '),
      sifko: sifko,
      parcela: parcela,
    );
  }

  /// The KO the map is looking at. Uses the exact offline parcel data when a
  /// region is loaded, otherwise the bundled KO boundaries (works everywhere,
  /// no network).
  static Future<KoInfo?> koForPoint(LatLng point) async {
    final locator = KoLocator.instance;
    await locator.ensureLoaded();
    final parcels = ParcelLookupService.instance;
    if (parcels.isAvailable) {
      final sifko = parcels.parcelAt(point)?.cadastralMunicipality;
      final exact = locator.bySifko(sifko);
      if (exact != null) return exact;
    }
    return locator.koAt(point);
  }

  /// The KO and parcel number of a query written as "šifra KO, parcel",
  /// or null when it is not two such tokens or the code names no KO.
  static (KoInfo, String)? _koCodeThenParcel(String query) {
    final tokens = query.trim().split(RegExp(r'\s+'));
    if (tokens.length != 2) return null;
    final code = int.tryParse(tokens[0]);
    if (code == null || !ParsedParcelQuery._parcelToken.hasMatch(tokens[1])) {
      return null;
    }
    final k = KoLocator.instance.bySifko(code);
    return k == null
        ? null
        : (k, ParsedParcelQuery._normalizeNumber(tokens[1]));
  }

  static ParcelSuggestion _parcelFor(KoInfo k, String number) =>
      ParcelSuggestion(
        kind: ParcelSuggestionKind.parcel,
        title: L10n.current.parcelFoundTitle(number),
        subtitle: L10n.current.parcelFoundKo(k.label),
        sifko: k.sifko,
        parcela: number,
        ko: k,
      );

  static ParcelSuggestion _koSuggestion(KoInfo k) => ParcelSuggestion(
    kind: ParcelSuggestionKind.ko,
    title: k.name,
    subtitle: L10n.current.parcelSearchKoSubtitle(k.sifko),
    ko: k,
  );
}
