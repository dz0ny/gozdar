import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/address_lookup_service.dart';
import '../services/ko_locator.dart';
import '../services/parcel_search_service.dart';
import '../services/place_search_service.dart';

/// State of the parcel-search sheet: the query, the selected KO and the
/// suggestions. KO and parcel-number suggestions update on every keystroke;
/// owner matches are debounced and run off the UI thread, and a result from a
/// query that a newer one replaced is dropped.
class ParcelSearchController extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  ParcelSearchController({KoInfo? ko, this.ownerDebounce}) : _ko = ko;

  final text = TextEditingController();
  final focus = FocusNode();

  /// Overrides the owner-search debounce (tests).
  final Duration? ownerDebounce;

  KoInfo? _ko;
  KoInfo? get ko => _ko;

  List<ParcelSuggestion> _instant = const [];
  List<ParcelSuggestion> _addresses = const [];
  List<ParcelSuggestion> _owners = const [];
  List<ParcelSuggestion>? _places;
  bool _searchingPlaces = false;
  bool _placesFailed = false;
  bool _searchingOwners = false;
  bool _searchingAddresses = false;
  Timer? _debounce;
  int _generation = 0;
  int _placeSearch = 0;
  bool _disposed = false;

  bool get searchingOwners => _searchingOwners;

  /// True while owner, address or place rows are still to come.
  bool get searching =>
      _searchingOwners || _searchingAddresses || _searchingPlaces;
  bool get searchingPlaces => _searchingPlaces;

  /// The last [searchPlaces] for this query got no answer.
  bool get placesFailed => _placesFailed;

  /// OpenStreetMap answered for this query, maybe with nothing.
  bool get placesFound => _places != null;

  /// Offer [searchPlaces]: the query could be a place and has no answer yet.
  bool get canSearchPlaces =>
      _places == null &&
      PlaceSearchService.canSearch(text.text) &&
      ParcelSearchService.point(text.text) == null;
  bool get hasQuery => text.text.trim().isNotEmpty;

  /// Parcel and KO rows first, then addresses, owners and places.
  List<ParcelSuggestion> get suggestions => [
    ..._instant,
    ..._addresses,
    ..._owners,
    ...?_places,
  ];

  void setKo(KoInfo? ko) {
    _ko = ko;
    queryChanged();
  }

  /// Call from the field's `onChanged`.
  void queryChanged() {
    _debounce?.cancel();
    _generation++; // drop any owner search still in flight
    final query = text.text;
    final point = ParcelSearchService.point(query);
    _instant = point != null
        ? [point]
        : ParcelSearchService.instant(query, ko: _ko);
    _addresses = const [];
    _owners = const [];
    _places = null;
    _placesFailed = false;
    _searchingPlaces = false;
    _searchingOwners = false;
    _searchingAddresses = false;
    if (point != null) {
      // Coordinates name no owner or address.
      notifyListeners();
      return;
    }
    final parsed = ParsedParcelQuery.parse(query);
    final wantOwners = parsed.parcelNumber == null && parsed.words.length >= 3;
    final wantAddresses =
        AddressLookupService.instance.isAvailable &&
        parsed.words.length >= AddressLookupService.minQueryLength;
    if (wantOwners || wantAddresses) {
      _searchingOwners = wantOwners;
      _searchingAddresses = wantAddresses;
      _debounce = Timer(
        ownerDebounce ?? const Duration(milliseconds: 250),
        () => _runDeferred(owners: wantOwners, addresses: wantAddresses),
      );
    }
    notifyListeners();
  }

  /// The address rows are indexed lookups, once the names are in memory;
  /// the names and the owner search load off the UI thread.
  Future<void> _runDeferred({
    required bool owners,
    required bool addresses,
  }) async {
    final generation = ++_generation;
    final query = text.text;
    if (addresses) {
      var found = const <ParcelSuggestion>[];
      try {
        await AddressLookupService.instance.loadNames();
        if (_disposed || generation != _generation) return;
        found = ParcelSearchService.addresses(query, ko: _ko);
      } catch (e, s) {
        debugPrint('ParcelSearchController address search failed: $e\n$s');
      }
      if (_disposed || generation != _generation) return;
      _addresses = found;
      _searchingAddresses = false;
      notifyListeners();
    }
    if (!owners) return;
    List<ParcelSuggestion> found;
    try {
      found = await ParcelSearchService.owners(query, ko: _ko);
    } catch (e, s) {
      debugPrint('ParcelSearchController owner search failed: $e\n$s');
      found = const [];
    }
    if (_disposed || generation != _generation) return;
    _owners = found;
    _searchingOwners = false;
    notifyListeners();
  }

  /// Asks OpenStreetMap for the typed place. Only from a tap: its rules
  /// forbid searching while typing, and the query leaves the phone.
  Future<void> searchPlaces() async {
    if (_searchingPlaces || !canSearchPlaces) return;
    final query = text.text;
    final search = ++_placeSearch;
    _searchingPlaces = true;
    _placesFailed = false;
    notifyListeners();
    List<ParcelSuggestion>? found;
    try {
      found = await ParcelSearchService.places(query);
    } catch (e, s) {
      // Not the message: it can hold the query.
      debugPrint('Place search failed: ${e.runtimeType}\n$s');
    }
    if (_disposed || search != _placeSearch || !_searchingPlaces) return;
    _places = found;
    _placesFailed = found == null;
    _searchingPlaces = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    text.dispose();
    focus.dispose();
    super.dispose();
  }
}
