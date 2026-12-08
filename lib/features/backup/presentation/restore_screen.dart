import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/tactical_theme.dart';
import '../../../core/utils/format.dart';
import '../data/backup_importer.dart';
import '../data/backup_providers.dart';
import '../domain/merge_strategy.dart';

class RestoreScreen extends ConsumerStatefulWidget {
  const RestoreScreen({super.key, required this.backup});

  final OpenedBackup backup;

  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> {
  final _checked = <String>{};
  final _strategy = <String, MergeStrategy>{};
  Set<String> _local = {};
  bool _loaded = false;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    for (final l in widget.backup.manifest.logs) {
      _checked.add(l.id);
    }
    _loadLocal();
  }

  @override
  void dispose() {
    // Borra la carpeta temporal donde se descomprimió el respaldo.
    unawaited(widget.backup.dispose());
    super.dispose();
  }

  Future<void> _loadLocal() async {
    final ids = await ref.read(backupImporterProvider).localLogIds();
    if (!mounted) return;
    setState(() {
      _local = ids;
      _loaded = true;
    });
  }

  /// Si la bitácora no existe aquí, siempre se importa como nueva.
  MergeStrategy _strategyOf(String id) => _local.contains(id)
      ? (_strategy[id] ?? MergeStrategy.merge)
      : MergeStrategy.merge;

  Future<void> _restore() async {
    final manifest = widget.backup.manifest;
    final selection = {for (final id in _checked) id: _strategyOf(id)};
    if (selection.isEmpty) return;

    final replaced = [
      for (final l in manifest.logs)
        if (selection[l.id] == MergeStrategy.replace) l.name,
    ];

    if (replaced.isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('¿Reemplazar bitácoras?'),
          content: Text(
            'Se borrarán las entradas y fotos actuales de:\n\n'
            '${replaced.map((n) => '• $n').join('\n')}\n\n'
            'y se sustituirán por las del respaldo.',
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Reemplazar')),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }

    final importer = ref.read(backupImporterProvider);
    setState(() => _restoring = true);

    try {
      final r = await importer.restore(widget.backup, selection);
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Restauración completa'),
          content: Text(
            'Bitácoras procesadas: ${r.logs}\n'
            'Entradas agregadas: ${r.entriesAdded}\n'
            'Entradas que ya existían: ${r.entriesSkipped}\n'
            'Archivos de foto no encontrados: ${r.mediaMissing}',
            style: TacticalTheme.mono(size: 13),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _restoring = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo restaurar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = widget.backup.manifest;
    final canRestore = _loaded && !_restoring && _checked.isNotEmpty;

    return PopScope(
      canPop: !_restoring, // no salir mientras se restaura
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text('RESTAURAR',
              style: TacticalTheme.mono(
                  size: 16, weight: FontWeight.w700, letterSpacing: 2)),
          bottom: _restoring
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: const LinearProgressIndicator(minHeight: 3),
                )
              : null,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            // Datos del respaldo
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DefaultTextStyle(
                style: TacticalTheme.mono(size: 12, color: cs.onSurfaceVariant),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'FECHA    ${DateFormat('yyyy-MM-dd HH:mm').format(m.createdAt.toLocal())}'),
                    Text('DISPOSITIVO  ${m.deviceName}'),
                    Text('APP      v${m.appVersion}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bitácoras del respaldo
            for (final l in m.logs) ...[
              _LogCard(
                name: l.name,
                entryCount: l.entryCount,
                mediaBytes: l.mediaBytes,
                exists: _local.contains(l.id),
                checked: _checked.contains(l.id),
                strategy: _strategyOf(l.id),
                enabled: !_restoring,
                onChecked: (v) => setState(() {
                  if (v) {
                    _checked.add(l.id);
                  } else {
                    _checked.remove(l.id);
                  }
                }),
                onStrategy: (s) => setState(() => _strategy[l.id] = s),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: canRestore ? _restore : null,
                child: Text(
                  _restoring
                      ? 'RESTAURANDO…'
                      : 'RESTAURAR (${_checked.length})',
                  style: TacticalTheme.mono(
                      size: 14, weight: FontWeight.w700, letterSpacing: 2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  const _LogCard({
    required this.name,
    required this.entryCount,
    required this.mediaBytes,
    required this.exists,
    required this.checked,
    required this.strategy,
    required this.enabled,
    required this.onChecked,
    required this.onStrategy,
  });

  final String name;
  final int entryCount;
  final int mediaBytes;
  final bool exists;
  final bool checked;
  final MergeStrategy strategy;
  final bool enabled;
  final ValueChanged<bool> onChecked;
  final ValueChanged<MergeStrategy> onStrategy;

  String get _help => switch (strategy) {
        MergeStrategy.merge =>
          'Agrega solo las entradas que no tienes. No borra nada.',
        MergeStrategy.replace =>
          'Borra la bitácora actual (entradas y fotos) y la sustituye.',
        MergeStrategy.duplicate =>
          'La importa como una copia independiente.',
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 14, 12),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: checked ? cs.primary : cs.outline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: checked,
                onChanged: enabled ? (v) => onChecked(v ?? false) : null,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    Text(
                      '${entryCount.toString().padLeft(3, '0')} ENTRADAS · ${formatBytes(mediaBytes)}',
                      style: TacticalTheme.mono(
                          size: 11, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (exists)
                Text('YA EXISTE',
                    style: TacticalTheme.mono(
                        size: 10,
                        weight: FontWeight.w700,
                        color: cs.secondary)),
            ],
          ),
          if (checked && exists) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: SegmentedButton<MergeStrategy>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                      value: MergeStrategy.merge, label: Text('Fusionar')),
                  ButtonSegment(
                      value: MergeStrategy.replace, label: Text('Reemplazar')),
                  ButtonSegment(
                      value: MergeStrategy.duplicate, label: Text('Duplicar')),
                ],
                selected: {strategy},
                onSelectionChanged:
                    enabled ? (s) => onStrategy(s.first) : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 0, 0),
              child: Text(_help,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ),
          ] else if (checked)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 0, 0),
              child: Text('Se importará como bitácora nueva.',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ),
        ],
      ),
    );
  }
}