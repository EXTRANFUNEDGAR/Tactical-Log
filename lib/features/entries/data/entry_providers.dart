import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/providers.dart';
import 'entry_repository.dart';
import 'location_service.dart';
import 'photo_service.dart';

final entryRepositoryProvider = Provider<EntryRepository>(
  (ref) => EntryRepository(ref.watch(databaseProvider)),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final photoServiceProvider = Provider<PhotoService>(
  (ref) => PhotoService(),
);

final logEntriesProvider =
    StreamProvider.family<List<EntryListItem>, String>((ref, logId) {
  return ref.watch(entryRepositoryProvider).watchEntries(logId);
});

final entryDetailProvider =
    FutureProvider.autoDispose.family<EntryDetail?, String>((ref, entryId) {
  return ref.watch(entryRepositoryProvider).loadDetail(entryId);
});

final allTagsProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(entryRepositoryProvider).recentTagNames(),
);