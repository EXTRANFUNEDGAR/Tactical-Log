import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tactical_theme.dart';
import '../data/field_providers.dart';
import '../domain/log_model.dart';
import 'field_editor_sheet.dart';
import 'field_type_ui.dart';

class FieldsScreen extends ConsumerWidget {
  const FieldsScreen({super.key, required this.logId});

  final String logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fields = ref.watch(logFieldsProvider(logId));
    final count = fields.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('CAMPOS',
            style: TacticalTheme.mono(
                size: 16, weight: FontWeight.w700, letterSpacing: 2)),
      ),
      body: fields.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) => items.isEmpty
            ? const _EmptyFields()
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                buildDefaultDragHandles: false,
                itemCount: items.length,
                onReorderItem: (oldIndex, newIndex) {
                  final ids = items.map((f) => f.id).toList();
                  ids.insert(newIndex, ids.removeAt(oldIndex));
                  ref.read(fieldRepositoryProvider).reorder(ids);
                },
                itemBuilder: (context, i) => _FieldTile(
                  key: ValueKey(items[i].id),
                  field: items[i],
                  index: i,
                  onTap: () => showFieldEditor(
                    context,
                    logId: logId,
                    nextOrder: count,
                    existing: items[i],
                  ),
                  onDelete: () => _confirmDelete(context, ref, items[i]),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showFieldEditor(context, logId: logId, nextOrder: count),
        icon: const Icon(Icons.add),
        label: Text('CAMPO', style: TacticalTheme.mono(weight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, FieldDef field) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar campo?'),
        content: Text(
            '"${field.label}" dejará de mostrarse en esta bitácora. '
            'Los datos de entradas anteriores se conservan.'),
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
    if (ok == true) {
      await ref.read(fieldRepositoryProvider).softDelete(field.id);
    }
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({
    super.key,
    required this.field,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  final FieldDef field;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final type = fieldTypeFrom(field.type);

    final details = <String>[
      fieldTypeLabel(type),
      if (field.unit != null) field.unit!,
      if (field.options.isNotEmpty) '${field.options.length} opciones',
      if (field.isRequired) 'OBLIGATORIO',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: cs.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
            child: Row(
              children: [
                Icon(fieldTypeIcon(type), color: cs.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(field.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(details,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TacticalTheme.mono(
                              size: 11, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Eliminar',
                  onPressed: onDelete,
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child:
                        Icon(Icons.drag_handle, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFields extends StatelessWidget {
  const _EmptyFields();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune, size: 48, color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text('SIN CAMPOS',
                style: TacticalTheme.mono(
                    size: 14, weight: FontWeight.w700, letterSpacing: 2)),
            const SizedBox(height: 6),
            Text(
              'Los campos son opcionales: añade medidas, estados o '
              'coordenadas que quieras registrar en cada entrada.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}