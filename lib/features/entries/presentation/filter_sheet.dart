import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/tactical_theme.dart';
import '../../logs/domain/log_model.dart';
import '../../logs/presentation/field_type_ui.dart';
import '../data/entry_providers.dart';
import '../domain/entry_filter.dart';

final _dayFmt = DateFormat('yyyy-MM-dd');

/// Abre el panel de filtros. Devuelve el filtro nuevo, o null si se cierra
/// sin aplicar.
Future<EntryFilter?> showFilterSheet(
  BuildContext context, {
  required String logId,
  required EntryFilter initial,
  required List<FieldDef> fields,
}) {
  return showModalBottomSheet<EntryFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: _FilterSheet(logId: logId, initial: initial, fields: fields),
    ),
  );
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({
    required this.logId,
    required this.initial,
    required this.fields,
  });

  final String logId;
  final EntryFilter initial;
  final List<FieldDef> fields;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late DateTime? _from = widget.initial.from;
  late DateTime? _to = widget.initial.to;
  late final Set<String> _tags = {...widget.initial.tags};
  late final Map<String, FieldFilter> _fields = {...widget.initial.fields};

  final _minCtrls = <String, TextEditingController>{};
  final _maxCtrls = <String, TextEditingController>{};
  List<String>? _allTags;

  @override
  void initState() {
    super.initState();

    for (final def in widget.fields) {
      if (fieldTypeFrom(def.type) != FieldType.number) continue;
      final f = _fields[def.id];
      _minCtrls[def.id] = TextEditingController(text: _num(f?.min));
      _maxCtrls[def.id] = TextEditingController(text: _num(f?.max));
    }

    ref.read(entryRepositoryProvider).tagsInLog(widget.logId).then((t) {
      if (mounted) setState(() => _allTags = t);
    });
  }

  @override
  void dispose() {
    for (final c in [..._minCtrls.values, ..._maxCtrls.values]) {
      c.dispose();
    }
    super.dispose();
  }

  String _num(double? n) {
    if (n == null) return '';
    return n == n.roundToDouble() ? n.toInt().toString() : n.toString();
  }

  double? _parse(String? s) {
    if (s == null) return null;
    final t = s.trim().replaceAll(',', '.');
    return t.isEmpty ? null : double.tryParse(t);
  }

  Future<DateTime?> _pickDay(DateTime? current) {
    return showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
  }

  void _quickRange(int days) {
    final today = DateTime.now();
    setState(() {
      _to = DateTime(today.year, today.month, today.day);
      _from = _to!.subtract(Duration(days: days - 1));
    });
  }

  void _clearAll() {
    setState(() {
      _from = null;
      _to = null;
      _tags.clear();
      _fields.clear();
      for (final c in [..._minCtrls.values, ..._maxCtrls.values]) {
        c.clear();
      }
    });
  }

  void _apply() {
    final fields = <String, FieldFilter>{};

    for (final def in widget.fields) {
      final type = fieldTypeFrom(def.type);
      final FieldFilter f;
      if (type == FieldType.number) {
        f = FieldFilter(
          min: _parse(_minCtrls[def.id]?.text),
          max: _parse(_maxCtrls[def.id]?.text),
        );
      } else {
        f = _fields[def.id] ?? const FieldFilter();
      }
      if (f.isActive) fields[def.id] = f;
    }

    Navigator.pop(
      context,
      widget.initial.withStructure(
        from: _from,
        to: _to,
        tags: {..._tags},
        fields: fields,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    // Solo se filtra por tipos con sentido; texto y GPS se cubren con la búsqueda.
    final filterable = widget.fields.where((f) {
      final t = fieldTypeFrom(f.type);
      return t != FieldType.text && t != FieldType.gps;
    }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                Text('FILTROS',
                    style: TacticalTheme.mono(
                        size: 14, weight: FontWeight.w700, letterSpacing: 2)),

                // ---- Fechas
                const _Label('FECHAS'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ActionChip(
                        label: const Text('Hoy'),
                        onPressed: () => _quickRange(1)),
                    ActionChip(
                        label: const Text('7 días'),
                        onPressed: () => _quickRange(7)),
                    ActionChip(
                        label: const Text('30 días'),
                        onPressed: () => _quickRange(30)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _DayButton(
                        label: 'Desde',
                        value: _from,
                        onPick: () async {
                          final d = await _pickDay(_from);
                          if (d != null) setState(() => _from = d);
                        },
                        onClear: () => setState(() => _from = null),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DayButton(
                        label: 'Hasta',
                        value: _to,
                        onPick: () async {
                          final d = await _pickDay(_to);
                          if (d != null) setState(() => _to = d);
                        },
                        onClear: () => setState(() => _to = null),
                      ),
                    ),
                  ],
                ),

                // ---- Etiquetas
                const _Label('ETIQUETAS (deben cumplirse todas)'),
                if (_allTags == null)
                  const LinearProgressIndicator(minHeight: 2)
                else if (_allTags!.isEmpty)
                  Text('Esta bitácora aún no tiene etiquetas.',
                      style: TextStyle(color: cs.onSurfaceVariant))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final t in _allTags!)
                        FilterChip(
                          label:
                              Text('#$t', style: TacticalTheme.mono(size: 12)),
                          selected: _tags.contains(t),
                          onSelected: (s) => setState(() {
                            if (s) {
                              _tags.add(t);
                            } else {
                              _tags.remove(t);
                            }
                          }),
                        ),
                    ],
                  ),

                // ---- Campos
                if (filterable.isNotEmpty) ...[
                  const _Label('CAMPOS'),
                  for (final def in filterable)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _fieldFilter(def, cs),
                    ),
                ],
              ],
            ),
          ),

          // Botones fijos abajo
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearAll,
                    child: const Text('LIMPIAR'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _apply,
                      child: Text('APLICAR',
                          style: TacticalTheme.mono(
                              weight: FontWeight.w700, letterSpacing: 2)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldFilter(FieldDef def, ColorScheme cs) {
    final type = fieldTypeFrom(def.type);
    final current = _fields[def.id] ?? const FieldFilter();

    final title = Text(def.label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600));

    switch (type) {
      case FieldType.number:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minCtrls[def.id],
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    style: TacticalTheme.mono(size: 14),
                    decoration: InputDecoration(
                      labelText: 'Mínimo',
                      suffixText: def.unit,
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maxCtrls[def.id],
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    style: TacticalTheme.mono(size: 14),
                    decoration: InputDecoration(
                      labelText: 'Máximo',
                      suffixText: def.unit,
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      case FieldType.select:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final o in def.options)
                  FilterChip(
                    label: Text(o),
                    selected: current.options.contains(o),
                    onSelected: (s) => setState(() {
                      final set = {...current.options};
                      if (s) {
                        set.add(o);
                      } else {
                        set.remove(o);
                      }
                      _fields[def.id] = FieldFilter(options: set);
                    }),
                  ),
              ],
            ),
          ],
        );

      case FieldType.checkbox:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Cualquiera'),
                  selected: current.flag == null,
                  onSelected: (_) =>
                      setState(() => _fields[def.id] = const FieldFilter()),
                ),
                ChoiceChip(
                  label: const Text('Sí'),
                  selected: current.flag == true,
                  onSelected: (_) => setState(
                      () => _fields[def.id] = const FieldFilter(flag: true)),
                ),
                ChoiceChip(
                  label: const Text('No'),
                  selected: current.flag == false,
                  onSelected: (_) => setState(
                      () => _fields[def.id] = const FieldFilter(flag: false)),
                ),
              ],
            ),
          ],
        );

      case FieldType.datetime:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _DayButton(
                    label: 'Desde',
                    value: current.from,
                    onPick: () async {
                      final d = await _pickDay(current.from);
                      if (d != null) {
                        setState(() => _fields[def.id] =
                            FieldFilter(from: d, to: current.to));
                      }
                    },
                    onClear: () => setState(() => _fields[def.id] =
                        FieldFilter(to: current.to)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DayButton(
                    label: 'Hasta',
                    value: current.to,
                    onPick: () async {
                      final d = await _pickDay(current.to);
                      if (d != null) {
                        setState(() => _fields[def.id] =
                            FieldFilter(from: current.from, to: d));
                      }
                    },
                    onClear: () => setState(() => _fields[def.id] =
                        FieldFilter(from: current.from)),
                  ),
                ),
              ],
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(text,
          style: TacticalTheme.mono(
              size: 11,
              letterSpacing: 2,
              color: Theme.of(context).colorScheme.onSurfaceVariant)),
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.label,
    required this.value,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPick,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              value == null ? label : _dayFmt.format(value!),
              overflow: TextOverflow.ellipsis,
              style: TacticalTheme.mono(size: 13),
            ),
          ),
          if (value != null)
            GestureDetector(
              onTap: onClear,
              child: const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.close, size: 16),
              ),
            ),
        ],
      ),
    );
  }
}