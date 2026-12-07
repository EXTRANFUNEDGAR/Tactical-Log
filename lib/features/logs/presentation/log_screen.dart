import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tactical_theme.dart';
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
              if (v == 'delete') await _confirmDelete(context, ref);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('Eliminar bitácora')),
            ],
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Aquí aparecerán las entradas.\n(Parte C)',
            textAlign: TextAlign.center,
            style: TacticalTheme.mono(color: cs.onSurfaceVariant),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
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