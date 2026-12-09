import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/utils/text_search.dart';

/// Una entrada lista para buscar: se calcula el texto normalizado una vez.
class SearchDoc {
  const SearchDoc({
    required this.id,
    required this.logId,
    required this.logName,
    required this.logColor,
    required this.title,
    required this.notes,
    required this.occurredAt,
    required this.tags,
    required this.haystack,
  });

  final String id;
  final String logId;
  final String logName;
  final int logColor;
  final String title;
  final String notes;
  final DateTime occurredAt;
  final List<String> tags;
  final String haystack; // título + notas + etiquetas + textos, normalizado
}

class SearchRepository {
  SearchRepository(this._db);

  final AppDatabase _db;

  /// Todas las entradas activas de bitácoras activas, de la más reciente
  /// a la más antigua.
  Future<List<SearchDoc>> loadCorpus() async {
    final rows = await (_db.select(_db.entries).join([
      innerJoin(_db.logs, _db.logs.id.equalsExp(_db.entries.logId)),
    ])
          ..where(_db.entries.deletedAt.isNull() & _db.logs.deletedAt.isNull())
          ..orderBy([OrderingTerm.desc(_db.entries.occurredAt)]))
        .get();

    if (rows.isEmpty) return const [];

    // Etiquetas por entrada
    final tagRows = await _db.select(_db.entryTags).join([
      innerJoin(_db.tags, _db.tags.id.equalsExp(_db.entryTags.tagId)),
    ]).get();
    final tagsByEntry = <String, List<String>>{};
    for (final r in tagRows) {
      tagsByEntry
          .putIfAbsent(r.read(_db.entryTags.entryId)!, () => [])
          .add(r.read(_db.tags.name)!);
    }

    // Valores de texto por entrada (campos de texto y selectores)
    final textRows = await (_db.select(_db.entryFieldValues)
          ..where((v) => v.valueText.isNotNull()))
        .get();
    final textsByEntry = <String, StringBuffer>{};
    for (final v in textRows) {
      (textsByEntry[v.entryId] ??= StringBuffer()).write('${v.valueText} ');
    }

    return [
      for (final r in rows)
        _doc(
          r.readTable(_db.entries),
          r.readTable(_db.logs),
          tagsByEntry[r.readTable(_db.entries).id] ?? const [],
          textsByEntry[r.readTable(_db.entries).id]?.toString() ?? '',
        ),
    ];
  }

  SearchDoc _doc(
    Entry e,
    Log l,
    List<String> tags,
    String texts,
  ) =>
      SearchDoc(
        id: e.id,
        logId: e.logId,
        logName: l.name,
        logColor: l.accentColor,
        title: e.title,
        notes: e.notesMd,
        occurredAt: e.occurredAt,
        tags: tags,
        haystack: normalizeText(
          '${e.title}\n${e.notesMd}\n${tags.join(' ')}\n$texts',
        ),
      );
}

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(ref.watch(databaseProvider)),
);

/// Se vuelve a cargar cada vez que se abre la pantalla de búsqueda.
final searchCorpusProvider = FutureProvider.autoDispose<List<SearchDoc>>(
  (ref) => ref.watch(searchRepositoryProvider).loadCorpus(),
);