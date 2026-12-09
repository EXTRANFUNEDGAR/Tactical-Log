import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/storage/media_paths.dart';

class TrashedLog {
  const TrashedLog({
    required this.id,
    required this.name,
    required this.icon,
    required this.accentColor,
    required this.deletedAt,
    required this.entryCount,
  });

  final String id;
  final String name;
  final String icon;
  final int accentColor;
  final DateTime deletedAt;
  final int entryCount;
}

class TrashedEntry {
  const TrashedEntry({
    required this.id,
    required this.title,
    required this.occurredAt,
    required this.deletedAt,
    required this.logName,
    required this.logColor,
  });

  final String id;
  final String title;
  final DateTime occurredAt;
  final DateTime deletedAt;
  final String logName;
  final int logColor;
}

class TrashRepository {
  TrashRepository(this._db);

  final AppDatabase _db;

  /// Bitácoras eliminadas, la más reciente primero.
  Stream<List<TrashedLog>> watchLogs() {
    final count = _db.entries.id.count();

    final q = _db.select(_db.logs).join([
      leftOuterJoin(
        _db.entries,
        _db.entries.logId.equalsExp(_db.logs.id) &
            _db.entries.deletedAt.isNull(),
      ),
    ])
      ..addColumns([count])
      ..where(_db.logs.deletedAt.isNotNull())
      ..groupBy([_db.logs.id])
      ..orderBy([OrderingTerm.desc(_db.logs.deletedAt)]);

    return q.watch().map((rows) => [
          for (final r in rows)
            TrashedLog(
              id: r.readTable(_db.logs).id,
              name: r.readTable(_db.logs).name,
              icon: r.readTable(_db.logs).icon,
              accentColor: r.readTable(_db.logs).accentColor,
              deletedAt: r.readTable(_db.logs).deletedAt!,
              entryCount: r.read(count) ?? 0,
            ),
        ]);
  }

  /// Entradas eliminadas de bitácoras que siguen activas.
  Stream<List<TrashedEntry>> watchEntries() {
    final q = _db.select(_db.entries).join([
      innerJoin(_db.logs, _db.logs.id.equalsExp(_db.entries.logId)),
    ])
      ..where(_db.entries.deletedAt.isNotNull() & _db.logs.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(_db.entries.deletedAt)]);

    return q.watch().map((rows) => [
          for (final r in rows)
            TrashedEntry(
              id: r.readTable(_db.entries).id,
              title: r.readTable(_db.entries).title,
              occurredAt: r.readTable(_db.entries).occurredAt,
              deletedAt: r.readTable(_db.entries).deletedAt!,
              logName: r.readTable(_db.logs).name,
              logColor: r.readTable(_db.logs).accentColor,
            ),
        ]);
  }

  Future<void> restoreLog(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.logs)..where((t) => t.id.equals(id))).write(
      LogsCompanion(deletedAt: const Value(null), updatedAt: Value(now)),
    );
  }

  Future<void> restoreEntry(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.entries)..where((t) => t.id.equals(id))).write(
      EntriesCompanion(deletedAt: const Value(null), updatedAt: Value(now)),
    );
  }

  /// Borra la bitácora para siempre, con sus entradas y fotos.
  Future<void> purgeLog(String id) async {
    await (_db.delete(_db.logs)..where((t) => t.id.equals(id))).go();
    await _deleteMediaDir(id);
    await _cleanTags();
  }

  /// Borra la entrada para siempre, con sus fotos.
  Future<void> purgeEntry(String id) async {
    final e = await (_db.select(_db.entries)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (e == null) return;

    await (_db.delete(_db.entries)..where((t) => t.id.equals(id))).go();
    await _deleteMediaDir(e.logId, id);
    await _cleanTags();
  }

  Future<void> _deleteMediaDir(String logId, [String? entryId]) async {
    final root = await MediaPaths.root();
    final dir = Directory(
      entryId == null
          ? p.join(root.path, logId)
          : p.join(root.path, logId, entryId),
    );
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Quita las etiquetas que ya no usa ninguna entrada.
  Future<void> _cleanTags() async {
    await (_db.delete(_db.tags)
          ..where((t) => t.id.isNotInQuery(
                _db.selectOnly(_db.entryTags)
                  ..addColumns([_db.entryTags.tagId]),
              )))
        .go();
  }
}

final trashRepositoryProvider = Provider<TrashRepository>(
  (ref) => TrashRepository(ref.watch(databaseProvider)),
);

final trashedLogsProvider = StreamProvider.autoDispose<List<TrashedLog>>(
  (ref) => ref.watch(trashRepositoryProvider).watchLogs(),
);

final trashedEntriesProvider = StreamProvider.autoDispose<List<TrashedEntry>>(
  (ref) => ref.watch(trashRepositoryProvider).watchEntries(),
);