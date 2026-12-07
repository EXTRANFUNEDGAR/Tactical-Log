import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Genera un UUID v4 nuevo.
String newId() => _uuid.v4();