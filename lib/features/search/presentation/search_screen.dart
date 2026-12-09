import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/tactical_theme.dart';
import '../../../core/utils/text_search.dart';
import '../data/search_repository.dart';

final _fmt = DateFormat('yyyy-MM-dd HH:mm');

const _maxResults = 100;

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<SearchDoc> _filter(List<SearchDoc> docs) {
    final terms = normalizeText(_query)
        .split(RegExp(r'\s+'))
        .map((t) => t.replaceFirst(RegExp(r'^#+'), ''))
        .where((t) => t.isNotEmpty)
        .toList();

    if (terms.isEmpty) return const [];
    return docs
        .where((d) => terms.every((t) => d.haystack.contains(t)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final corpus = ref.watch(searchCorpusProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Buscar en todas las bitácoras…',
            border: InputBorder.none,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
      ),
      body: corpus.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (docs) {
          if (_query.trim().isEmpty) {
            return _Message(
              icon: Icons.search,
              text:
                  '${docs.length} entradas disponibles.\nEscribe para buscar.',
            );
          }

          final results = _filter(docs);
          if (results.isEmpty) {
            return const _Message(
              icon: Icons.search_off,
              text: 'Sin resultados.',
            );
          }

          final shown = results.take(_maxResults).toList();

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            itemCount: shown.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Text(
                  results.length > _maxResults
                      ? 'MOSTRANDO $_maxResults DE ${results.length}'
                      : '${results.length} RESULTADOS',
                  style: TacticalTheme.mono(
                      size: 11, color: cs.onSurfaceVariant, letterSpacing: 2),
                );
              }
              final d = shown[i - 1];
              return _ResultTile(
                doc: d,
                onTap: () => context.push('/log/${d.logId}/entry/${d.id}'),
              );
            },
          );
        },
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.doc, required this.onTap});

  final SearchDoc doc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = Color(doc.logColor);

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: cs.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              doc.logName.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TacticalTheme.mono(
                                  size: 10,
                                  weight: FontWeight.w700,
                                  color: accent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(_fmt.format(doc.occurredAt.toLocal()),
                              style: TacticalTheme.mono(
                                  size: 10, color: cs.onSurfaceVariant)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doc.title.isEmpty ? 'Sin título' : doc.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: doc.title.isEmpty ? cs.onSurfaceVariant : null,
                        ),
                      ),
                      if (doc.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(doc.notes,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13, color: cs.onSurfaceVariant)),
                      ],
                      if (doc.tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final t in doc.tags)
                              Text('#$t',
                                  style: TacticalTheme.mono(
                                      size: 11, color: accent)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: cs.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}