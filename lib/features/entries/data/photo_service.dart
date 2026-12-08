import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../../../core/storage/media_paths.dart';
import '../../../core/utils/uuid_gen.dart';

/// Ajustes de compresión. Más adelante se podrán cambiar desde una pantalla.
class PhotoConfig {
  static int maxSide = 1920; // lado mayor, en píxeles
  static int quality = 80; // calidad JPEG, 1 a 100
  static const int thumbSide = 320;
  static const int thumbQuality = 70;
}

/// Foto ya procesada y guardada en disco.
class StoredPhoto {
  const StoredPhoto({
    required this.id,
    required this.path,
    required this.thumbPath,
    required this.sizeBytes,
    required this.width,
    required this.height,
  });

  final String id;
  final String path; // relativa: <log>/<entry>/<id>.jpg
  final String thumbPath; // relativa: <log>/<entry>/thumbs/<id>.jpg
  final int sizeBytes;
  final int width;
  final int height;
}

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickFromCamera() async {
    final x = await _picker.pickImage(source: ImageSource.camera);
    return x?.path;
  }

  Future<List<String>> pickFromGallery() async {
    final xs = await _picker.pickMultiImage();
    return xs.map((x) => x.path).toList();
  }

  /// Comprime la foto (en otro hilo) y la guarda con su miniatura.
  Future<StoredPhoto> store({
    required String logId,
    required String entryId,
    required String sourcePath,
  }) async {
    final maxSide = PhotoConfig.maxSide;
    final quality = PhotoConfig.quality;
    final r = await Isolate.run(() => _compress(sourcePath, maxSide, quality));

    final id = newId();
    final rel = '$logId/$entryId/$id.jpg';
    final thumbRel = '$logId/$entryId/thumbs/$id.jpg';

    final file = await MediaPaths.fileFor(rel);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(r.full);

    final thumbFile = await MediaPaths.fileFor(thumbRel);
    await thumbFile.parent.create(recursive: true);
    await thumbFile.writeAsBytes(r.thumb);

    return StoredPhoto(
      id: id,
      path: rel,
      thumbPath: thumbRel,
      sizeBytes: r.full.length,
      width: r.width,
      height: r.height,
    );
  }

  /// Limpieza si el guardado de una entrada falla a medias.
  Future<void> deleteEntryMedia(String logId, String entryId) async {
    final root = await MediaPaths.root();
    final dir = Directory(p.join(root.path, logId, entryId));
    if (await dir.exists()) await dir.delete(recursive: true);
  }

    /// Borra archivos de fotos concretos (rutas relativas).
  Future<void> deleteFiles(List<String> relativePaths) async {
    for (final rel in relativePaths) {
      final f = await MediaPaths.fileFor(rel);
      if (await f.exists()) await f.delete();
    }
  }
}

class _Compressed {
  _Compressed(this.full, this.thumb, this.width, this.height);
  final Uint8List full;
  final Uint8List thumb;
  final int width;
  final int height;
}

_Compressed _compress(String path, int maxSide, int quality) {
  final decoded = img.decodeImage(File(path).readAsBytesSync());
  if (decoded == null) {
    throw const FormatException('Formato de imagen no compatible.');
  }
  final oriented = img.bakeOrientation(decoded);
  final full = _fit(oriented, maxSide);
  final thumb = _fit(oriented, PhotoConfig.thumbSide);

  return _Compressed(
    Uint8List.fromList(img.encodeJpg(full, quality: quality)),
    Uint8List.fromList(
        img.encodeJpg(thumb, quality: PhotoConfig.thumbQuality)),
    full.width,
    full.height,
  );
}

img.Image _fit(img.Image src, int maxSide) {
  if (src.width <= maxSide && src.height <= maxSide) return src;
  return src.width >= src.height
      ? img.copyResize(src, width: maxSide)
      : img.copyResize(src, height: maxSide);
}