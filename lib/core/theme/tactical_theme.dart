import 'package:flutter/material.dart';

class TacticalColors {
  /// Colores de acento disponibles para las bitácoras.
  static const List<int> accents = [
    0xFF9DB56B, // verde oliva
    0xFFE0A526, // ámbar
    0xFF4FB3BF, // cian tenue
    0xFFE5675B, // rojo apagado
    0xFFB08CE0, // violeta
    0xFF8A969C, // gris pizarra
  ];
}

class TacticalTheme {
  static const String sans = 'Inter';
  static const String monoFamily = 'JetBrainsMono';
  static const List<String> monoFallback = ['monospace', 'Consolas', 'Menlo'];

  /// Estilo monoespaciado para fechas, métricas, coordenadas e IDs.
  static TextStyle mono({
    double size = 13,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: monoFamily,
        fontFamilyFallback: monoFallback,
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static ThemeData dark() => _build(
        const ColorScheme(
          brightness: Brightness.dark,
          primary: Color(0xFF9DB56B),
          onPrimary: Color(0xFF10150A),
          secondary: Color(0xFFE0A526),
          onSecondary: Color(0xFF1A1300),
          error: Color(0xFFE5675B),
          onError: Color(0xFF1A0705),
          surface: Color(0xFF111416),
          onSurface: Color(0xFFE4E8EA),
          surfaceContainerHighest: Color(0xFF1A1F22),
          onSurfaceVariant: Color(0xFF8A969C),
          outline: Color(0xFF2B3338),
        ),
        scaffold: const Color(0xFF07090A), // casi negro: ahorra batería en OLED
      );

  static ThemeData light() => _build(
        const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF4F6B2A),
          onPrimary: Color(0xFFFFFFFF),
          secondary: Color(0xFF9A6B00),
          onSecondary: Color(0xFFFFFFFF),
          error: Color(0xFFB3261E),
          onError: Color(0xFFFFFFFF),
          surface: Color(0xFFFFFFFF),
          onSurface: Color(0xFF14181A),
          surfaceContainerHighest: Color(0xFFECEEEA),
          onSurfaceVariant: Color(0xFF5E6A70),
          outline: Color(0xFFD3D8D4),
        ),
        scaffold: const Color(0xFFF4F5F3),
      );

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) =>
      ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scaffold,
        fontFamily: sans,
        dividerColor: scheme.outline,
      );
}