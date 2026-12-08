/// Filtro sobre un campo personalizado. Solo se usan las propiedades
/// que corresponden al tipo del campo.
class FieldFilter {
  const FieldFilter({
    this.min,
    this.max,
    this.options = const {},
    this.flag,
    this.from,
    this.to,
  });

  final double? min; // número
  final double? max; // número
  final Set<String> options; // selector
  final bool? flag; // casilla
  final DateTime? from; // fecha y hora
  final DateTime? to; // fecha y hora

  bool get isActive =>
      min != null ||
      max != null ||
      options.isNotEmpty ||
      flag != null ||
      from != null ||
      to != null;
}

/// Todo lo que el usuario puede pedir al buscar o filtrar entradas.
class EntryFilter {
  const EntryFilter({
    this.query = '',
    this.from,
    this.to,
    this.tags = const {},
    this.fields = const {},
  });

  final String query;
  final DateTime? from; // día inicial (incluido)
  final DateTime? to; // día final (incluido)
  final Set<String> tags; // deben estar todas
  final Map<String, FieldFilter> fields; // fieldId -> filtro

  /// Inicio del día "desde", en hora local.
  DateTime? get fromStart =>
      from == null ? null : DateTime(from!.year, from!.month, from!.day);

  /// Inicio del día siguiente a "hasta" (límite superior excluyente).
  DateTime? get toEndExclusive =>
      to == null ? null : DateTime(to!.year, to!.month, to!.day + 1);

  /// Cantidad de filtros estructurados activos (sin contar el texto).
  int get structuredCount =>
      (from != null || to != null ? 1 : 0) +
      tags.length +
      fields.values.where((f) => f.isActive).length;

  bool get hasStructured => structuredCount > 0;

  bool get isEmpty => query.trim().isEmpty && !hasStructured;

  EntryFilter withQuery(String q) => EntryFilter(
        query: q,
        from: from,
        to: to,
        tags: tags,
        fields: fields,
      );

  EntryFilter withStructure({
    required DateTime? from,
    required DateTime? to,
    required Set<String> tags,
    required Map<String, FieldFilter> fields,
  }) =>
      EntryFilter(
        query: query,
        from: from,
        to: to,
        tags: tags,
        fields: fields,
      );
}