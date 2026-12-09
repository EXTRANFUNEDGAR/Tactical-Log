import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/tactical_theme.dart';
import '../../entries/data/entry_providers.dart';
import '../../entries/data/entry_repository.dart';
import '../../entries/domain/entry_filter.dart';
import '../../entries/presentation/filter_sheet.dart';
import '../../entries/presentation/local_image.dart';
import '../data/field_providers.dart';
import '../data/log_providers.dart';
import '../domain/log_model.dart';
import 'field_type_ui.dart';

final _dayFmt = DateFormat('yyyy-MM-dd');

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key, required this.logId});

  final String logId;

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  EntryFilter _filter = const EntryFilter();
  late Stream<List<EntryListItem>> _stream;
    /// Entradas deslizadas que se ocultan al instante, sin esperar a la base de datos.
  final _hidden = <String>{};

  @override
  void initState() {
    super.initState();
    _stream = _open();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Stream<List<EntryListItem>> _open() => ref
      .read(entryRepositoryProvider)
      .watchEntries(widget.logId, filter: _filter);

  void _setFilter(EntryFilter f) {
    if (!mounted) return;
    setState(() {
      _filter = f;
      _stream = _open();
    });
  }

  void _onQueryChanged(String v) {
    setState(() {}); // para mostrar u ocultar el botón de borrar texto
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => _setFilter(_filter.withQuery(v)),
    );
  }

  Future<void> _openFilters(List<FieldDef> defs) async {
    final result = await showFilterSheet(
      context,
      logId: widget.logId,
      initial: _filter,
      fields: defs,
    );
    if (result != null) _setFilter(result);
  }

  void _clearAll() {
    _searchCtrl.clear();
    _debounce?.cancel();
    _setFilter(const EntryFilter());
  }

  // ---- chips de filtros activos

  List<Widget> _activeChips(List<FieldDef> defs) {
    final chips = <Widget>[];
    final f = _filter;

    Widget chip(String label, VoidCallback onDelete) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InputChip(
            label: Text(label, style: TacticalTheme.mono(size: 11)),
            onDeleted: onDelete,
          ),
        );

    EntryFilter structure({
      DateTime? from,
      DateTime? to,
      Set<String>? tags,
      Map<String, FieldFilter>? fields,
    }) =>
        f.withStructure(
          from: from,
          to: to,
          tags: tags ?? f.tags,
          fields: fields ?? f.fields,
        );

    if (f.from != null || f.to != null) {
      final a = f.from == null ? '…' : _dayFmt.format(f.from!);
      final b = f.to == null ? '…' : _dayFmt.format(f.to!);
      chips.add(chip('$a → $b', () => _setFilter(structure())));
    }

    for (final t in f.tags) {
      chips.add(chip('#$t', () => _setFilter(structure(
            from: f.from,
            to: f.to,
            tags: {...f.tags}..remove(t),
          ))));
    }

    for (final kv in f.fields.entries) {
      if (!kv.value.isActive) continue;
      final def = defs.where((d) => d.id == kv.key).firstOrNull;
      if (def == null) continue;
      chips.add(chip(_describe(def, kv.value), () {
        final next = {...f.fields}..remove(kv.key);
        _setFilter(structure(from: f.from, to: f.to, fields: next));
      }));
    }

    return chips;
  }

  String _n(double n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();

  String _describe(FieldDef def, FieldFilter f) {
    final unit = def.unit == null ? '' : ' ${def.unit}';
    switch (fieldTypeFrom(def.type)) {
      case FieldType.number:
        if (f.min != null && f.max != null) {
          return '${def.label}: ${_n(f.min!)}–${_n(f.max!)}$unit';
        }
        if (f.min != null) return '${def.label} ≥ ${_n(f.min!)}$unit';
        return '${def.label} ≤ ${_n(f.max!)}$unit';
      case FieldType.select:
        return '${def.label}: ${f.options.join(' | ')}';
      case FieldType.checkbox:
        return '${def.label}: ${f.flag == true ? 'Sí' : 'No'}';
      case FieldType.datetime:
        final a = f.from == null ? '…' : _dayFmt.format(f.from!);
        final b = f.to == null ? '…' : _dayFmt.format(f.to!);
        return '${def.label}: $a → $b';
      default:
        return def.label;
    }
  }

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final logId = widget.logId;

    final log = ref
        .watch(logSummariesProvider)
        .value
        ?.where((l) => l.id == logId)
        .firstOrNull;
    final accent = Color(log?.accentColor ?? 0xFF9DB56B);
    final defs = ref.watch(logFieldsProvider(logId)).value ?? const <FieldDef>[];
    final chips = _activeChips(defs);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(log?.name ?? '…',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'fields') context.push('/log/$logId/fields');
              if (v == 'delete') await _confirmDeleteLog(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'fields', child: Text('Campos')),
              PopupMenuItem(value: 'delete', child: Text('Eliminar bitácora')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda + botón de filtros
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _onQueryChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Buscar en título, notas, etiquetas…',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchCtrl.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchCtrl.clear();
                                _debounce?.cancel();
                                _setFilter(_filter.withQuery(''));
                              },
                            ),
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: _filter.structuredCount > 0,
                  label: Text('${_filter.structuredCount}'),
                  child: IconButton.outlined(
                    icon: const Icon(Icons.filter_list),
                    tooltip: 'Filtros',
                    onPressed: () => _openFilters(defs),
                  ),
                ),
              ],
            ),
          ),

          // Filtros activos
          if (chips.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: chips,
              ),
            ),

          // Lista
          Expanded(
            child: StreamBuilder<List<EntryListItem>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                final all = snap.data;
                if (all == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Se olvidan los ids que la base de datos ya dejó de enviar.
                _hidden.retainAll(all.map((e) => e.id).toSet());
                final items =
                    all.where((e) => !_hidden.contains(e.id)).toList();

                if (items.isEmpty) {
                  return _filter.isEmpty
                      ? _EmptyState(
                          icon: Icons.edit_note,
                          title: 'SIN ENTRADAS',
                          hint: 'Registra la primera con el botón de abajo.',
                        )
                      : _EmptyState(
                          icon: Icons.search_off,
                          title: 'SIN RESULTADOS',
                          hint: 'Ninguna entrada coincide con la búsqueda.',
                          action: TextButton(
                            onPressed: _clearAll,
                            child: const Text('Limpiar búsqueda y filtros'),
                          ),
                        );
                }

                final total = log?.entryCount ?? items.length;
                final header = _filter.isEmpty
                    ? '${items.length.toString().padLeft(3, '0')} ENTRADAS'
                    : '${items.length} DE $total';

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: items.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10, top: 4),
                        child: Text(header,
                            style: TacticalTheme.mono(
                                size: 11,
                                color: cs.onSurfaceVariant,
                                letterSpacing: 2)),
                      );
                    }
                    final item = items[i - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,

                        onDismissed: (_) {
                          final repo = ref.read(entryRepositoryProvider);
                          setState(() => _hidden.add(item.id));
                          repo.softDelete(item.id);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: const Text('Entrada eliminada'),
                                persist: false,
                                duration: const Duration(seconds: 5),
                                action: SnackBarAction(
                                  label: 'DESHACER',
                                  onPressed: () {
                                    if (mounted) {
                                      setState(() => _hidden.remove(item.id));
                                    }
                                    repo.restoreEntry(item.id);
                                  },
                                ),
                              ),
                            );
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: cs.error.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.delete_outline, color: cs.error),
                        ),
                        child: _EntryTile(
                          item: item,
                          accent: accent,
                          onTap: () =>
                              context.push('/log/$logId/entry/${item.id}'),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/log/$logId/new'),
        icon: const Icon(Icons.add),
        label: Text('NUEVA ENTRADA',
            style: TacticalTheme.mono(weight: FontWeight.w700)),
      ),
    );
  }


  Future<void> _confirmDeleteLog(BuildContext context) async {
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

    await ref.read(logRepositoryProvider).softDelete(widget.logId);
    if (context.mounted) context.pop();
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.hint,
    this.action,
  });

  final IconData icon;
  final String title;
  final String hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: cs.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(title,
              style: TacticalTheme.mono(
                  size: 14, weight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 6),
          Text(hint, style: TextStyle(color: cs.onSurfaceVariant)),
          if (action != null) ...[const SizedBox(height: 8), action!],
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.item,
    required this.accent,
    required this.onTap,
  });

  final EntryListItem item;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final date =
        DateFormat('yyyy-MM-dd HH:mm').format(item.occurredAt.toLocal());
    final title = item.title.isNotEmpty ? item.title : 'Sin título';

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: cs.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(date,
                              style: TacticalTheme.mono(
                                  size: 11, color: cs.onSurfaceVariant)),
                          const SizedBox(width: 10),
                          if (item.hasLocation)
                            Icon(Icons.place_outlined,
                                size: 14, color: cs.onSurfaceVariant),
                          if (item.photoCount > 0) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.photo_outlined,
                                size: 14, color: cs.onSurfaceVariant),
                            const SizedBox(width: 2),
                            Text('${item.photoCount}',
                                style: TacticalTheme.mono(
                                    size: 11, color: cs.onSurfaceVariant)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color:
                                item.title.isEmpty ? cs.onSurfaceVariant : null,
                          )),
                      if (item.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(item.notes,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13, color: cs.onSurfaceVariant)),
                      ],
                      if (item.tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final t in item.tags)
                              Text('#$t',
                                  style: TacticalTheme.mono(
                                      size: 11, color: accent)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (item.firstThumb != null)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LocalImage(
                      item.firstThumb!,
                      width: 64,
                      height: 64,
                      cacheWidth: 160,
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