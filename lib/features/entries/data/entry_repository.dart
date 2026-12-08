import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/uuid_gen.dart';
import '../domain/entry_model.dart';
import 'photo_service.dart';

/// Datos de una entrada para mostrarla en la lista.
class EntryListItem {
  const EntryListItem({
    required this.id,
    required this.title,
    required this.notes,
    required this.occurredAt,
    required this.tags,
    required this.photoCount,
    required this.hasLocation,
    this.firstThumb,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime occurredAt;
  final List<String> tags;
  final int photoCount;
  final bool hasLocation;
  final String? firstThumb;
}

/// Un valor de campo personalizado listo para mostrar o editar.
class DetailValue {
  const DetailValue({
    required this.fieldId,
    required this.label,
    required this.type,
    required this.value,
    this.unit,
  });

  final String fieldId;
  final String label;
  final FieldType type;
  final Object value; // double, bool, DateTime o String
  final String? unit;
}

class EntryDetail {
  const EntryDetail({
    required this.id,
    required this.logId,
    required this.title,
    required this.notes,
    required this.occurredAt,
    required this.tags,
    required this.values,
    required this.attachments,
    this.location,
  });

  final String id;
  final String logId;
  final String title;
  final String notes;
  final DateTime occurredAt;
  final List<String> tags;
  final List<DetailValue> values;
  final List<AttachmentModel> attachments;
  final GeoPoint? location;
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
      final tagsByEntry = <String, List<String>>{};
      for (final r in tagRows) {
        tagsByEntry
            .putIfAbsent(r.read(_db.entryTags.entryId)!, () => [])
            .add(r.read(_db.tags.name)!);
      }

      final attRows = await (_db.select(_db.attachments)
            ..where((t) => t.entryId.isIn(ids))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();
      final photoCount = <String, int>{};
      final firstThumb = <String, String>{};
      for (final a in attRows) {
        photoCount[a.entryId] = (photoCount[a.entryId] ?? 0) + 1;
        firstThumb.putIfAbsent(
            a.entryId, () => a.thumbRelativePath ?? a.relativePath);
      }

      return [
        for (final r in rows)
          EntryListItem(
            id: r.id,
            title: r.title,
            notes: r.notesMd,
            occurredAt: r.occurredAt,
            tags: tagsByEntry[r.id] ?? const [],
            photoCount: photoCount[r.id] ?? 0,
            hasLocation: r.latitude != null && r.longitude != null,
            firstThumb: firstThumb[r.id],
          ),
      ];
    });
  }

  /// Todo el contenido de una entrada para la pantalla de detalle.
  Future<EntryDetail?> loadDetail(String entryId) async {
    final e = await (_db.select(_db.entries)
          ..where((t) => t.id.equals(entryId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (e == null) return null;

    final fieldRows = await (_db.select(_db.logFields)
          ..where((t) => t.logId.equals(e.logId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    final valueRows = await (_db.select(_db.entryFieldValues)
          ..where((t) => t.entryId.equals(entryId)))
        .get();
    final byField = {for (final v in valueRows) v.fieldId: v};

    final values = <DetailValue>[];
    for (final f in fieldRows) {
      final v = byField[f.id];
      if (v == null) continue;

      final Object? value = switch (f.type) {
        FieldType.number => v.valueNum,
        FieldType.checkbox => v.valueBool,
        FieldType.datetime => v.valueDate,
        _ => v.valueText,
      };
      if (value == null || (value is String && value.isEmpty)) continue;

      values.add(DetailValue(
        fieldId: f.id,
        label: f.label,
        type: f.type,
        value: value,
        unit: f.unit,
      ));
    }

    final tagRows = await (_db.select(_db.tags).join([
      innerJoin(_db.entryTags, _db.entryTags.tagId.equalsExp(_db.tags.id)),
    ])
          ..where(_db.entryTags.entryId.equals(entryId)))
        .get();
    final tags = tagRows.map((r) => r.read(_db.tags.name)!).toList();

    final attRows = await (_db.select(_db.attachments)
          ..where((t) => t.entryId.equals(entryId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();

    return EntryDetail(
      id: e.id,
      logId: e.logId,
      title: e.title,
      notes: e.notesMd,
      occurredAt: e.occurredAt,
      tags: tags,
      values: values,
      attachments: [
        for (final a in attRows)
          AttachmentModel(
            id: a.id,
            path: a.relativePath,
            thumbPath: a.thumbRelativePath,
            mimeType: a.mimeType,
            sizeBytes: a.sizeBytes,
            width: a.width,
            height: a.height,
          ),
      ],
      location: (e.latitude != null && e.longitude != null)
          ? GeoPoint(
              latitude: e.latitude!,
              longitude: e.longitude!,
              altitude: e.altitude,
              accuracy: e.accuracy,
            )
          : null,
    );
  }

  /// Etiquetas existentes (para sugerirlas al escribir una entrada).
  Future<List<String>> recentTagNames({int limit = 20}) async {
    final rows = await (_db.select(_db.tags)
          ..orderBy([(t) => OrderingTerm.asc(t.name)])
          ..limit(limit))
        .get();
    return rows.map((t) => t.name).toList();
  }

  /// Crea la entrada con valores, etiquetas, ubicación y fotos, todo o nada.
  ///
  /// [values]: fieldId -> valor ya tipado
  /// (double, bool, DateTime o String según el tipo del campo).
  Future<String> create({
    String? id,
    required String logId,
    required DateTime occurredAt,
    required String title,
    required String notes,
    required List<String> tags,
    required Map<String, FieldType> fieldTypes,
    required Map<String, Object?> values,
    GeoPoint? location,
    List<StoredPhoto> photos = const [],
  }) {
    final entryId = id ?? newId();
    final now = DateTime.now().toUtc();

    return _db.transaction(() async {
      await _db.into(_db.entries).insert(
            EntriesCompanion.insert(
              id: entryId,
              logId: logId,
              occurredAt: occurredAt.toUtc(),
              createdAt: now,
              updatedAt: now,
              title: Value(title.trim()),
              notesMd: Value(notes.trim()),
              latitude: Value(location?.latitude),
              longitude: Value(location?.longitude),
              altitude: Value(location?.altitude),
              accuracy: Value(location?.accuracy),
            ),
          );

      for (final kv in values.entries) {
        final type = fieldTypes[kv.key];
        final v = kv.value;
        if (type == null || v == null) continue;

        final companion = switch (type) {
          FieldType.number => EntryFieldValuesCompanion.insert(
              entryId: entryId, fieldId: kv.key, valueNum: Value(v as double)),
          FieldType.checkbox => EntryFieldValuesCompanion.insert(
              entryId: entryId, fieldId: kv.key, valueBool: Value(v as bool)),
          FieldType.datetime => EntryFieldValuesCompanion.insert(
              entryId: entryId,
              fieldId: kv.key,
              valueDate: Value((v as DateTime).toUtc())),
          _ => EntryFieldValuesCompanion.insert(
              entryId: entryId,
              fieldId: kv.key,
              valueText: Value(v.toString())),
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
              EntryTagsCompanion.insert(entryId: entryId, tagId: tagId),
              mode: InsertMode.insertOrIgnore,
            );
      }

      for (final ph in photos) {
        await _db.into(_db.attachments).insert(
              AttachmentsCompanion.insert(
                id: ph.id,
                entryId: entryId,
                relativePath: ph.path,
                createdAt: now,
                thumbRelativePath: Value(ph.thumbPath),
                sizeBytes: Value(ph.sizeBytes),
                width: Value(ph.width),
                height: Value(ph.height),
              ),
            );
      }

      return entryId;
    });
  }

  /// Borrado lógico.
  Future<void> softDelete(String entryId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.entries)..where((t) => t.id.equals(entryId)))
        .write(EntriesCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }

    /// Actualiza una entrada existente, todo o nada.
  /// Devuelve las rutas de las fotos quitadas para borrar sus archivos.
  Future<List<String>> update({
    required String entryId,
    required DateTime occurredAt,
    required String title,
    required String notes,
    required List<String> tags,
    required Map<String, FieldType> fieldTypes,
    required Map<String, Object?> values,
    GeoPoint? location,
    List<StoredPhoto> newPhotos = const [],
    List<String> removedAttachmentIds = const [],
  }) {
    final now = DateTime.now().toUtc();

    return _db.transaction(() async {
      await (_db.update(_db.entries)..where((t) => t.id.equals(entryId)))
          .write(EntriesCompanion(
        occurredAt: Value(occurredAt.toUtc()),
        title: Value(title.trim()),
        notesMd: Value(notes.trim()),
        latitude: Value(location?.latitude),
        longitude: Value(location?.longitude),
        altitude: Value(location?.altitude),
        accuracy: Value(location?.accuracy),
        updatedAt: Value(now),
      ));

      // Solo se reemplazan los valores de campos que siguen existiendo;
      // los de campos eliminados se conservan.
      await (_db.delete(_db.entryFieldValues)
            ..where((t) =>
                t.entryId.equals(entryId) &
                t.fieldId.isIn(fieldTypes.keys.toList())))
          .go();
      await _insertValues(entryId, fieldTypes, values);

      await (_db.delete(_db.entryTags)
            ..where((t) => t.entryId.equals(entryId)))
          .go();
      await _insertTags(entryId, tags);

      final removedPaths = <String>[];
      if (removedAttachmentIds.isNotEmpty) {
        final rows = await (_db.select(_db.attachments)
              ..where((t) =>
                  t.entryId.equals(entryId) &
                  t.id.isIn(removedAttachmentIds)))
            .get();
        for (final a in rows) {
          removedPaths.add(a.relativePath);
          if (a.thumbRelativePath != null) {
            removedPaths.add(a.thumbRelativePath!);
          }
        }
        await (_db.delete(_db.attachments)
              ..where((t) =>
                  t.entryId.equals(entryId) &
                  t.id.isIn(removedAttachmentIds)))
            .go();
      }

      for (final ph in newPhotos) {
        await _db.into(_db.attachments).insert(
              AttachmentsCompanion.insert(
                id: ph.id,
                entryId: entryId,
                relativePath: ph.path,
                createdAt: now,
                thumbRelativePath: Value(ph.thumbPath),
                sizeBytes: Value(ph.sizeBytes),
                width: Value(ph.width),
                height: Value(ph.height),
              ),
            );
      }

      return removedPaths;
    });
  }

  Future<void> _insertValues(
    String entryId,
    Map<String, FieldType> fieldTypes,
    Map<String, Object?> values,
  ) async {
    for (final kv in values.entries) {
      final type = fieldTypes[kv.key];
      final v = kv.value;
      if (type == null || v == null) continue;

      final companion = switch (type) {
        FieldType.number => EntryFieldValuesCompanion.insert(
            entryId: entryId, fieldId: kv.key, valueNum: Value(v as double)),
        FieldType.checkbox => EntryFieldValuesCompanion.insert(
            entryId: entryId, fieldId: kv.key, valueBool: Value(v as bool)),
        FieldType.datetime => EntryFieldValuesCompanion.insert(
            entryId: entryId,
            fieldId: kv.key,
            valueDate: Value((v as DateTime).toUtc())),
        _ => EntryFieldValuesCompanion.insert(
            entryId: entryId, fieldId: kv.key, valueText: Value(v.toString())),
      };
      await _db.into(_db.entryFieldValues).insert(companion);
    }
  }

  Future<void> _insertTags(String entryId, List<String> tags) async {
    final seen = <String>{};
    for (final raw in tags) {
      var name = raw.trim().replaceFirst(RegExp(r'^#+'), '').toLowerCase();
      if (name.length > 40) name = name.substring(0, 40);
      if (name.isEmpty || !seen.add(name)) continue;

      final tagId = await _tagId(name);
      await _db.into(_db.entryTags).insert(
            EntryTagsCompanion.insert(entryId: entryId, tagId: tagId),
            mode: InsertMode.insertOrIgnore,
          );
    }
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