import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/storage/media_paths.dart';
import '../../../core/utils/uuid_gen.dart';
import '../../entries/domain/entry_model.dart';
import '../../logs/domain/log_model.dart';
import '../domain/backup_data.dart';
import '../domain/backup_manifest.dart';
import '../domain/merge_strategy.dart';
import 'backup_exporter.dart';

/// Error legible para mostrar al usuario.
class BackupFormatException implements Exception {
  BackupFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Un respaldo ya descomprimido en una carpeta temporal.
class OpenedBackup {
  OpenedBackup({required this.manifest, required this.data, required this.dir});

  final BackupManifest manifest;
  final BackupData data;
  final Directory dir;

  /// Borra la carpeta temporal. Llamar al terminar.
  Future<void> dispose() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}

class RestoreReport {
  int logs = 0;
  int entriesAdded = 0;
  int entriesSkipped = 0;
  int mediaMissing = 0;
}

class _Remapped {
  _Remapped(this.log, this.entries, this.pairs);
  final LogModel log;
  final List<EntryModel> entries;
  final List<(String, String)> pairs; // (ruta en el zip, ruta nueva)
}

class BackupImporter {
  BackupImporter(this._db);

  final AppDatabase _db;

  // ---------------------------------------------------------------- abrir

  /// Descomprime el .zip y lee manifest.json y data.json.
  Future<OpenedBackup> open(File zip) async {
    final tmp = await getTemporaryDirectory();
    final dir = Directory(p.join(tmp.path, 'restore_${newId()}'));
    await dir.create(recursive: true);

    try {
      await Future.sync(() => extractFileToDisk(zip.path, dir.path));

      final mf = File(p.join(dir.path, 'manifest.json'));
      final df = File(p.join(dir.path, 'data.json'));
      if (!await mf.exists() || !await df.exists()) {
        throw BackupFormatException(
            'El archivo no es un respaldo válido de Tactical Log.');
      }

      final manifest = BackupManifest.fromJson(
          jsonDecode(await mf.readAsString()) as Map<String, dynamic>);

      if (manifest.formatVersion > BackupExporter.formatVersion ||
          manifest.schemaVersion > _db.schemaVersion) {
        throw BackupFormatException(
            'Este respaldo fue creado con una versión más nueva de la app. '
            'Actualiza Tactical Log para poder restaurarlo.');
      }

      final data = BackupData.fromJson(
          jsonDecode(await df.readAsString()) as Map<String, dynamic>);

      return OpenedBackup(manifest: manifest, data: data, dir: dir);
    } catch (e) {
      if (await dir.exists()) await dir.delete(recursive: true);
      if (e is BackupFormatException) rethrow;
      throw BackupFormatException('No se pudo leer el respaldo: $e');
    }
  }

  /// IDs de las bitácoras que ya existen en este dispositivo
  /// (la pantalla de restauración los usa para sugerir una estrategia).
  Future<Set<String>> localLogIds() async {
    final rows =
        await (_db.select(_db.logs)..where((t) => t.deletedAt.isNull())).get();
    return rows.map((r) => r.id).toSet();
  }

  // ------------------------------------------------------------ restaurar

  /// [selection]: id de bitácora -> estrategia. Las que no estén, se omiten.
  Future<RestoreReport> restore(
    OpenedBackup backup,
    Map<String, MergeStrategy> selection,
  ) async {
    final report = RestoreReport();

    for (final sel in selection.entries) {
      final log = backup.data.logs.where((l) => l.id == sel.key).firstOrNull;
      if (log == null) continue;
      final entries =
          backup.data.entries.where((e) => e.logId == log.id).toList();

      switch (sel.value) {
        case MergeStrategy.merge:
          await _merge(backup, log, entries, report);
        case MergeStrategy.replace:
          await _replace(backup, log, entries, report);
        case MergeStrategy.duplicate:
          await _duplicate(backup, log, entries, report);
      }
      report.logs++;
    }
    return report;
  }

  Future<void> _merge(OpenedBackup b, LogModel log, List<EntryModel> entries,
      RestoreReport r) async {
    final added = <EntryModel>[];

    await _db.transaction(() async {
      final existing = await (_db.select(_db.logs)
            ..where((t) => t.id.equals(log.id)))
          .getSingleOrNull();

      if (existing == null) {
        await _insertLog(log);
      } else if (existing.deletedAt != null) {
        // Bitácora eliminada antes: se vuelve a crear desde cero.
        await (_db.delete(_db.logs)..where((t) => t.id.equals(log.id))).go();
        await _insertLog(log);
      } else {
        await _insertFields(log);
      }

      final localIds = (await (_db.select(_db.entries)
                ..where((t) => t.logId.equals(log.id)))
              .get())
          .map((e) => e.id)
          .toSet();

      for (final e in entries) {
        if (localIds.contains(e.id)) {
          r.entriesSkipped++;
          continue;
        }
        await _insertEntry(log, e);
        added.add(e);
        r.entriesAdded++;
      }
    });

    await _copyMedia(b, _identityPairs(added), r);
  }

  Future<void> _replace(OpenedBackup b, LogModel log, List<EntryModel> entries,
      RestoreReport r) async {
    await _db.transaction(() async {
      // Con claves foráneas activas, esto borra en cascada campos y entradas.
      await (_db.delete(_db.logs)..where((t) => t.id.equals(log.id))).go();
      await _insertLog(log);
      for (final e in entries) {
        await _insertEntry(log, e);
        r.entriesAdded++;
      }
    });

    final old = Directory(p.join((await MediaPaths.root()).path, log.id));
    if (await old.exists()) await old.delete(recursive: true);
    await _copyMedia(b, _identityPairs(entries), r);
  }

  Future<void> _duplicate(OpenedBackup b, LogModel log,
      List<EntryModel> entries, RestoreReport r) async {
    final m = _remap(log, entries);

    await _db.transaction(() async {
      await _insertLog(m.log);
      for (final e in m.entries) {
        await _insertEntry(m.log, e);
        r.entriesAdded++;
      }
    });

    await _copyMedia(b, m.pairs, r);
  }

  // ------------------------------------------------------------ utilidades

  /// Genera UUIDs nuevos para todo y ajusta rutas de fotos.
  _Remapped _remap(LogModel log, List<EntryModel> entries) {
    final now = DateTime.now().toUtc();
    final newLogId = newId();
    final fieldMap = {for (final f in log.fields) f.id: newId()};
    final pairs = <(String, String)>[];
    final newEntries = <EntryModel>[];

    for (final e in entries) {
      final newEntryId = newId();
      final atts = <AttachmentModel>[];

      for (final a in e.attachments) {
        final newAttId = newId();
        final path = '$newLogId/$newEntryId/$newAttId${p.extension(a.path)}';
        pairs.add((a.path, path));

        String? thumb;
        if (a.thumbPath != null) {
          thumb = '$newLogId/$newEntryId/thumbs/$newAttId'
              '${p.extension(a.thumbPath!)}';
          pairs.add((a.thumbPath!, thumb));
        }
        atts.add(a.copyWith(id: newAttId, path: path, thumbPath: thumb));
      }

      newEntries.add(e.copyWith(
        id: newEntryId,
        logId: newLogId,
        attachments: atts,
        values: {
          for (final kv in e.values.entries)
            (fieldMap[kv.key] ?? kv.key): kv.value,
        },
      ));
    }

    final newLog = log.copyWith(
      id: newLogId,
      name: '${log.name} (copia)',
      fields: [for (final f in log.fields) f.copyWith(id: fieldMap[f.id]!)],
      createdAt: now,
      updatedAt: now,
    );

    return _Remapped(newLog, newEntries, pairs);
  }

  List<(String, String)> _identityPairs(List<EntryModel> entries) => [
        for (final e in entries)
          for (final a in e.attachments) ...[
            (a.path, a.path),
            if (a.thumbPath != null) (a.thumbPath!, a.thumbPath!),
          ],
      ];

  Future<void> _copyMedia(
      OpenedBackup b, List<(String, String)> pairs, RestoreReport r) async {
    for (final (src, dst) in pairs) {
      if (!_isSafe(src) || !_isSafe(dst)) {
        r.mediaMissing++;
        continue;
      }
      final from = File(p.join(b.dir.path, 'media', src));
      if (!await from.exists()) {
        r.mediaMissing++;
        continue;
      }
      final to = await MediaPaths.fileFor(dst);
      await to.parent.create(recursive: true);
      await from.copy(to.path);
    }
  }

  /// Rechaza rutas absolutas o con ".." (un zip malicioso podría intentar
  /// escribir fuera de la carpeta de la app).
  bool _isSafe(String rel) =>
      !p.isAbsolute(rel) && !rel.split(RegExp(r'[\\/]')).contains('..');

  FieldType _typeOf(String s) => FieldType.values.asNameMap()[s] ?? FieldType.text;

  // ------------------------------------------------------- escritura en BD

  Future<void> _insertLog(LogModel log) async {
    await _db.into(_db.logs).insert(
          LogsCompanion.insert(
            id: log.id,
            name: log.name,
            createdAt: log.createdAt,
            updatedAt: log.updatedAt,
            icon: Value(log.icon),
            accentColor: Value(log.accentColor),
            description: Value(log.description),
          ),
        );
    await _insertFields(log);
  }

  Future<void> _insertFields(LogModel log) async {
    for (final f in log.fields) {
      await _db.into(_db.logFields).insert(
            LogFieldsCompanion.insert(
              id: f.id,
              logId: log.id,
              label: f.label,
              type: _typeOf(f.type),
              updatedAt: log.updatedAt,
              unit: Value(f.unit),
              optionsJson:
                  Value(f.options.isEmpty ? null : jsonEncode(f.options)),
              isRequired: Value(f.isRequired),
              sortOrder: Value(f.sortOrder),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Future<void> _insertEntry(LogModel log, EntryModel e) async {
    final types = {for (final f in log.fields) f.id: _typeOf(f.type)};

    await _db.into(_db.entries).insert(
          EntriesCompanion.insert(
            id: e.id,
            logId: e.logId,
            occurredAt: e.occurredAt,
            createdAt: e.createdAt,
            updatedAt: e.updatedAt,
            title: Value(e.title),
            notesMd: Value(e.notesMd),
            latitude: Value(e.location?.latitude),
            longitude: Value(e.location?.longitude),
            altitude: Value(e.location?.altitude),
            accuracy: Value(e.location?.accuracy),
          ),
          mode: InsertMode.insertOrIgnore,
        );

    for (final kv in e.values.entries) {
      final v = kv.value;
      final type = types[kv.key];
      if (v == null || type == null) continue;

      await _db.into(_db.entryFieldValues).insert(
            EntryFieldValuesCompanion.insert(
              entryId: e.id,
              fieldId: kv.key,
              valueText: Value(
                (type == FieldType.number ||
                        type == FieldType.checkbox ||
                        type == FieldType.datetime)
                    ? null
                    : v.toString(),
              ),
              valueNum:
                  Value(type == FieldType.number ? (v as num).toDouble() : null),
              valueBool: Value(type == FieldType.checkbox ? v as bool : null),
              valueDate: Value(type == FieldType.datetime
                  ? DateTime.parse(v as String)
                  : null),
            ),
            mode: InsertMode.insertOrReplace,
          );
    }

    for (final name in e.tags) {
      final tagId = await _tagId(name);
      await _db.into(_db.entryTags).insert(
            EntryTagsCompanion.insert(entryId: e.id, tagId: tagId),
            mode: InsertMode.insertOrIgnore,
          );
    }

    for (final a in e.attachments) {
      await _db.into(_db.attachments).insert(
            AttachmentsCompanion.insert(
              id: a.id,
              entryId: e.id,
              relativePath: a.path,
              createdAt: e.createdAt,
              thumbRelativePath: Value(a.thumbPath),
              mimeType: Value(a.mimeType),
              sizeBytes: Value(a.sizeBytes),
              width: Value(a.width),
              height: Value(a.height),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  /// Busca la etiqueta por nombre o la crea.
  Future<String> _tagId(String name) async {
    final n = name.trim().toLowerCase();
    final existing = await (_db.select(_db.tags)..where((t) => t.name.equals(n)))
        .getSingleOrNull();
    if (existing != null) return existing.id;

    final id = newId();
    await _db.into(_db.tags).insert(TagsCompanion.insert(id: id, name: n));
    return id;
  }
}