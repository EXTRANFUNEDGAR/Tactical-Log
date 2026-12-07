import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../../core/storage/media_paths.dart';
import '../../entries/domain/entry_model.dart';
import '../../logs/domain/log_model.dart';
import '../domain/backup_data.dart';
import '../domain/backup_manifest.dart';

class BackupExporter {
  BackupExporter(this._db);

  final AppDatabase _db;

  static const int formatVersion = 1;

  /// Lee de la base de datos las bitácoras indicadas y todas sus entradas.
  Future<BackupData> collect(List<String> logIds) async {
    final logRows = await (_db.select(_db.logs)
          ..where((t) => t.id.isIn(logIds) & t.deletedAt.isNull()))
        .get();

    final fieldTypes = <String, FieldType>{};
    final logs = <LogModel>[];

    for (final l in logRows) {
      final fieldRows = await (_db.select(_db.logFields)
            ..where((t) => t.logId.equals(l.id) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

      for (final f in fieldRows) {
        fieldTypes[f.id] = f.type;
      }

      logs.add(LogModel(
        id: l.id,
        name: l.name,
        icon: l.icon,
        accentColor: l.accentColor,
        description: l.description,
        fields: [
          for (final f in fieldRows)
            FieldDef(
              id: f.id,
              label: f.label,
              type: f.type.name,
              unit: f.unit,
              options: f.optionsJson == null
                  ? const []
                  : (jsonDecode(f.optionsJson!) as List).cast<String>(),
              isRequired: f.isRequired,
              sortOrder: f.sortOrder,
            ),
        ],
        createdAt: l.createdAt.toUtc(),
        updatedAt: l.updatedAt.toUtc(),
      ));
    }

    final entries = <EntryModel>[];

    for (final l in logRows) {
      final entryRows = await (_db.select(_db.entries)
            ..where((t) => t.logId.equals(l.id) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
          .get();

      for (final e in entryRows) {
        // Valores de campos personalizados
        final valueRows = await (_db.select(_db.entryFieldValues)
              ..where((t) => t.entryId.equals(e.id)))
            .get();
        final values = <String, dynamic>{};
        for (final v in valueRows) {
          switch (fieldTypes[v.fieldId]) {
            case null:
              break;
            case FieldType.number:
              values[v.fieldId] = v.valueNum;
            case FieldType.checkbox:
              values[v.fieldId] = v.valueBool;
            case FieldType.datetime:
              values[v.fieldId] = v.valueDate?.toUtc().toIso8601String();
            default:
              values[v.fieldId] = v.valueText;
          }
        }

        // Etiquetas
        final tagRows = await (_db.select(_db.tags).join([
          innerJoin(_db.entryTags, _db.entryTags.tagId.equalsExp(_db.tags.id)),
        ])
              ..where(_db.entryTags.entryId.equals(e.id)))
            .get();
        final tags = tagRows.map((r) => r.read(_db.tags.name)!).toList();

        // Adjuntos
        final attRows = await (_db.select(_db.attachments)
              ..where((t) => t.entryId.equals(e.id)))
            .get();

        entries.add(EntryModel(
          id: e.id,
          logId: e.logId,
          occurredAt: e.occurredAt.toUtc(),
          title: e.title,
          notesMd: e.notesMd,
          tags: tags,
          values: values,
          location: (e.latitude != null && e.longitude != null)
              ? GeoPoint(
                  latitude: e.latitude!,
                  longitude: e.longitude!,
                  altitude: e.altitude,
                  accuracy: e.accuracy,
                )
              : null,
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
          createdAt: e.createdAt.toUtc(),
          updatedAt: e.updatedAt.toUtc(),
        ));
      }
    }

    return BackupData(logs: logs, entries: entries);
  }

  /// Crea el .zip con manifest.json + data.json + media/ y devuelve el archivo.
  Future<File> createZip(List<String> logIds) async {
    final data = await collect(logIds);
    final info = await PackageInfo.fromPlatform();

    final manifest = BackupManifest(
      formatVersion: formatVersion,
      schemaVersion: _db.schemaVersion,
      createdAt: DateTime.now().toUtc(),
      deviceName: await _deviceName(),
      appVersion: info.version,
      logs: [
        for (final l in data.logs)
          ManifestLog(
            id: l.id,
            name: l.name,
            entryCount: data.entries.where((e) => e.logId == l.id).length,
            mediaBytes: data.entries
                .where((e) => e.logId == l.id)
                .expand((e) => e.attachments)
                .fold<int>(0, (sum, a) => sum + a.sizeBytes),
          ),
      ],
    );

    final tmp = await getTemporaryDirectory();
    final stamp = DateFormat('yyyy-MM-dd_HHmm').format(DateTime.now());
    final work =
        await Directory(p.join(tmp.path, 'backup_$stamp')).create(recursive: true);

    final manifestFile = File(p.join(work.path, 'manifest.json'));
    final dataFile = File(p.join(work.path, 'data.json'));
    await manifestFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(manifest.toJson()));
    await dataFile.writeAsString(jsonEncode(data.toJson()));

    final zipPath = p.join(tmp.path, 'TacticalLog_$stamp.zip');
    final encoder = ZipFileEncoder();
    encoder.create(zipPath);
    await encoder.addFile(manifestFile, 'manifest.json');
    await encoder.addFile(dataFile, 'data.json');

    for (final e in data.entries) {
      for (final a in e.attachments) {
        for (final rel in [a.path, a.thumbPath]) {
          if (rel == null) continue;
          final f = await MediaPaths.fileFor(rel);
          if (await f.exists()) {
            await encoder.addFile(f, 'media/$rel'); // si falta la foto, se omite
          }
        }
      }
    }

    await encoder.close();
    await work.delete(recursive: true);
    return File(zipPath);
  }

  Future<String> _deviceName() async {
    final plugin = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) return (await plugin.androidInfo).model;
      if (Platform.isIOS) return (await plugin.iosInfo).name;
      if (Platform.isWindows) return (await plugin.windowsInfo).computerName;
      if (Platform.isLinux) return (await plugin.linuxInfo).prettyName;
    } catch (_) {}
    return 'dispositivo';
  }
}