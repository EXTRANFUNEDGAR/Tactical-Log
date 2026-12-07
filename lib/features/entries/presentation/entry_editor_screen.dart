import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/tactical_theme.dart';
import '../../logs/data/field_providers.dart';
import '../../logs/domain/log_model.dart';
import '../../logs/presentation/field_type_ui.dart';
import '../data/entry_providers.dart';

final _fmt = DateFormat('yyyy-MM-dd HH:mm');

class EntryEditorScreen extends ConsumerStatefulWidget {
  const EntryEditorScreen({super.key, required this.logId});

  final String logId;

  @override
  ConsumerState<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends ConsumerState<EntryEditorScreen> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _tagInput = TextEditingController();
  final _tags = <String>[];

  /// Controladores de campos de texto y número, por id de campo.
  final _ctrls = <String, TextEditingController>{};

  /// Valores de selector, casilla y fecha/hora, por id de campo.
  final _values = <String, Object?>{};

  final _errors = <String>{};
  DateTime _occurredAt = DateTime.now();
  bool _saving = false;

  TextEditingController _ctrl(String fieldId) =>
      _ctrls.putIfAbsent(fieldId, TextEditingController.new);

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _tagInput.dispose();
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  void _addTag(String raw) {
    final t = raw.trim().replaceFirst(RegExp(r'^#+'), '').toLowerCase();
    _tagInput.clear();
    if (t.isEmpty || _tags.contains(t)) return;
    setState(() => _tags.add(t));
  }

  Future<void> _save(List<FieldDef> fields) async {
    if (_saving) return;

    _errors.clear();
    final types = <String, FieldType>{};
    final values = <String, Object?>{};

    for (final f in fields) {
      final type = fieldTypeFrom(f.type);
      types[f.id] = type;
      Object? v;

      switch (type) {
        case FieldType.text:
          {
            final s = _ctrl(f.id).text.trim();
            v = s.isEmpty ? null : s;
          }
        case FieldType.number:
          {
            final s = _ctrl(f.id).text.trim().replaceAll(',', '.');
            v = s.isEmpty ? null : double.tryParse(s);
            if (s.isNotEmpty && v == null) _errors.add(f.id);
          }
        case FieldType.select:
          v = _values[f.id];
        case FieldType.checkbox:
          v = _values[f.id] ?? false;
        case FieldType.datetime:
          v = _values[f.id];
        case FieldType.gps:
          v = null; // se captura en la parte C2
      }

      values[f.id] = v;

      final needsValue = f.isRequired &&
          type != FieldType.checkbox &&
          type != FieldType.gps;
      if (needsValue && v == null) _errors.add(f.id);
    }

    if (_errors.isNotEmpty) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revisa los campos marcados.')),
      );
      return;
    }

    setState(() => _saving = true);

    await ref.read(entryRepositoryProvider).create(
          logId: widget.logId,
          occurredAt: _occurredAt,
          title: _title.text,
          notes: _notes.text,
          tags: _tags,
          fieldTypes: types,
          values: values,
        );

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fields = ref.watch(logFieldsProvider(widget.logId)).value ??
        const <FieldDef>[];
    final suggestions = (ref.watch(allTagsProvider).value ?? const <String>[])
        .where((t) => !_tags.contains(t))
        .take(8)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('NUEVA ENTRADA',
            style: TacticalTheme.mono(
                size: 16, weight: FontWeight.w700, letterSpacing: 2)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Fecha y hora (automática; se puede ajustar)
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: const Icon(Icons.schedule, size: 18),
              label: Text(_fmt.format(_occurredAt),
                  style: TacticalTheme.mono(size: 13)),
              onPressed: () async {
                final d = await _pickDateTime(_occurredAt);
                if (d != null) setState(() => _occurredAt = d);
              },
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
            decoration: const InputDecoration(
              labelText: 'Título',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            minLines: 4,
            maxLines: 12,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Notas (Markdown ligero)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // Etiquetas
          if (_tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final t in _tags)
                    InputChip(
                      label: Text('#$t', style: TacticalTheme.mono(size: 12)),
                      onDeleted: () => setState(() => _tags.remove(t)),
                    ),
                ],
              ),
            ),
          TextField(
            controller: _tagInput,
            autocorrect: false,
            onSubmitted: _addTag,
            onChanged: (v) {
              if (v.endsWith(' ') || v.endsWith(',')) {
                _addTag(v.replaceAll(',', ''));
              }
            },
            decoration: const InputDecoration(
              labelText: 'Etiquetas (escribe y pulsa espacio)',
              prefixText: '#',
              border: OutlineInputBorder(),
            ),
          ),
          if (suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final t in suggestions)
                    ActionChip(
                      label: Text('#$t',
                          style: TacticalTheme.mono(
                              size: 12, color: cs.onSurfaceVariant)),
                      onPressed: () => setState(() => _tags.add(t)),
                    ),
                ],
              ),
            ),

          // Campos personalizados
          if (fields.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('CAMPOS',
                style: TacticalTheme.mono(
                    size: 11, color: cs.onSurfaceVariant, letterSpacing: 2)),
            const SizedBox(height: 12),
            for (final f in fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _fieldWidget(f, cs),
              ),
          ],
        ],
      ),
      // Botón fijo abajo: alcanzable con una sola mano
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _saving ? null : () => _save(fields),
              child: Text('GUARDAR',
                  style: TacticalTheme.mono(
                      size: 15, weight: FontWeight.w700, letterSpacing: 2)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldWidget(FieldDef f, ColorScheme cs) {
    final type = fieldTypeFrom(f.type);
    final hasError = _errors.contains(f.id);
    final label = f.isRequired ? '${f.label} *' : f.label;

    switch (type) {
      case FieldType.text:
        return TextField(
          controller: _ctrl(f.id),
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            errorText: hasError ? 'Obligatorio' : null,
          ),
        );

      case FieldType.number:
        return TextField(
          controller: _ctrl(f.id),
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true, signed: true),
          style: TacticalTheme.mono(size: 16),
          decoration: InputDecoration(
            labelText: label,
            suffixText: f.unit,
            border: const OutlineInputBorder(),
            errorText: hasError ? 'Escribe un número válido' : null,
          ),
        );

      case FieldType.select:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: hasError ? cs.error : cs.onSurfaceVariant)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final o in f.options)
                  ChoiceChip(
                    label: Text(o),
                    selected: _values[f.id] == o,
                    onSelected: (s) =>
                        setState(() => _values[f.id] = s ? o : null),
                  ),
              ],
            ),
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Obligatorio',
                    style: TextStyle(fontSize: 12, color: cs.error)),
              ),
          ],
        );

      case FieldType.checkbox:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(f.label),
          value: (_values[f.id] as bool?) ?? false,
          onChanged: (v) => setState(() => _values[f.id] = v),
        );

      case FieldType.datetime:
        final dt = _values[f.id] as DateTime?;
        return InkWell(
          onTap: () async {
            final d = await _pickDateTime(dt ?? DateTime.now());
            if (d != null) setState(() => _values[f.id] = d);
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              errorText: hasError ? 'Obligatorio' : null,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Ahora',
                    icon: const Icon(Icons.update),
                    onPressed: () =>
                        setState(() => _values[f.id] = DateTime.now()),
                  ),
                  if (dt != null)
                    IconButton(
                      tooltip: 'Quitar',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _values[f.id] = null),
                    ),
                ],
              ),
            ),
            child: Text(dt == null ? '—' : _fmt.format(dt),
                style: TacticalTheme.mono(size: 15)),
          ),
        );

      case FieldType.gps:
        return Row(
          children: [
            Icon(Icons.my_location, color: cs.onSurfaceVariant, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text('${f.label} — se captura en la parte C2',
                  style: TextStyle(color: cs.onSurfaceVariant)),
            ),
          ],
        );
    }
  }
}