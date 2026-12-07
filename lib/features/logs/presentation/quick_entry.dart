import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/log_icons.dart';
import '../../../core/theme/tactical_theme.dart';
import '../data/log_repository.dart';

/// Botón de entrada rápida: abre directamente el editor.
/// Con varias bitácoras, primero pregunta cuál (ordenadas por actividad).
Future<void> showQuickEntry(BuildContext context, List<LogSummary> logs) async {
  if (logs.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Crea primero una bitácora.')),
    );
    return;
  }

  if (logs.length == 1) {
    context.push('/log/${logs.first.id}/new');
    return;
  }

  final sorted = [...logs]..sort((a, b) {
      final x = a.lastEntryAt;
      final y = b.lastEntryAt;
      if (x == null && y == null) return 0;
      if (x == null) return 1;
      if (y == null) return -1;
      return y.compareTo(x);
    });

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('¿EN QUÉ BITÁCORA?',
                style: TacticalTheme.mono(
                    size: 13, weight: FontWeight.w700, letterSpacing: 2)),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final l in sorted)
                  ListTile(
                    leading: Icon(iconFor(l.icon), color: Color(l.accentColor)),
                    title: Text(l.name),
                    onTap: () {
                      Navigator.pop(ctx);
                      context.push('/log/${l.id}/new');
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}