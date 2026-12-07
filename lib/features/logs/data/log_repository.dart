import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/uuid_gen.dart';

/// Resumen de una bitácora para la lista principal.
class LogSummary {
  const LogSummary({
    required this.id,
    required this.name,
    required this.icon,
    required this.accentColor,
    required this.entryCount,
    this.description,
    this.lastEntryAt,
  });

  final String id;
  final String name;
  final String icon;
  final int accentColor;
  final String? description;
  final int entryCount;
  final DateTime? lastEntryAt;
}

class LogRepository {
  LogRepository(this._db);

  final AppDatabase _db;

  /// Lista en vivo: se actualiza sola cuando cambia la base de datos.
  Stream<List<LogSummary>> watchSummaries() {
    final count = _db.entries.id.count();
    final last = _db.entries.occurredAt.max();

    final query = _db.select(_db.logs).join([
      leftOuterJoin(
        _db.entries,
        _db.entries.logId.equalsExp(_db.logs.id) &
            _db.entries.deletedAt.isNull(),
      ),
    ])
      ..addColumns([count, last])
      ..where(_db.logs.deletedAt.isNull())
      ..groupBy([_db.logs.id])
      ..orderBy([
        OrderingTerm.asc(_db.logs.sortOrder),
        OrderingTerm.desc(_db.logs.createdAt),
      ]);

    return query.watch().map(
          (rows) => rows.map((r) {
            final l = r.readTable(_db.logs);
            return LogSummary(
              id: l.id,
              name: l.name,
              icon: l.icon,
              accentColor: l.accentColor,
              description: l.description,
              entryCount: r.read(count) ?? 0,
              lastEntryAt: r.read(last),
            );
          }).toList(),
        );
  }

  Future<String> create({
    required String name,
    required String icon,
    required int accentColor,
    String? description,
  }) async {
    final id = newId();
    final now = DateTime.now().toUtc();
    final desc = description?.trim();

    await _db.into(_db.logs).insert(
          LogsCompanion.insert(
            id: id,
            name: name.trim(),
            createdAt: now,
            updatedAt: now,
            icon: Value(icon),
            accentColor: Value(accentColor),
            description: Value((desc == null || desc.isEmpty) ? null : desc),
          ),
        );
    return id;
  }

  /// Borrado lógico: la bitácora deja de verse pero se conserva el registro.
  Future<void> softDelete(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.logs)..where((t) => t.id.equals(id)))
        .write(LogsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }
}