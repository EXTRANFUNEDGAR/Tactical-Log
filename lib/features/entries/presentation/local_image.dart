import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/storage/media_providers.dart';

/// Muestra una foto guardada a partir de su ruta relativa.
class LocalImage extends ConsumerWidget {
  const LocalImage(
    this.relativePath, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.cacheWidth,
  });

  final String relativePath;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final root = ref.watch(mediaRootPathProvider).value;
    if (root == null) return SizedBox(width: width, height: height);

    return Image.file(
      File(p.join(root, relativePath)),
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.broken_image_outlined),
      ),
    );
  }
}