import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class MediaPaths {
  /// Carpeta raíz de las fotos: `documentos de la app` + `/media`
  static Future<Directory> root() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'media'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Convierte una ruta relativa de la base de datos en un archivo real.
  static Future<File> fileFor(String relativePath) async {
    final r = await root();
    return File(p.join(r.path, relativePath));
  }
}