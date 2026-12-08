import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/providers.dart';
import 'backup_exporter.dart';
import 'backup_importer.dart';

final backupExporterProvider = Provider<BackupExporter>(
  (ref) => BackupExporter(ref.watch(databaseProvider)),
);

final backupImporterProvider = Provider<BackupImporter>(
  (ref) => BackupImporter(ref.watch(databaseProvider)),
);