import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/tactical_theme.dart';
import '../../../core/utils/uuid_gen.dart';
import '../data/field_providers.dart';
import '../domain/log_model.dart';
import 'field_type_ui.dart';

/// Abre el editor. Si [existing] viene, edita ese campo; si no, crea uno nuevo.
Future<void> showFieldEditor(
  BuildContext context, {
  required String logId,
  required int nextOrder,
  FieldDef? existing,
}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FieldEditorSheet(
        logId: logId,
        nextOrder: nextOrder,
        existing: existing,
      ),
    );

class _FieldEditorSheet extends ConsumerStatefulWidget {
  const _FieldEditorSheet({
    required this.logId,
    required this.nextOrder,
    this.existing,
  });

  final String logId;
  final int nextOrder;
  final FieldDef? existing;

  @override
  ConsumerState<_FieldEditorSheet> createState() => _FieldEditorSheetState();
}

class _FieldEditorSheetState extends ConsumerState<_FieldEditorSheet> {
  late final TextEditingController _label;
  late final TextEditingController _unit;
  late final TextEditingController _options;
  late FieldType _type;
  late bool _required;
  String? _error;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _label = TextEditingController(text: e?.label ?? '');
    _unit = TextEditingController(text: e?.unit ?? '');
    _options = TextEditingController(text: e?.options.join('\n') ?? '');
    _type = e == null ? FieldType.text : fieldTypeFrom(e.type);
    _required = e?.isRequired ?? false;
  }

  @override
  void dispose() {
    _label.dispose();
    _unit.dispose();
    _options.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final label = _label.text.trim();
    if (label.isEmpty) {
      setState(() => _error = 'Escribe un nombre para el campo.');
      return;
    }

    final options = _options.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();

    if (_type == FieldType.select && options.length < 2) {
      setState(() => _error = 'Un selector necesita al menos 2 opciones.');
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });

    final unit = _unit.text.trim();

    final field = FieldDef(
      id: widget.existing?.id ?? newId(),
      label: label,
      type: _type.name,
      unit: (_type == FieldType.number && unit.isNotEmpty) ? unit : null,
      options: _type == FieldType.select ? options : const [],
      isRequired: _required,
      sortOrder: widget.existing?.sortOrder ?? widget.nextOrder,
    );

    await ref.read(fieldRepositoryProvider).upsert(widget.logId, field);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_isEditing ? 'EDITAR CAMPO' : 'NUEVO CAMPO',
                style: TacticalTheme.mono(
                    size: 14, weight: FontWeight.w700, letterSpacing: 2)),
            const SizedBox(height: 16),
            TextField(
              controller: _label,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre del campo',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('TIPO',
                style: TacticalTheme.mono(size: 11, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in FieldType.values)
                  ChoiceChip(
                    avatar: Icon(fieldTypeIcon(t), size: 18),
                    label: Text(fieldTypeLabel(t)),
                    selected: _type == t,
                    // El tipo de un campo existente no se puede cambiar.
                    onSelected: _isEditing ? null : (_) => setState(() => _type = t),
                  ),
              ],
            ),
            if (_isEditing)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'El tipo no se puede cambiar en un campo existente.',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ),
            if (_type == FieldType.number) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _unit,
                decoration: const InputDecoration(
                  labelText: 'Unidad (kg, °C, km…) — opcional',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            if (_type == FieldType.select) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _options,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Opciones (una por línea)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Obligatorio'),
              value: _required,
              onChanged: (v) => setState(() => _required = v),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_error!, style: TextStyle(color: cs.error)),
              ),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text('GUARDAR',
                    style: TacticalTheme.mono(
                        weight: FontWeight.w700, letterSpacing: 2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}