import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'address_lookup_service.dart';
import 'owner_lookup_service.dart';
import 'parcel_lookup_service.dart';

/// The R2 `regions.json` manifest: the GURS data date the region databases
/// were built from, the downloadable regions, and (optionally) the build
/// timestamps of the public-owners and address databases next to them.
/// [sha256] lets the app check a copy that came from a nearby phone.
class KatasterManifest {
  /// The decoded JSON this was parsed from (persisted between launches).
  final Map<String, dynamic> raw;
  final String? date;
  final String? source;
  final List<ParcelRegion> regions;
  final String? publicOwnersBuilt;
  final int? publicOwnersBytes;
  final String? addressesBuilt;
  final int? addressesBytes;

  /// Lower-case hex SHA-256 of each data file on R2, by file name. Empty
  /// for a manifest from before the hashes.
  final Map<String, String> sha256;

  /// Place search the app asks instead of the public Nominatim, or null for
  /// the default. An empty string switches the search off. This changes the
  /// service on every phone without an app update.
  final String? placeSearchUrl;

  const KatasterManifest({
    required this.raw,
    required this.date,
    required this.source,
    required this.regions,
    this.publicOwnersBuilt,
    this.publicOwnersBytes,
    this.addressesBuilt,
    this.addressesBytes,
    this.sha256 = const {},
    this.placeSearchUrl,
  });

  factory KatasterManifest.fromJson(Map<String, dynamic> j) {
    final list = (j['regions'] as List<dynamic>? ?? const []);
    final pub = j['public_owners'];
    final addr = j['addresses'];
    final hashes = j['sha256'];
    return KatasterManifest(
      raw: j,
      date: j['date']?.toString(),
      source: j['source']?.toString(),
      regions: list
          .map((e) => ParcelRegion.fromJson(e as Map<String, dynamic>))
          .toList(),
      publicOwnersBuilt: pub is Map ? pub['built']?.toString() : null,
      publicOwnersBytes: pub is Map ? (pub['bytes'] as num?)?.toInt() : null,
      addressesBuilt: addr is Map ? addr['built']?.toString() : null,
      addressesBytes: addr is Map ? (addr['bytes'] as num?)?.toInt() : null,
      sha256: {
        if (hashes is Map)
          for (final e in hashes.entries)
            if (e.value is String)
              e.key.toString(): (e.value as String).toLowerCase(),
      },
      placeSearchUrl: j['place_search_url']?.toString(),
    );
  }

  /// The size in bytes of [fileName] on R2, or null when the manifest does
  /// not give it.
  int? bytesOf(String fileName) {
    if (fileName == OwnerLookupService.publicFileName) return publicOwnersBytes;
    if (fileName == AddressLookupService.fileName) return addressesBytes;
    for (final region in regions) {
      if (region.file == fileName) return region.bytes;
    }
    return null;
  }

  /// Fetch and parse the manifest at [url]. Throws a [FormatException] with a
  /// user-facing message on HTTP errors.
  static Future<KatasterManifest> fetch(String url) async {
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) {
      throw FormatException(
        'Seznama regij ni bilo mogoče naložiti (HTTP ${resp.statusCode}).',
      );
    }
    final data = jsonDecode(resp.body);
    if (data is List) {
      // Legacy shape: a bare list of regions.
      return KatasterManifest.fromJson({'regions': data});
    }
    return KatasterManifest.fromJson(data as Map<String, dynamic>);
  }
}

/// What a manifest says is newer than the data on this device.
class KatasterUpdate {
  final KatasterManifest manifest;

  /// Loaded regions whose GURS data date is older than the manifest's.
  final List<ParcelRegion> outdatedRegions;

  /// Whether a public-owners DB is present locally and older than the one on R2.
  final bool publicOwnersOutdated;

  /// Whether the address DB is present locally and older than the one on R2.
  final bool addressesOutdated;

  const KatasterUpdate({
    required this.manifest,
    required this.outdatedRegions,
    required this.publicOwnersOutdated,
    this.addressesOutdated = false,
  });

  bool get isEmpty =>
      outdatedRegions.isEmpty && !publicOwnersOutdated && !addressesOutdated;

  /// Total download size of the update, when the manifest reports sizes.
  int get bytes =>
      outdatedRegions.fold<int>(0, (s, r) => s + (r.bytes ?? 0)) +
      (publicOwnersOutdated ? (manifest.publicOwnersBytes ?? 0) : 0) +
      (addressesOutdated ? (manifest.addressesBytes ?? 0) : 0);

  /// Compare [manifest] against what is on the device. [loadedRegionDates]
  /// maps each loaded region file name to its `meta.date` (null when the DB
  /// carries none); [publicOwnersBuilt] and [addressesBuilt] are the local
  /// DBs' `meta.built`, or null when not downloaded yet — in which case the
  /// services fetch them anyway, so nothing to flag.
  ///
  /// Dates are ISO-8601 strings, so plain string comparison orders them.
  static KatasterUpdate compute(
    KatasterManifest manifest, {
    required Map<String, String?> loadedRegionDates,
    required String? publicOwnersBuilt,
    String? addressesBuilt,
  }) {
    final outdated = <ParcelRegion>[];
    for (final region in manifest.regions) {
      // A region may carry its own date (data from another authority).
      final remoteDate = region.date ?? manifest.date;
      if (remoteDate == null) continue;
      if (!loadedRegionDates.containsKey(region.file)) continue;
      final local = loadedRegionDates[region.file];
      if (local == null || local.compareTo(remoteDate) < 0) {
        outdated.add(region);
      }
    }
    final remoteBuilt = manifest.publicOwnersBuilt;
    final publicOutdated =
        publicOwnersBuilt != null &&
        remoteBuilt != null &&
        publicOwnersBuilt.compareTo(remoteBuilt) < 0;
    final remoteAddresses = manifest.addressesBuilt;
    final addressesOutdated =
        addressesBuilt != null &&
        remoteAddresses != null &&
        addressesBuilt.compareTo(remoteAddresses) < 0;
    return KatasterUpdate(
      manifest: manifest,
      outdatedRegions: outdated,
      publicOwnersOutdated: publicOutdated,
      addressesOutdated: addressesOutdated,
    );
  }
}

/// Checks R2 for newer kataster data — at most once a week, so the manifest
/// fetch and comparison never become a per-launch network hit — and remembers
/// the result for the session. [applyPending] downloads what is outdated
/// without asking. The settings screen reads [pending] to offer the update
/// by hand when that did not finish.
class KatasterUpdateService {
  static const _keyLastCheck = 'kataster_update_last_check';
  static const _keyDismissedDate = 'kataster_update_dismissed_date';
  static const _keyManifest = 'kataster_update_manifest';
  static const checkInterval = Duration(days: 7);

  /// How long a fetched manifest answers [latestManifest] from memory.
  static const hashMaxAge = Duration(minutes: 10);

  /// How long [trustedSha256] waits after a failed fetch before it tries
  /// the network again, so each file does not wait for the timeout.
  static const hashRetryAfter = Duration(minutes: 1);

  static final KatasterUpdateService instance = KatasterUpdateService._(
    fetchManifest: () =>
        KatasterManifest.fetch(ParcelLookupService.regionsManifestUrl),
    loadedRegionDates: () => ParcelLookupService.instance.loadedDataDates,
    publicOwnersBuilt: () => OwnerLookupService.instance.publicBuilt,
    addressesBuilt: () => AddressLookupService.instance.built,
    clock: DateTime.now,
    downloadRegion: (region) async {
      await ParcelLookupService.instance.downloadAndOpen(
        '${ParcelLookupService.r2BaseUrl}/${region.file}',
        fileName: region.file,
      );
      OwnerLookupService.instance.initPublicHr().ignore();
    },
    refreshPublicOwners: () => OwnerLookupService.instance.refreshPublic(),
    refreshAddresses: () => AddressLookupService.instance.refresh(),
  );

  /// Data sources, injectable for tests.
  @visibleForTesting
  final Future<KatasterManifest> Function() fetchManifest;
  @visibleForTesting
  final Map<String, String?> Function() loadedRegionDates;
  @visibleForTesting
  final String? Function() publicOwnersBuilt;
  @visibleForTesting
  final String? Function() addressesBuilt;
  @visibleForTesting
  final DateTime Function() clock;

  /// Downloads, injectable for tests. [downloadRegion] throws on failure;
  /// the two refreshes answer false.
  @visibleForTesting
  final Future<void> Function(ParcelRegion region) downloadRegion;
  @visibleForTesting
  final Future<bool> Function() refreshPublicOwners;
  @visibleForTesting
  final Future<bool> Function() refreshAddresses;

  /// True while [applyPending] downloads.
  final ValueNotifier<bool> applying = ValueNotifier(false);

  Future<bool>? _applyInFlight;
  SharedPreferences? _prefs;
  KatasterManifest? _manifest;
  DateTime? _manifestFetchedAt;
  DateTime? _manifestFailedAt;
  KatasterUpdate? _update;
  Future<KatasterUpdate?>? _inFlight;
  bool _lastFetchFailed = false;

  KatasterUpdateService._({
    required this.fetchManifest,
    required this.loadedRegionDates,
    required this.publicOwnersBuilt,
    required this.addressesBuilt,
    required this.clock,
    required this.downloadRegion,
    required this.refreshPublicOwners,
    required this.refreshAddresses,
  });

  @visibleForTesting
  factory KatasterUpdateService.forTesting({
    required Future<KatasterManifest> Function() fetchManifest,
    required Map<String, String?> Function() loadedRegionDates,
    required String? Function() publicOwnersBuilt,
    String? Function() addressesBuilt = _noBuilt,
    required DateTime Function() clock,
    Future<void> Function(ParcelRegion region) downloadRegion = _noDownload,
    Future<bool> Function() refreshPublicOwners = _noRefresh,
    Future<bool> Function() refreshAddresses = _noRefresh,
  }) => KatasterUpdateService._(
    fetchManifest: fetchManifest,
    loadedRegionDates: loadedRegionDates,
    publicOwnersBuilt: publicOwnersBuilt,
    addressesBuilt: addressesBuilt,
    clock: clock,
    downloadRegion: downloadRegion,
    refreshPublicOwners: refreshPublicOwners,
    refreshAddresses: refreshAddresses,
  );

  static String? _noBuilt() => null;
  static Future<void> _noDownload(ParcelRegion region) async {}
  static Future<bool> _noRefresh() async => false;

  Future<void> init() async {
    if (_prefs != null) return;
    _prefs = await SharedPreferences.getInstance();
    // Restore the last fetched manifest so a pending update survives restarts
    // within the weekly window without another network call.
    final saved = _prefs!.getString(_keyManifest);
    if (saved != null) {
      try {
        _manifest = KatasterManifest.fromJson(
          jsonDecode(saved) as Map<String, dynamic>,
        );
      } catch (e) {
        debugPrint('KatasterUpdateService: discarding saved manifest: $e');
      }
    }
  }

  /// The last manifest fetched this session, if any.
  KatasterManifest? get manifest => _manifest;

  /// The update the user has not yet applied or dismissed, or null.
  KatasterUpdate? get pending {
    final u = _update;
    if (u == null || u.isEmpty) return null;
    if (_prefs?.getString(_keyDismissedDate) == u.manifest.date) return null;
    return u;
  }

  /// Fetch the manifest and compare it with the device — unless a check ran
  /// within [checkInterval], in which case the manifest saved by that check is
  /// compared again without touching the network. [force] skips
  /// the guard (explicit user action). A failed fetch does not count as a
  /// check, so an offline launch retries next time. Never throws.
  Future<KatasterUpdate?> check({bool force = false}) {
    return _inFlight ??= _check(force).whenComplete(() => _inFlight = null);
  }

  Future<KatasterUpdate?> _check(bool force) async {
    await ParcelLookupService.instance.ready;
    await init();
    final prefs = _prefs!;
    final now = clock();
    if (!force) {
      final last = prefs.getInt(_keyLastCheck);
      if (last != null) {
        final lastAt = DateTime.fromMillisecondsSinceEpoch(last, isUtc: true);
        if (now.toUtc().difference(lastAt) < checkInterval) {
          // No network inside the window; re-compare the saved manifest with
          // whatever is on the device now (a region may have been added).
          recompute();
          return pending;
        }
      }
    }
    try {
      _manifest = await fetchManifest();
    } catch (e) {
      debugPrint('KatasterUpdateService.check failed: $e');
      _lastFetchFailed = true;
      recompute();
      return pending;
    }
    _manifestFetchedAt = now;
    _lastFetchFailed = false;
    await prefs.setInt(_keyLastCheck, now.toUtc().millisecondsSinceEpoch);
    await prefs.setString(_keyManifest, jsonEncode(_manifest!.raw));
    recompute();
    return pending;
  }

  /// Check now, for "refresh" in settings: fetches the manifest without
  /// the weekly guard and shows an update the user dismissed earlier again.
  /// False when the manifest could not be fetched (offline).
  Future<bool> refresh() async {
    await init();
    await _prefs!.remove(_keyDismissedDate);
    _lastFetchFailed = false;
    await check(force: true);
    return !_lastFetchFailed;
  }

  /// The SHA-256 of [fileName] from the manifest. The manifest comes over
  /// HTTPS, so the hash can check a copy from a nearby phone. Null when no
  /// manifest lists the file. Never throws.
  Future<String?> trustedSha256(String fileName) async =>
      (await latestManifest())?.sha256[fileName];

  /// The manifest, fetched when the one in memory is older than
  /// [hashMaxAge]; without network the saved one answers, and the network is
  /// left alone for [hashRetryAfter]. Never throws.
  Future<KatasterManifest?> latestManifest() async {
    await ParcelLookupService.instance.ready;
    await init();
    final now = clock();
    final at = _manifestFetchedAt;
    final failedAt = _manifestFailedAt;
    final stale = at == null || now.difference(at) > hashMaxAge;
    final failedNow =
        failedAt != null && now.difference(failedAt) < hashRetryAfter;
    if (stale && !failedNow) {
      try {
        final fresh = await fetchManifest().timeout(const Duration(seconds: 5));
        _manifest = fresh;
        _manifestFetchedAt = now;
        _manifestFailedAt = null;
        await _prefs!.setString(_keyManifest, jsonEncode(fresh.raw));
        recompute();
      } on Object catch (e, s) {
        // Offline, or a manifest that cannot be read.
        _manifestFailedAt = now;
        debugPrint('KatasterUpdateService.latestManifest failed: $e\n$s');
      }
    }
    return _manifest;
  }

  /// Download everything the last [check] found outdated, with no prompt:
  /// each region, then the public owners, then the addresses. A dismissed
  /// update is downloaded too. One file that fails does not stop the others;
  /// it stays outdated, so the next launch tries it again (an interrupted
  /// download continues from its `.part` file). True when something was
  /// outdated and nothing is any more. Never throws.
  Future<bool> applyPending() {
    return _applyInFlight ??= _applyPending().whenComplete(() {
      _applyInFlight = null;
      applying.value = false;
    });
  }

  Future<bool> _applyPending() async {
    await ParcelLookupService.instance.ready;
    final update = _update;
    if (update == null || update.isEmpty) return false;
    applying.value = true;
    for (final region in update.outdatedRegions) {
      try {
        await downloadRegion(region);
      } on Object catch (e, s) {
        debugPrint('KatasterUpdateService: ${region.file} failed: $e\n$s');
      }
    }
    if (update.publicOwnersOutdated) {
      try {
        await refreshPublicOwners();
      } on Object catch (e, s) {
        debugPrint('KatasterUpdateService: public owners failed: $e\n$s');
      }
    }
    if (update.addressesOutdated) {
      try {
        await refreshAddresses();
      } on Object catch (e, s) {
        debugPrint('KatasterUpdateService: addresses failed: $e\n$s');
      }
    }
    recompute();
    return _update?.isEmpty ?? false;
  }

  /// Re-run the comparison against the current local data using the last
  /// fetched manifest (after a region or the owners DB was re-downloaded).
  void recompute() {
    final m = _manifest;
    if (m == null) return;
    _update = KatasterUpdate.compute(
      m,
      loadedRegionDates: loadedRegionDates(),
      publicOwnersBuilt: publicOwnersBuilt(),
      addressesBuilt: addressesBuilt(),
    );
  }

  /// Hide the pending update until a manifest with a newer date shows up.
  Future<void> dismiss() async {
    final date = _update?.manifest.date;
    if (date == null) return;
    await init();
    await _prefs!.setString(_keyDismissedDate, date);
  }
}
