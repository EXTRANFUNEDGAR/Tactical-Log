import 'dart:io';


import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/storage/media_paths.dart';

class StorageStats {
  const StorageStats(this.files, this.bytes);
  final int files;
  final int bytes;
}

class TrashResult {
  const TrashResult({
    required this.entries,
    required this.logs,
    required this.fields,
    required this.freedBytes,
  });

  final int entries;
  final int logs;
  final int fields;
  final int freedBytes;
}

class StorageService {
  StorageService(this._db);

  final AppDatabase _db;

  /// Cuántas fotos hay en disco y cuánto ocupan.
  Future<StorageStats> stats() async {
    final root = await MediaPaths.root();
    var files = 0;
    var bytes = 0;
    final all = await root.list(recursive: true, followLinks: false).toList();
    for (final e in all) {
      if (e is File) {
        files++;
        bytes += await e.length();
      }
    }
    return StorageStats(files, bytes);
  }

  /// Borra los archivos de fotos que ninguna entrada usa.
  /// Las fotos de entradas eliminadas "a la papelera" NO se tocan.
  /// Devuelve los bytes liberados.
  Future<int> cleanOrphans() async {
    final root = await MediaPaths.root();

    final rows = await _db.select(_db.attachments).get();
    final referenced = <String>{};
    for (final a in rows) {
      referenced.add(a.relativePath);
      if (a.thumbRelativePath != null) referenced.add(a.thumbRelativePath!);
    }

    final all = await root.list(recursive: true, followLinks: false).toList();
    var freed = 0;

    for (final e in all.whereType<File>()) {
      final rel = p.relative(e.path, from: root.path).replaceAll('\\', '/');
      if (!referenced.contains(rel)) {
        freed += await e.length();
        await e.delete();
      }
    }

    // Quita carpetas que quedaron vacías (las más profundas primero).
    final dirs = all.whereType<Directory>().toList()
      ..sort((a, b) => b.path.length.compareTo(a.path.length));
    for (final d in dirs) {
      if (await d.exists() && await d.list().isEmpty) {
        await d.delete();
      }
    }

    return freed;
  }

  /// Borra definitivamente entradas, bitácoras y campos eliminados,
  /// y después limpia los archivos que quedaron sin uso.
  Future<TrashResult> emptyTrash() async {
    var entries = 0;
    var logs = 0;
    var fields = 0;

    await _db.transaction(() async {
      entries = await (_db.delete(_db.entries)
            ..where((t) => t.deletedAt.isNotNull()))
          .go();
      logs = await (_db.delete(_db.logs)
            ..where((t) => t.deletedAt.isNotNull()))
          .go();
      fields = await (_db.delete(_db.logFields)
            ..where((t) => t.deletedAt.isNotNull()))
          .go();

      // Etiquetas que ya no usa ninguna entrada
      await (_db.delete(_db.tags)
            ..where((t) => t.id.isNotInQuery(
                  _db.selectOnly(_db.entryTags)
                    ..addColumns([_db.entryTags.tagId]),
                )))
          .go();
    });

    final freed = await cleanOrphans();

    return TrashResult(
      entries: entries,
      logs: logs,
      fields: fields,
      freedBytes: freed,
    );
  }
}

final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(ref.watch(databaseProvider)),
);