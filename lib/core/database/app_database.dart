// lib/core/database/app_database.dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

enum FieldType { text, number, select, checkbox, datetime, gps }

class Logs extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get icon => text().withDefault(const Constant('article'))();
  IntColumn get accentColor => integer().withDefault(const Constant(0xFF7CFC9A))(); // ARGB
  TextColumn get description => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LogFields extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get logId => text().references(Logs, #id, onDelete: KeyAction.cascade)();
  TextColumn get label => text().withLength(min: 1, max: 60)();
  TextColumn get type => textEnum<FieldType>()();
  TextColumn get unit => text().nullable()();           // p. ej. "kg", "°C"
  TextColumn get optionsJson => text().nullable()();    // select: ["Activo","Pausa"]
  BoolColumn get isRequired => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_entries_log_date', columns: {#logId, #occurredAt})
class Entries extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get logId => text().references(Logs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get occurredAt => dateTime()();        // ISO 8601 (UTC) al serializar
  TextColumn get title => text().withLength(max: 120).withDefault(const Constant(''))();
  TextColumn get notesMd => text().withDefault(const Constant(''))();
  // GPS opcional
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get altitude => real().nullable()();
  RealColumn get accuracy => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_values_field_num', columns: {#fieldId, #valueNum})
class EntryFieldValues extends Table {
  TextColumn get entryId => text().references(Entries, #id, onDelete: KeyAction.cascade)();
  TextColumn get fieldId => text().references(LogFields, #id, onDelete: KeyAction.cascade)();
  TextColumn get valueText => text().nullable()();      // texto, select, gps "lat,lon"
  RealColumn get valueNum => real().nullable()();
  BoolColumn get valueBool => boolean().nullable()();
  DateTimeColumn get valueDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {entryId, fieldId};
}

class Tags extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get name => text().withLength(min: 1, max: 40).unique()(); // normalizado en minúsculas

  @override
  Set<Column> get primaryKey => {id};
}

class EntryTags extends Table {
  TextColumn get entryId => text().references(Entries, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId => text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {entryId, tagId};
}

class Attachments extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get entryId => text().references(Entries, #id, onDelete: KeyAction.cascade)();
  TextColumn get relativePath => text()();       // "<log_id>/<entry_id>/<id>.jpg"
  TextColumn get thumbRelativePath => text().nullable()(); // "<log_id>/<entry_id>/thumbs/<id>.jpg"
  TextColumn get mimeType => text().withDefault(const Constant('image/jpeg'))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Logs, LogFields, Entries, EntryFieldValues, Tags, EntryTags, Attachments,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'tactical_log'));
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Búsqueda instantánea (FTS5) sobre título y notas
          await customStatement('''
            CREATE VIRTUAL TABLE IF NOT EXISTS entries_fts
            USING fts5(title, notes_md, content='entries', content_rowid='rowid');
          ''');
        },
        beforeOpen: (details) async =>
            customStatement('PRAGMA foreign_keys = ON;'),
        // onUpgrade: se añade por versión (from1To2, ...)
      );
}