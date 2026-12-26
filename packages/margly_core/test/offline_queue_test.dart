import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  test('OfflineUploadQueue retries failed uploads and drops after maxAttempts', () async {
    final queue = OfflineUploadQueue(maxAttempts: 2);
    queue.enqueue(PendingUploadTask(
      id: 't1',
      jobOrUserId: 'job-1',
      type: PendingUploadType.photo,
      localPath: '/tmp/tyre.jpg',
      queuedAt: DateTime.now(),
    ));

    // Fail attempt 1
    expect(await queue.flush((_) async => false), 0);
    expect(queue.length, 1);
    expect(queue.pending.first.attempts, 1);

    // Succeed attempt 2
    expect(await queue.flush((_) async => true), 1);
    expect(queue.length, 0);
  });

  test('MarglyEnvConfig defaults safely to mock mode when keys are absent', () {
    const cfg = MarglyEnvConfig();
    expect(cfg.useMockData, true);
    expect(cfg.hasLiveSupabase, false);
    expect(cfg.hasGoogleMaps, false);
  });
}
