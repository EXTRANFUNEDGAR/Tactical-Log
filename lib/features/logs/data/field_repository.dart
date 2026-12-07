import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/log_model.dart';

class FieldRepository {
  FieldRepository(this._db);

  final AppDatabase _db;

  /// Campos de una bitácora, en vivo y en orden.
  Stream<List<FieldDef>> watchFields(String logId) {
    final q = _db.select(_db.logFields)
      ..where((t) => t.logId.equals(logId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    return q.watch().map((rows) => rows.map(_toDef).toList());
  }

  FieldDef _toDef(LogField f) => FieldDef(
        id: f.id,
        label: f.label,
        type: f.type.name,
        unit: f.unit,
        options: f.optionsJson == null
            ? const []
            : (jsonDecode(f.optionsJson!) as List).cast<String>(),
        isRequired: f.isRequired,
        sortOrder: f.sortOrder,
      );

  /// Crea el campo o actualiza uno existente (mismo id).
  Future<void> upsert(String logId, FieldDef f) async {
    final now = DateTime.now().toUtc();
    final type = FieldType.values.asNameMap()[f.type] ?? FieldType.text;

    await _db.into(_db.logFields).insertOnConflictUpdate(
          LogFieldsCompanion(
            id: Value(f.id),
            logId: Value(logId),
            label: Value(f.label.trim()),
            type: Value(type),
            unit: Value(f.unit),
            optionsJson:
                Value(f.options.isEmpty ? null : jsonEncode(f.options)),
            isRequired: Value(f.isRequired),
            sortOrder: Value(f.sortOrder),
            updatedAt: Value(now),
            deletedAt: const Value(null),
          ),
        );
  }

  /// Borrado lógico: las entradas antiguas conservan sus valores.
  Future<void> softDelete(String fieldId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.logFields)..where((t) => t.id.equals(fieldId)))
        .write(LogFieldsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }

  /// Guarda el nuevo orden (lista de ids en el orden deseado).
  Future<void> reorder(List<String> orderedIds) async {
    final now = DateTime.now().toUtc();
    await _db.batch((b) {
      for (var i = 0; i < orderedIds.length; i++) {
        b.update(
          _db.logFields,
          LogFieldsCompanion(sortOrder: Value(i), updatedAt: Value(now)),
          where: (t) => t.id.equals(orderedIds[i]),
        );
      }
    });
  }
}