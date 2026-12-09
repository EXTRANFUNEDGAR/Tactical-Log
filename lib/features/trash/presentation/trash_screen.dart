import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/log_icons.dart';
import '../../../core/theme/tactical_theme.dart';
import '../../settings/data/storage_service.dart';
import '../data/trash_repository.dart';

final _fmt = DateFormat('yyyy-MM-dd HH:mm');

class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final logs = ref.watch(trashedLogsProvider);
    final entries = ref.watch(trashedEntriesProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text('PAPELERA',
              style: TacticalTheme.mono(
                  size: 16, weight: FontWeight.w700, letterSpacing: 2)),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Vaciar papelera',
              onPressed: () => _emptyAll(context, ref),
            ),
          ],
          bottom: TabBar(
            labelStyle: TacticalTheme.mono(
                size: 12, weight: FontWeight.w700, letterSpacing: 1),
            tabs: [
              Tab(text: 'BITÁCORAS (${logs.value?.length ?? 0})'),
              Tab(text: 'ENTRADAS (${entries.value?.length ?? 0})'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Lo eliminado se conserva aquí hasta que lo borres para siempre.',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _LogsTab(logs: logs),
                  _EntriesTab(entries: entries),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

    Future<void> _emptyAll(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: '¿Vaciar la papelera?',
      body: 'Se borrarán definitivamente todas las entradas, bitácoras y '
          'campos eliminados, junto con sus fotos. No se puede deshacer.',
      action: 'Vaciar',
    );
    if (!ok || !context.mounted) return;

    final service = ref.read(storageServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await service.emptyTrash();
      messenger.showSnackBar(
          const SnackBar(content: Text('Papelera vaciada.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo vaciar: $e')));
    }
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action)),
      ],
    ),
  );
  return ok == true;
}

// ---------------------------------------------------------------- bitácoras

class _LogsTab extends ConsumerWidget {
  const _LogsTab({required this.logs});

  final AsyncValue<List<TrashedLog>> logs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(trashRepositoryProvider);

    return logs.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (items) {
        if (items.isEmpty) {
          return const _Empty('Sin bitácoras eliminadas.');
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final l = items[i];
            return _TrashTile(
              icon: iconFor(l.icon),
              color: Color(l.accentColor),
              title: l.name,
              subtitle:
                  '${l.entryCount.toString().padLeft(3, '0')} ENTRADAS',
              meta: 'ELIMINADA ${_fmt.format(l.deletedAt.toLocal())}',
              onRestore: () async {
                final messenger = ScaffoldMessenger.of(context);
                await repo.restoreLog(l.id);
                messenger.showSnackBar(SnackBar(
                    content: Text('Bitácora "${l.name}" restaurada.')));
              },
              onPurge: () async {
                final ok = await _confirm(
                  context,
                  title: '¿Eliminar para siempre?',
                  body: 'La bitácora "${l.name}" y todas sus entradas y '
                      'fotos se borrarán definitivamente.',
                  action: 'Eliminar',
                );
                if (ok) await repo.purgeLog(l.id);
              },
            );
          },
        );
      },
    );
  }
}

// ----------------------------------------------------------------- entradas

class _EntriesTab extends ConsumerWidget {
  const _EntriesTab({required this.entries});

  final AsyncValue<List<TrashedEntry>> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(trashRepositoryProvider);

    return entries.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (items) {
        if (items.isEmpty) {
          return const _Empty('Sin entradas eliminadas.');
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final e = items[i];
            return _TrashTile(
              icon: Icons.article_outlined,
              color: Color(e.logColor),
              title: e.title.isEmpty ? 'Sin título' : e.title,
              subtitle:
                  '${e.logName} · ${_fmt.format(e.occurredAt.toLocal())}',
              meta: 'ELIMINADA ${_fmt.format(e.deletedAt.toLocal())}',
              onRestore: () async {
                final messenger = ScaffoldMessenger.of(context);
                await repo.restoreEntry(e.id);
                messenger.showSnackBar(
                    const SnackBar(content: Text('Entrada restaurada.')));
              },
              onPurge: () async {
                final ok = await _confirm(
                  context,
                  title: '¿Eliminar para siempre?',
                  body: 'La entrada y sus fotos se borrarán definitivamente.',
                  action: 'Eliminar',
                );
                if (ok) await repo.purgeEntry(e.id);
              },
            );
          },
        );
      },
    );
  }
}

// ------------------------------------------------------------------ piezas

class _TrashTile extends StatelessWidget {
  const _TrashTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.onRestore,
    required this.onPurge,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String meta;
  final VoidCallback onRestore;
  final VoidCallback onPurge;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TacticalTheme.mono(
                        size: 11, color: cs.onSurfaceVariant)),
                Text(meta,
                    style: TacticalTheme.mono(
                        size: 10, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Restaurar',
            color: cs.primary,
            onPressed: onRestore,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever_outlined),
            tooltip: 'Eliminar para siempre',
            color: cs.error,
            onPressed: onPurge,
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_outline, size: 48, color: cs.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(text, style: TextStyle(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}