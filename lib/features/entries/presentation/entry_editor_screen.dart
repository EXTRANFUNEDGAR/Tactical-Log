import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/tactical_theme.dart';
import '../../../core/utils/uuid_gen.dart';
import '../../logs/data/field_providers.dart';
import '../../logs/domain/log_model.dart';
import '../../logs/presentation/field_type_ui.dart';
import '../data/entry_providers.dart';
import '../data/location_service.dart';
import '../data/photo_service.dart';
import '../domain/entry_model.dart';
import 'geo_format.dart';
import 'local_image.dart';

final _fmt = DateFormat('yyyy-MM-dd HH:mm');

/// Crea una entrada nueva, o edita una existente si se pasa [entryId].
class EntryEditorScreen extends ConsumerStatefulWidget {
  const EntryEditorScreen({super.key, required this.logId, this.entryId});

  final String logId;
  final String? entryId;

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

  /// Valores de selector, casilla, fecha/hora y GPS, por id de campo.
  final _values = <String, Object?>{};

  final _errors = <String>{};
  final _photos = <String>[]; // fotos nuevas (rutas temporales)

  // Solo en edición
  List<AttachmentModel> _existing = [];
  final _removedIds = <String>{};
  bool _loading = false;

  DateTime _occurredAt = DateTime.now();
  GeoPoint? _location;
  bool _locating = false;
  String? _busyField;
  bool _saving = false;

  bool get _isEditing => widget.entryId != null;

  TextEditingController _ctrl(String fieldId) =>
      _ctrls.putIfAbsent(fieldId, TextEditingController.new);

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loading = true;
      _load();
    }
  }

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

  /// Carga los datos de la entrada que se está editando.
  Future<void> _load() async {
    final d =
        await ref.read(entryRepositoryProvider).loadDetail(widget.entryId!);
    if (!mounted) return;

    if (d == null) {
      _snack('No se encontró la entrada.');
      context.pop();
      return;
    }

    _title.text = d.title;
    _notes.text = d.notes;
    _tags.addAll(d.tags);

    for (final v in d.values) {
      switch (v.type) {
        case FieldType.text:
          _ctrl(v.fieldId).text = v.value.toString();
        case FieldType.number:
          {
            final n = v.value as double;
            _ctrl(v.fieldId).text =
                n == n.roundToDouble() ? n.toInt().toString() : n.toString();
          }
        case FieldType.datetime:
          _values[v.fieldId] = (v.value as DateTime).toLocal();
        default:
          _values[v.fieldId] = v.value; // selector, casilla, GPS
      }
    }

    setState(() {
      _occurredAt = d.occurredAt.toLocal();
      _location = d.location;
      _existing = d.attachments;
      _loading = false;
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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

  // ------------------------------------------------------------------ GPS

  Future<void> _captureLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final loc = await ref.read(locationServiceProvider).current();
      if (mounted) setState(() => _location = loc);
    } on LocationException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('No se pudo obtener la ubicación: $e');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _captureFieldGps(String fieldId) async {
    if (_busyField != null) return;
    setState(() => _busyField = fieldId);
    try {
      final loc = await ref.read(locationServiceProvider).current();
      if (mounted) {
        setState(() => _values[fieldId] =
            '${loc.latitude.toStringAsFixed(6)},${loc.longitude.toStringAsFixed(6)}');
      }
    } on LocationException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('No se pudo obtener la ubicación: $e');
    } finally {
      if (mounted) setState(() => _busyField = null);
    }
  }

  // ---------------------------------------------------------------- fotos

  Future<void> _takePhoto() async {
    try {
      final path = await ref.read(photoServiceProvider).pickFromCamera();
      if (path != null && mounted) setState(() => _photos.add(path));
    } catch (e) {
      _snack('No se pudo abrir la cámara: $e');
    }
  }

  Future<void> _pickGallery() async {
    try {
      final paths = await ref.read(photoServiceProvider).pickFromGallery();
      if (paths.isNotEmpty && mounted) setState(() => _photos.addAll(paths));
    } catch (e) {
      _snack('No se pudo abrir la galería: $e');
    }
  }

  // -------------------------------------------------------------- guardar

  Future<void> _save(List<FieldDef> fields) async {
    if (_saving || _loading) return;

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
          v = _values[f.id];
      }

      values[f.id] = v;
      if (f.isRequired && type != FieldType.checkbox && v == null) {
        _errors.add(f.id);
      }
    }

    if (_errors.isNotEmpty) {
      setState(() {});
      _snack('Revisa los campos marcados.');
      return;
    }

    // Se capturan antes de los await: la pantalla podría cerrarse mientras tanto.
    final repo = ref.read(entryRepositoryProvider);
    final photoSvc = ref.read(photoServiceProvider);
    final container = ProviderScope.containerOf(context);
    final entryId = widget.entryId ?? newId();
    final removedIds = _removedIds.toList();

    setState(() => _saving = true);

    final stored = <StoredPhoto>[];
    var removedFiles = <String>[];

    try {
      for (final path in _photos) {
        stored.add(await photoSvc.store(
          logId: widget.logId,
          entryId: entryId,
          sourcePath: path,
        ));
      }

      if (_isEditing) {
        removedFiles = await repo.update(
          entryId: entryId,
          occurredAt: _occurredAt,
          title: _title.text,
          notes: _notes.text,
          tags: _tags,
          fieldTypes: types,
          values: values,
          location: _location,
          newPhotos: stored,
          removedAttachmentIds: removedIds,
        );
      } else {
        await repo.create(
          id: entryId,
          logId: widget.logId,
          occurredAt: _occurredAt,
          title: _title.text,
          notes: _notes.text,
          tags: _tags,
          fieldTypes: types,
          values: values,
          location: _location,
          photos: stored,
        );
      }
    } catch (e) {
      // Si falló, se borran solo las fotos nuevas de este intento.
      try {
        if (_isEditing) {
          await photoSvc.deleteFiles(
              [for (final s in stored) ...[s.path, s.thumbPath]]);
        } else {
          await photoSvc.deleteEntryMedia(widget.logId, entryId);
        }
      } catch (_) {}
      if (mounted) setState(() => _saving = false);
      _snack('No se pudo guardar: $e');
      return;
    }

    // Ya guardado: borrar los archivos de las fotos quitadas (sin riesgo).
    try {
      await photoSvc.deleteFiles(removedFiles);
    } catch (_) {}

    if (_isEditing) container.invalidate(entryDetailProvider(entryId));
    if (mounted) context.pop();
  }

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fieldsAsync = ref.watch(logFieldsProvider(widget.logId));
    final fields = fieldsAsync.value ?? const <FieldDef>[];
    // Guardar solo cuando los campos ya cargaron (evita perder valores).
    final canSave = fieldsAsync.hasValue && !_loading && !_saving;

    final suggestions = (ref.watch(allTagsProvider).value ?? const <String>[])
        .where((t) => !_tags.contains(t))
        .take(8)
        .toList();
    final visibleExisting =
        _existing.where((a) => !_removedIds.contains(a.id)).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(_isEditing ? 'EDITAR ENTRADA' : 'NUEVA ENTRADA',
            style: TacticalTheme.mono(
                size: 16, weight: FontWeight.w700, letterSpacing: 2)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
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
                  autofocus: !_isEditing,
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

                // Ubicación
                if (_location != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: cs.outline),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.place_outlined, color: cs.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatCoords(
                                    _location!.latitude, _location!.longitude),
                                style: TacticalTheme.mono(size: 14),
                              ),
                              Text(formatGeoMeta(_location!),
                                  style: TacticalTheme.mono(
                                      size: 11, color: cs.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: 'Quitar ubicación',
                          onPressed: () => setState(() => _location = null),
                        ),
                      ],
                    ),
                  ),
                ],

                // Fotos ya guardadas (solo en edición)
                if (visibleExisting.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in visibleExisting)
                        _PhotoThumb(
                          onRemove: () =>
                              setState(() => _removedIds.add(a.id)),
                          child: LocalImage(
                            a.thumbPath ?? a.path,
                            width: 88,
                            height: 88,
                            cacheWidth: 220,
                          ),
                        ),
                    ],
                  ),
                ],

                // Fotos nuevas
                if (_photos.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final path in _photos)
                        _PhotoThumb(
                          onRemove: () => setState(() => _photos.remove(path)),
                          child: Image.file(
                            File(path),
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            cacheWidth: 220,
                          ),
                        ),
                    ],
                  ),
                ],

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
                            label: Text('#$t',
                                style: TacticalTheme.mono(size: 12)),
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
                          size: 11,
                          color: cs.onSurfaceVariant,
                          letterSpacing: 2)),
                  const SizedBox(height: 12),
                  for (final f in fields)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _fieldWidget(f, cs),
                    ),
                ],
              ],
            ),

      // Barra inferior: GPS, cámara, galería y guardar
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              _BarButton(
                icon: Icons.my_location,
                tooltip: 'Capturar GPS',
                busy: _locating,
                active: _location != null,
                onTap: _captureLocation,
              ),
              const SizedBox(width: 8),
              _BarButton(
                icon: Icons.photo_camera_outlined,
                tooltip: 'Cámara',
                active: _photos.isNotEmpty,
                onTap: _takePhoto,
              ),
              const SizedBox(width: 8),
              _BarButton(
                icon: Icons.photo_library_outlined,
                tooltip: 'Galería',
                onTap: _pickGallery,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: canSave ? () => _save(fields) : null,
                    child: Text(_saving ? 'GUARDANDO…' : 'GUARDAR',
                        style: TacticalTheme.mono(
                            size: 14,
                            weight: FontWeight.w700,
                            letterSpacing: 2)),
                  ),
                ),
              ),
            ],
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
        final val = _values[f.id] as String?;
        final busy = _busyField == f.id;
        return InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            errorText: hasError ? 'Obligatorio' : null,
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Capturar',
                  icon: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location),
                  onPressed: busy ? null : () => _captureFieldGps(f.id),
                ),
                if (val != null)
                  IconButton(
                    tooltip: 'Quitar',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _values[f.id] = null),
                  ),
              ],
            ),
          ),
          child: Text(val ?? '—', style: TacticalTheme.mono(size: 15)),
        );
    }
  }
}

/// Miniatura con botón X para quitarla.
class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.child, required this.onRemove});

  final Widget child;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(8), child: child),
        Positioned(
          top: 2,
          right: 2,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(3),
              child: const Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.busy = false,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool busy;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 52,
      height: 52,
      child: IconButton.outlined(
        tooltip: tooltip,
        onPressed: busy ? null : onTap,
        icon: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(icon, color: active ? cs.primary : null),
      ),
    );
  }
}