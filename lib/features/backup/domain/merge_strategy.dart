enum MergeStrategy {
  /// Agrega solo las entradas nuevas (por UUID), sin borrar nada.
  merge,

  /// Sobrescribe la bitácora seleccionada con la del respaldo.
  replace,

  /// Importa la bitácora como una copia independiente (UUIDs nuevos).
  duplicate,
}