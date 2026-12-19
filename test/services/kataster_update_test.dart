import 'dart:async';

import 'package:gozdar/services/parcel_lookup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/services/kataster_update_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _manifestJson = {
  'date': '2026-10-11',
  'source': 'GURS KN parcele (SLO)',
  'public_owners': {
    'file': 'public_owners.sqlite',
    'bytes': 92303360,
    'built': '2026-10-13T09:41:18Z',
  },
  'addresses': {
    'file': 'addresses.sqlite',
    'bytes': 42328064,
    'built': '2026-11-09T12:43:25Z',
    'date': '2026-10-30',
  },
  'regions': [
    {
      'code': 'kr',
      'name': 'Gorenjska',
      'file': 'parcels-gorenjska.sqlite',
      'bytes': 114053120,
      'rows': 387220,
    },
    {
      'code': 'za',
      'name': 'Zasavska',
      'file': 'parcels-zasavska.sqlite',
      'bytes': 41218048,
      'rows': 134970,
    },
  ],
};

void main() {
  group('KatasterManifest.fromJson', () {
    test('parses date, regions and public owners', () {
      final m = KatasterManifest.fromJson(_manifestJson);
      expect(m.date, '2026-10-11');
      expect(m.regions.map((r) => r.code), ['kr', 'za']);
      expect(m.publicOwnersBuilt, '2026-10-13T09:41:18Z');
      expect(m.publicOwnersBytes, 92303360);
      expect(m.addressesBuilt, '2026-11-09T12:43:25Z');
      expect(m.addressesBytes, 42328064);
    });

    test('reads the file hashes in lower case', () {
      final m = KatasterManifest.fromJson({
        ..._manifestJson,
        'sha256': {'addresses.sqlite': 'AB12', 'broken': 7},
      });
      expect(m.sha256, {'addresses.sqlite': 'ab12'});
      expect(KatasterManifest.fromJson(_manifestJson).sha256, isEmpty);
    });

    test('tolerates a manifest without public owners', () {
      final m = KatasterManifest.fromJson({
        'date': '2026-05-31',
        'regions': _manifestJson['regions'],
      });
      expect(m.publicOwnersBuilt, isNull);
      expect(m.regions, hasLength(2));
    });
  });

  group('KatasterUpdate.compute', () {
    final manifest = KatasterManifest.fromJson(_manifestJson);

    test('a region with its own date is compared against that date', () {
      final m = KatasterManifest.fromJson({
        'date': '2026-10-11',
        'regions': [
          ..._manifestJson['regions'] as List,
          {
            'code': 'gk',
            'name': 'Gorski kotar',
            'file': 'parcels-gorski-kotar.sqlite',
            'date': '2026-10-18',
            'source': 'DGU DKP (HR)',
          },
        ],
      });
      expect(m.regions.last.source, 'DGU DKP (HR)');
      final u = KatasterUpdate.compute(
        m,
        loadedRegionDates: {
          'parcels-gorenjska.sqlite': '2026-10-11',
          'parcels-gorski-kotar.sqlite': '2026-10-11',
        },
        publicOwnersBuilt: null,
      );
      expect(u.outdatedRegions.map((r) => r.code), ['gk']);
    });

    test('flags loaded regions older than the manifest date', () {
      final u = KatasterUpdate.compute(
        manifest,
        loadedRegionDates: {
          'parcels-gorenjska.sqlite': '2026-05-31',
          'parcels-zasavska.sqlite': '2026-10-11',
        },
        publicOwnersBuilt: '2026-10-13T09:41:18Z',
      );
      expect(u.outdatedRegions.map((r) => r.file), [
        'parcels-gorenjska.sqlite',
      ]);
      expect(u.publicOwnersOutdated, isFalse);
      expect(u.isEmpty, isFalse);
    });

    test('treats a region without a date as outdated', () {
      final u = KatasterUpdate.compute(
        manifest,
        loadedRegionDates: {'parcels-zasavska.sqlite': null},
        publicOwnersBuilt: null,
      );
      expect(u.outdatedRegions.map((r) => r.file), ['parcels-zasavska.sqlite']);
    });

    test('ignores regions not in the manifest and newer local data', () {
      final u = KatasterUpdate.compute(
        manifest,
        loadedRegionDates: {
          'parcels-custom.sqlite': '2020-01-01',
          'parcels-gorenjska.sqlite': '2027-01-01',
        },
        publicOwnersBuilt: null,
      );
      expect(u.outdatedRegions, isEmpty);
    });

    test('flags public owners only when a local build is older', () {
      KatasterUpdate run(String? built) => KatasterUpdate.compute(
        manifest,
        loadedRegionDates: const {},
        publicOwnersBuilt: built,
      );
      // Not downloaded yet: initPublic fetches it on its own, nothing to update.
      expect(run(null).publicOwnersOutdated, isFalse);
      expect(run('2026-06-02T14:33:42Z').publicOwnersOutdated, isTrue);
      expect(run('2026-10-13T09:41:18Z').publicOwnersOutdated, isFalse);
      expect(run('2026-06-02T14:33:42Z').isEmpty, isFalse);
    });

    test('flags addresses only when a local build is older', () {
      KatasterUpdate run(String? built) => KatasterUpdate.compute(
        manifest,
        loadedRegionDates: const {},
        publicOwnersBuilt: null,
        addressesBuilt: built,
      );
      expect(run(null).addressesOutdated, isFalse);
      expect(run(null).isEmpty, isTrue);
      expect(run('2026-06-02T14:33:42Z').addressesOutdated, isTrue);
      expect(run('2026-06-02T14:33:42Z').isEmpty, isFalse);
      expect(run('2026-06-02T14:33:42Z').bytes, 42328064);
      expect(run('2026-11-09T12:43:25Z').addressesOutdated, isFalse);
    });

    test('is empty when nothing is loaded', () {
      final u = KatasterUpdate.compute(
        manifest,
        loadedRegionDates: const {},
        publicOwnersBuilt: null,
      );
      expect(u.isEmpty, isTrue);
    });
  });

  group('KatasterUpdateService weekly guard', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('checks and downloads wait for parcel startup', () async {
      final frame = Completer<void>();
      final parcels = ParcelLookupService.instance;
      final opening = parcels.init(after: frame.future);
      var fetched = false;
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async {
          fetched = true;
          return KatasterManifest.fromJson(_manifestJson);
        },
        loadedRegionDates: () => {},
        publicOwnersBuilt: () => null,
        clock: DateTime.now,
      );
      var applied = false;
      final check = service.check();
      final apply = service.applyPending().then((_) => applied = true);
      await Future<void>.delayed(Duration.zero);
      expect(fetched, isFalse);
      expect(applied, isFalse);
      frame.complete();
      await opening;
      await check;
      await apply;
      expect(fetched, isTrue);
      expect(parcels.isReady, isTrue);
    });

    test('fetches once, then stays quiet for a week', () async {
      var fetches = 0;
      final now = DateTime.utc(2026, 10, 13, 12);
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async {
          fetches++;
          return KatasterManifest.fromJson(_manifestJson);
        },
        loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
        publicOwnersBuilt: () => null,
        clock: () => now,
      );
      await service.init();

      final first = await service.check();
      expect(fetches, 1);
      expect(first?.outdatedRegions.map((r) => r.file), [
        'parcels-zasavska.sqlite',
      ]);
      expect(service.pending, isNotNull);

      // Same week: no network, cached result is reused.
      final second = await service.check();
      expect(fetches, 1);
      expect(second, isNotNull);

      // Persisted across restarts: a fresh instance in the same week skips the
      // network but still reports the update from the saved manifest.
      final restarted = KatasterUpdateService.forTesting(
        fetchManifest: () async {
          fetches++;
          return KatasterManifest.fromJson(_manifestJson);
        },
        loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
        publicOwnersBuilt: () => null,
        clock: () => now.add(const Duration(days: 6)),
      );
      await restarted.init();
      expect((await restarted.check())?.outdatedRegions, hasLength(1));
      expect(fetches, 1);

      // A week later it fetches again.
      final later = KatasterUpdateService.forTesting(
        fetchManifest: () async {
          fetches++;
          return KatasterManifest.fromJson(_manifestJson);
        },
        loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
        publicOwnersBuilt: () => null,
        clock: () => now.add(const Duration(days: 8)),
      );
      await later.init();
      expect(await later.check(), isNotNull);
      expect(fetches, 2);
    });

    test(
      'force bypasses the guard and a failed fetch does not arm it',
      () async {
        var fetches = 0;
        var fail = true;
        final service = KatasterUpdateService.forTesting(
          fetchManifest: () async {
            fetches++;
            if (fail) throw Exception('offline');
            return KatasterManifest.fromJson(_manifestJson);
          },
          loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
          publicOwnersBuilt: () => null,
          clock: DateTime.now,
        );
        await service.init();
        expect(await service.check(), isNull);
        expect(fetches, 1);
        // Failure must not count as a check: the next attempt fetches again.
        fail = false;
        expect(await service.check(), isNotNull);
        expect(fetches, 2);
        expect(await service.check(force: true), isNotNull);
        expect(fetches, 3);
      },
    );

    test('trustedSha256 reads a fresh manifest, else the saved one', () async {
      var fetches = 0;
      var fail = false;
      var now = DateTime.utc(2026, 11, 10, 12);
      KatasterUpdateService make() => KatasterUpdateService.forTesting(
        fetchManifest: () async {
          fetches++;
          if (fail) throw Exception('offline');
          return KatasterManifest.fromJson({
            ..._manifestJson,
            'sha256': {'addresses.sqlite': 'aa$fetches'},
          });
        },
        loadedRegionDates: () => const {},
        publicOwnersBuilt: () => null,
        clock: () => now,
      );
      final service = make();
      expect(await service.trustedSha256('addresses.sqlite'), 'aa1');
      expect(await service.trustedSha256('vlake.bin'), isNull);
      // Inside ten minutes the manifest in memory answers.
      expect(fetches, 1);

      now = now.add(const Duration(minutes: 11));
      expect(await service.trustedSha256('addresses.sqlite'), 'aa2');

      // Offline after a restart: the saved manifest answers.
      fail = true;
      final restarted = make();
      expect(await restarted.trustedSha256('addresses.sqlite'), 'aa2');
      expect(fetches, 3);

      // The next file does not wait for the network again.
      expect(await restarted.trustedSha256('vlake.bin'), isNull);
      expect(fetches, 3);
      now = now.add(const Duration(minutes: 2));
      fail = false;
      expect(await restarted.trustedSha256('addresses.sqlite'), 'aa4');
    });

    test('bytesOf gives the size of a listed file', () {
      final manifest = KatasterManifest.fromJson(_manifestJson);
      expect(manifest.bytesOf('addresses.sqlite'), 42328064);
      expect(manifest.bytesOf('public_owners.sqlite'), 92303360);
      expect(manifest.bytesOf('vlake.bin'), isNull);
    });

    test('refresh fetches inside the week and undoes a dismiss', () async {
      var fetches = 0;
      var fail = false;
      final now = DateTime.utc(2026, 10, 13, 12);
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async {
          fetches++;
          if (fail) throw Exception('offline');
          return KatasterManifest.fromJson(_manifestJson);
        },
        loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
        publicOwnersBuilt: () => null,
        clock: () => now,
      );
      await service.check();
      await service.dismiss();
      expect(service.pending, isNull);

      expect(await service.refresh(), isTrue);
      expect(fetches, 2);
      expect(service.pending, isNotNull);

      fail = true;
      expect(await service.refresh(), isFalse);
      expect(fetches, 3);
    });

    test('dismiss hides the update for that manifest date only', () async {
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async => KatasterManifest.fromJson(_manifestJson),
        loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
        publicOwnersBuilt: () => null,
        clock: DateTime.now,
      );
      await service.init();
      await service.check();
      expect(service.pending, isNotNull);
      await service.dismiss();
      expect(service.pending, isNull);
      // Re-checking the same manifest keeps it dismissed.
      await service.check(force: true);
      expect(service.pending, isNull);
    });

    test('recompute clears the update once local data is current', () async {
      var local = '2026-05-31';
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async => KatasterManifest.fromJson(_manifestJson),
        loadedRegionDates: () => {'parcels-zasavska.sqlite': local},
        publicOwnersBuilt: () => null,
        clock: DateTime.now,
      );
      await service.init();
      await service.check();
      expect(service.pending, isNotNull);
      local = '2026-10-11';
      service.recompute();
      expect(service.pending, isNull);
    });
  });

  group('KatasterUpdateService.applyPending', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('downloads what is outdated without a prompt', () async {
      final dates = <String, String?>{'parcels-zasavska.sqlite': '2026-05-31'};
      final downloaded = <String>[];
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async => KatasterManifest.fromJson(_manifestJson),
        loadedRegionDates: () => dates,
        publicOwnersBuilt: () => null,
        clock: () => DateTime.utc(2026, 10, 13, 12),
        downloadRegion: (region) async {
          downloaded.add(region.file);
          dates[region.file] = region.date ?? _manifestJson['date'] as String;
        },
      );
      await service.check();
      // A dismissed update is still downloaded.
      await service.dismiss();

      expect(await service.applyPending(), isTrue);
      expect(downloaded, ['parcels-zasavska.sqlite']);
      expect(service.pending, isNull);
      expect(service.applying.value, isFalse);
      // Nothing left: a second call downloads nothing.
      expect(await service.applyPending(), isFalse);
      expect(downloaded, hasLength(1));
    });

    test('a failed download stays pending for the next launch', () async {
      var attempts = 0;
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async => KatasterManifest.fromJson(_manifestJson),
        loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
        publicOwnersBuilt: () => null,
        clock: () => DateTime.utc(2026, 10, 13, 12),
        downloadRegion: (region) async {
          attempts++;
          throw const FormatException('offline');
        },
      );
      await service.check();

      expect(await service.applyPending(), isFalse);
      expect(service.pending, isNotNull);
      expect(await service.applyPending(), isFalse);
      expect(attempts, 2);
    });

    test('two calls at once download each file once', () async {
      var attempts = 0;
      final service = KatasterUpdateService.forTesting(
        fetchManifest: () async => KatasterManifest.fromJson(_manifestJson),
        loadedRegionDates: () => {'parcels-zasavska.sqlite': '2026-05-31'},
        publicOwnersBuilt: () => null,
        clock: () => DateTime.utc(2026, 10, 13, 12),
        downloadRegion: (region) async => attempts++,
      );
      await service.check();

      await Future.wait([service.applyPending(), service.applyPending()]);
      expect(attempts, 1);
    });
  });
}
