import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/services/tile_cache_service.dart';

void main() {
  testWidgets('tile counts stay exact and completion cancels pending updates', (
    tester,
  ) async {
    final progress = TileProgressNotifier();
    addTearDown(progress.dispose);
    final counts = <int>[];
    progress.addListener(() => counts.add(progress.value.downloaded));
    progress.value = const TileDownloadVisualState(isDownloading: true);
    for (var i = 0; i < 10; i++) {
      progress.value = progress.value.copyWith(
        downloaded: progress.value.downloaded + 1,
      );
    }
    expect(progress.value.downloaded, 10);
    await tester.pump(const Duration(milliseconds: 249));
    expect(counts, [0]);
    await tester.pump(const Duration(milliseconds: 1));
    expect(counts, [0, 10]);
    progress.value = progress.value.copyWith(downloaded: 11);
    progress.value = progress.value.copyWith(isDownloading: false);
    expect(counts, [0, 10, 11]);
    await tester.pump(const Duration(seconds: 1));
    expect(counts, [0, 10, 11]);
  });
}
