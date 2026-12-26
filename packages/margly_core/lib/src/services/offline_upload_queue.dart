import 'dart:async';

/// Lightweight low-2G retry queue for media uploads & location heartbeats.
/// Ensures a breakdown SOS job is ALWAYS created immediately with text+GPS
/// while voice notes and compressed photos (<200 KB) upload in the background.
enum PendingUploadType { photo, voiceNote, kycDocument }

class PendingUploadTask {
  final String id;
  final String jobOrUserId;
  final PendingUploadType type;
  final String localPath;
  final int attempts;
  final DateTime queuedAt;

  const PendingUploadTask({
    required this.id,
    required this.jobOrUserId,
    required this.type,
    required this.localPath,
    this.attempts = 0,
    required this.queuedAt,
  });

  PendingUploadTask nextAttempt() => PendingUploadTask(
        id: id,
        jobOrUserId: jobOrUserId,
        type: type,
        localPath: localPath,
        attempts: attempts + 1,
        queuedAt: queuedAt,
      );
}

class OfflineUploadQueue {
  final List<PendingUploadTask> _tasks = [];
  final int maxAttempts;

  OfflineUploadQueue({this.maxAttempts = 5});

  List<PendingUploadTask> get pending => List.unmodifiable(_tasks);
  int get length => _tasks.length;

  void enqueue(PendingUploadTask task) {
    _tasks.add(task);
  }

  Future<int> flush(Future<bool> Function(PendingUploadTask task) uploader) async {
    var succeeded = 0;
    final remaining = <PendingUploadTask>[];

    for (final task in _tasks) {
      if (task.attempts >= maxAttempts) continue;
      bool ok = false;
      try {
        ok = await uploader(task);
      } catch (_) {
        ok = false;
      }
      if (ok) {
        succeeded += 1;
      } else {
        remaining.add(task.nextAttempt());
      }
    }

    _tasks
      ..clear()
      ..addAll(remaining);
    return succeeded;
  }
}
