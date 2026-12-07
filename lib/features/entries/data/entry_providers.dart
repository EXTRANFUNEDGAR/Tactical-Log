import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/providers.dart';
import 'entry_repository.dart';

final entryRepositoryProvider = Provider<EntryRepository>(
  (ref) => EntryRepository(ref.watch(databaseProvider)),
);

final logEntriesProvider =
    StreamProvider.family<List<EntryListItem>, String>((ref, logId) {
  return ref.watch(entryRepositoryProvider).watchEntries(logId);
});

final allTagsProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(entryRepositoryProvider).recentTagNames(),
);