import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/providers.dart';
import '../domain/log_model.dart';
import 'field_repository.dart';

final fieldRepositoryProvider = Provider<FieldRepository>(
  (ref) => FieldRepository(ref.watch(databaseProvider)),
);

/// Campos de una bitácora concreta (se le pasa el id de la bitácora).
final logFieldsProvider =
    StreamProvider.family<List<FieldDef>, String>((ref, logId) {
  return ref.watch(fieldRepositoryProvider).watchFields(logId);
});