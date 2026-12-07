import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Una única instancia de la base de datos para toda la app.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});