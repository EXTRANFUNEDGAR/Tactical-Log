import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/tactical_theme.dart';
import '../data/entry_providers.dart';
import '../data/entry_repository.dart';
import 'geo_format.dart';
import 'local_image.dart';
import 'photo_viewer_screen.dart';

final _fmt = DateFormat('yyyy-MM-dd HH:mm');

class EntryDetailScreen extends ConsumerWidget {
  const EntryDetailScreen({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(entryDetailProvider(entryId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('ENTRADA',
            style: TacticalTheme.mono(
                size: 16, weight: FontWeight.w700, letterSpacing: 2)),
        actions: [
          if (detail.value != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar',
              onPressed: () => context
                  .push('/log/${detail.value!.logId}/entry/$entryId/edit'),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar',
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (d) => d == null
            ? const Center(child: Text('Entrada no encontrada.'))
            : _DetailBody(detail: d),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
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
    if (ok != true) return;

    await ref.read(entryRepositoryProvider).softDelete(entryId);
    if (context.mounted) context.pop();
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail});

  final EntryDetail detail;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(_fmt.format(d.occurredAt.toLocal()),
            style: TacticalTheme.mono(size: 13, color: cs.onSurfaceVariant)),
        const SizedBox(height: 6),
        Text(
          d.title.isEmpty ? 'Sin título' : d.title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: d.title.isEmpty ? cs.onSurfaceVariant : null,
          ),
        ),
        if (d.tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: [
              for (final t in d.tags)
                Text('#$t',
                    style: TacticalTheme.mono(size: 12, color: cs.primary)),
            ],
          ),
        ],
        if (d.notes.isNotEmpty) ...[
          const _Section('NOTAS'),
          MarkdownBody(data: d.notes, selectable: true),
        ],
        if (d.values.isNotEmpty) ...[
          const _Section('CAMPOS'),
          for (final v in d.values) _ValueRow(value: v),
        ],
        if (d.location != null) ...[
          const _Section('UBICACIÓN'),
          _CopyRow(
            text: formatCoords(d.location!.latitude, d.location!.longitude),
            meta: formatGeoMeta(d.location!),
          ),
        ],
        if (d.attachments.isNotEmpty) ...[
          const _Section('FOTOS'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < d.attachments.length; i++)
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PhotoViewerScreen(
                        paths: [for (final a in d.attachments) a.path],
                        initialIndex: i,
                      ),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LocalImage(
                      d.attachments[i].thumbPath ?? d.attachments[i].path,
                      width: 104,
                      height: 104,
                      cacheWidth: 260,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 10),
      child: Text(text,
          style: TacticalTheme.mono(
              size: 11,
              letterSpacing: 2,
              color: Theme.of(context).colorScheme.onSurfaceVariant)),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.value});

  final DetailValue value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final v = value;
    final isMono = v.type == FieldType.number ||
        v.type == FieldType.datetime ||
        v.type == FieldType.gps;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(v.label,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          const SizedBox(height: 2),
          if (v.type == FieldType.gps)
            _CopyRow(text: v.value.toString())
          else
            Text(_display(v),
                style: isMono
                    ? TacticalTheme.mono(size: 16)
                    : const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  String _display(DetailValue v) {
    final val = v.value;
    switch (v.type) {
      case FieldType.number:
        final n = val as double;
        final s = n == n.roundToDouble() ? n.toInt().toString() : n.toString();
        return v.unit == null ? s : '$s ${v.unit}';
      case FieldType.checkbox:
        return (val as bool) ? 'Sí' : 'No';
      case FieldType.datetime:
        return _fmt.format((val as DateTime).toLocal());
      default:
        return val.toString();
    }
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.text, this.meta});

  final String text;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.place_outlined, size: 20, color: cs.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: TacticalTheme.mono(size: 16)),
              if (meta != null && meta!.isNotEmpty)
                Text(meta!,
                    style: TacticalTheme.mono(
                        size: 11, color: cs.onSurfaceVariant)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy, size: 20),
          tooltip: 'Copiar',
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coordenadas copiadas')),
              );
            }
          },
        ),
      ],
    );
  }
}