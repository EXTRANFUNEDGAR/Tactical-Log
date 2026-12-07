import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'media_paths.dart';

/// Ruta absoluta de la carpeta de fotos (se calcula una sola vez).
final mediaRootPathProvider = FutureProvider<String>(
  (ref) async => (await MediaPaths.root()).path,
);