import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'quick_entry.dart';

import '../../../core/theme/log_icons.dart';
import '../../../core/theme/tactical_theme.dart';
import '../data/log_providers.dart';
import '../data/log_repository.dart';
import 'new_log_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(logSummariesProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'TACTICAL LOG',
          style: TacticalTheme.mono(
              size: 16, weight: FontWeight.w700, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Buscar',
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: 'Respaldos',
            onPressed: () => context.push('/backup'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ajustes',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: logs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) => items.isEmpty
            ? const _EmptyState()
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _LogTile(item: items[i]),
              ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'new_log',
            tooltip: 'Nueva bitácora',
            onPressed: () => showNewLogSheet(context),
            child: const Icon(Icons.create_new_folder_outlined),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'quick_entry',
            onPressed: () => showQuickEntry(context, logs.value ?? const []),
            icon: const Icon(Icons.bolt),
            label: Text('ENTRADA RÁPIDA',
                style: TacticalTheme.mono(weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.item});

  final LogSummary item;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = Color(item.accentColor);
    final last = item.lastEntryAt == null
        ? '—'
        : DateFormat('yyyy-MM-dd HH:mm').format(item.lastEntryAt!.toLocal());

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: cs.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/log/${item.id}'), // La vista de entradas llega en la parte C.
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(iconFor(item.icon), color: accent, size: 26),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            if (item.description != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                item.description!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 13, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            item.entryCount.toString().padLeft(3, '0'),
                            style: TacticalTheme.mono(
                                size: 18, weight: FontWeight.w700, color: accent),
                          ),
                          const SizedBox(height: 2),
                          Text(last,
                              style: TacticalTheme.mono(
                                  size: 11, color: cs.onSurfaceVariant)),
                        ],
                      ),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.folder_open_outlined, size: 48, color: cs.onSurfaceVariant),
          const SizedBox(height: 12),
          Text('SIN BITÁCORAS',
              style: TacticalTheme.mono(
                  size: 14, weight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 6),
          Text('Crea la primera con el botón de abajo.',
              style: TextStyle(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}