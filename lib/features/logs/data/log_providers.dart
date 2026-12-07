import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/providers.dart';
import 'log_repository.dart';

final logRepositoryProvider = Provider<LogRepository>(
  (ref) => LogRepository(ref.watch(databaseProvider)),
);

final logSummariesProvider = StreamProvider<List<LogSummary>>(
  (ref) => ref.watch(logRepositoryProvider).watchSummaries(),
);