import 'package:flutter/material.dart';

/// Íconos disponibles para las bitácoras (se guarda solo la clave de texto).
const Map<String, IconData> kLogIcons = {
  'article': Icons.article_outlined,
  'terrain': Icons.terrain,
  'fitness': Icons.fitness_center,
  'build': Icons.build_outlined,
  'science': Icons.science_outlined,
  'pets': Icons.pets,
  'car': Icons.directions_car_outlined,
  'eco': Icons.eco_outlined,
};

IconData iconFor(String key) => kLogIcons[key] ?? Icons.article_outlined;