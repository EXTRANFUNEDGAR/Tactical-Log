import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../entries/presentation/local_image.dart';

import '../../../core/theme/tactical_theme.dart';
import '../../entries/data/entry_providers.dart';
import '../../entries/data/entry_repository.dart';
import '../data/log_providers.dart';

class LogScreen extends ConsumerWidget {
  const LogScreen({super.key, required this.logId});

  final String logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final log = ref
        .watch(logSummariesProvider)
        .value
        ?.where((l) => l.id == logId)
        .firstOrNull;
    final accent = Color(log?.accentColor ?? 0xFF9DB56B);
    final entries = ref.watch(logEntriesProvider(logId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(log?.name ?? '…',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Campos',
            onPressed: () => context.push('/log/$logId/fields'),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'delete') await _confirmDeleteLog(context, ref);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('Eliminar bitácora')),
            ],
          ),
        ],
      ),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_note, size: 48, color: cs.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('SIN ENTRADAS',
                      style: TacticalTheme.mono(
                          size: 14, weight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 6),
                  Text('Registra la primera con el botón de abajo.',
                      style: TextStyle(color: cs.onSurfaceVariant)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            itemCount: items.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    '${items.length.toString().padLeft(3, '0')} ENTRADAS',
                    style: TacticalTheme.mono(
                        size: 11, color: cs.onSurfaceVariant, letterSpacing: 2),
                  ),
                );
              }
              final item = items[i - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Dismissible(
                  key: ValueKey(item.id),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => _confirmDeleteEntry(context),
                  onDismissed: (_) =>
                      ref.read(entryRepositoryProvider).softDelete(item.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: cs.error.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.delete_outline, color: cs.error),
                  ),
                  child: _EntryTile(
                    item: item,
                    accent: accent,
                    onTap: () =>
                        context.push('/log/$logId/entry/${item.id}'),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/log/$logId/new'),
        icon: const Icon(Icons.add),
        label: Text('NUEVA ENTRADA',
            style: TacticalTheme.mono(weight: FontWeight.w700)),
      ),
    );
  }

  Future<bool> _confirmDeleteEntry(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar entrada?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _confirmDeleteLog(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar bitácora?'),
        content: const Text('Dejará de mostrarse en la lista.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;

    await ref.read(logRepositoryProvider).softDelete(logId);
    if (context.mounted) context.pop();
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.item,
    required this.accent,
    required this.onTap,
  });

  final EntryListItem item;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final date =
        DateFormat('yyyy-MM-dd HH:mm').format(item.occurredAt.toLocal());
    final title = item.title.isNotEmpty ? item.title : 'Sin título';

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
                          Text(date,
                              style: TacticalTheme.mono(
                                  size: 11, color: cs.onSurfaceVariant)),
                          const SizedBox(width: 10),
                          if (item.hasLocation)
                            Icon(Icons.place_outlined,
                                size: 14, color: cs.onSurfaceVariant),
                          if (item.photoCount > 0) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.photo_outlined,
                                size: 14, color: cs.onSurfaceVariant),
                            const SizedBox(width: 2),
                            Text('${item.photoCount}',
                                style: TacticalTheme.mono(
                                    size: 11, color: cs.onSurfaceVariant)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color:
                                item.title.isEmpty ? cs.onSurfaceVariant : null,
                          )),
                      if (item.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(item.notes,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13, color: cs.onSurfaceVariant)),
                      ],
                      if (item.tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final t in item.tags)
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
              if (item.firstThumb != null)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LocalImage(
                      item.firstThumb!,
                      width: 64,
                      height: 64,
                      cacheWidth: 160,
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