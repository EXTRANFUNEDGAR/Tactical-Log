import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/uuid_gen.dart';

/// Datos mínimos de una entrada para mostrarla en la lista.
class EntryListItem {
  const EntryListItem({
    required this.id,
    required this.title,
    required this.notes,
    required this.occurredAt,
    required this.tags,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime occurredAt;
  final List<String> tags;
}

class EntryRepository {
  EntryRepository(this._db);

  final AppDatabase _db;

  /// Entradas de una bitácora, en vivo, de la más reciente a la más antigua.
  Stream<List<EntryListItem>> watchEntries(String logId) {
    final q = _db.select(_db.entries)
      ..where((t) => t.logId.equals(logId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);

    return q.watch().asyncMap((rows) async {
      if (rows.isEmpty) return <EntryListItem>[];

      final ids = rows.map((r) => r.id).toList();
      final tagRows = await (_db.select(_db.entryTags).join([
        innerJoin(_db.tags, _db.tags.id.equalsExp(_db.entryTags.tagId)),
      ])
            ..where(_db.entryTags.entryId.isIn(ids)))
          .get();

      final byEntry = <String, List<String>>{};
      for (final r in tagRows) {
        byEntry
            .putIfAbsent(r.read(_db.entryTags.entryId)!, () => [])
            .add(r.read(_db.tags.name)!);
      }

      return [
        for (final r in rows)
          EntryListItem(
            id: r.id,
            title: r.title,
            notes: r.notesMd,
            occurredAt: r.occurredAt,
            tags: byEntry[r.id] ?? const [],
          ),
      ];
    });
  }

  /// Etiquetas existentes (para sugerirlas al escribir una entrada).
  Future<List<String>> recentTagNames({int limit = 20}) async {
    final rows = await (_db.select(_db.tags)
          ..orderBy([(t) => OrderingTerm.asc(t.name)])
          ..limit(limit))
        .get();
    return rows.map((t) => t.name).toList();
  }

  /// Crea la entrada con sus valores de campos y etiquetas, todo o nada.
  ///
  /// [values]: fieldId -> valor ya tipado
  /// (double, bool, DateTime o String según el tipo del campo).
  Future<String> create({
    required String logId,
    required DateTime occurredAt,
    required String title,
    required String notes,
    required List<String> tags,
    required Map<String, FieldType> fieldTypes,
    required Map<String, Object?> values,
  }) {
    final id = newId();
    final now = DateTime.now().toUtc();

    return _db.transaction(() async {
      await _db.into(_db.entries).insert(
            EntriesCompanion.insert(
              id: id,
              logId: logId,
              occurredAt: occurredAt.toUtc(),
              createdAt: now,
              updatedAt: now,
              title: Value(title.trim()),
              notesMd: Value(notes.trim()),
            ),
          );

      for (final kv in values.entries) {
        final type = fieldTypes[kv.key];
        final v = kv.value;
        if (type == null || v == null) continue;

        final companion = switch (type) {
          FieldType.number => EntryFieldValuesCompanion.insert(
              entryId: id, fieldId: kv.key, valueNum: Value(v as double)),
          FieldType.checkbox => EntryFieldValuesCompanion.insert(
              entryId: id, fieldId: kv.key, valueBool: Value(v as bool)),
          FieldType.datetime => EntryFieldValuesCompanion.insert(
              entryId: id,
              fieldId: kv.key,
              valueDate: Value((v as DateTime).toUtc())),
          _ => EntryFieldValuesCompanion.insert(
              entryId: id, fieldId: kv.key, valueText: Value(v.toString())),
        };
        await _db.into(_db.entryFieldValues).insert(companion);
      }

      final seen = <String>{};
      for (final raw in tags) {
        var name = raw.trim().replaceFirst(RegExp(r'^#+'), '').toLowerCase();
        if (name.length > 40) name = name.substring(0, 40);
        if (name.isEmpty || !seen.add(name)) continue;

        final tagId = await _tagId(name);
        await _db.into(_db.entryTags).insert(
              EntryTagsCompanion.insert(entryId: id, tagId: tagId),
              mode: InsertMode.insertOrIgnore,
            );
      }

      return id;
    });
  }

  /// Borrado lógico.
  Future<void> softDelete(String entryId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.entries)..where((t) => t.id.equals(entryId)))
        .write(EntriesCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }

  Future<String> _tagId(String name) async {
    final existing = await (_db.select(_db.tags)
          ..where((t) => t.name.equals(name)))
        .getSingleOrNull();
    if (existing != null) return existing.id;

    final id = newId();
    await _db.into(_db.tags).insert(TagsCompanion.insert(id: id, name: name));
    return id;
  }
}