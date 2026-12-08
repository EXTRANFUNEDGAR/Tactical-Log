import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../entries/data/photo_service.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.photoMaxSide = 1920,
    this.photoQuality = 80,
  });

  final ThemeMode themeMode;
  final int photoMaxSide; // lado mayor máximo, en píxeles
  final int photoQuality; // calidad JPEG, 60 a 95

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? photoMaxSide,
    int? photoQuality,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        photoMaxSide: photoMaxSide ?? this.photoMaxSide,
        photoQuality: photoQuality ?? this.photoQuality,
      );
}

/// Se rellena en main() con las preferencias ya cargadas.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Se inicializa en main()'),
);

class SettingsNotifier extends Notifier<AppSettings> {
  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = _prefs;
    final s = AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[p.getString('themeMode')] ??
              ThemeMode.system,
      photoMaxSide: p.getInt('photoMaxSide') ?? 1920,
      photoQuality: p.getInt('photoQuality') ?? 80,
    );

    // El servicio de fotos lee estos valores al guardar cada foto.
    PhotoConfig.maxSide = s.photoMaxSide;
    PhotoConfig.quality = s.photoQuality;
    return s;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString('themeMode', mode.name);
  }

  Future<void> setPhotoMaxSide(int value) async {
    PhotoConfig.maxSide = value;
    state = state.copyWith(photoMaxSide: value);
    await _prefs.setInt('photoMaxSide', value);
  }

  Future<void> setPhotoQuality(int value) async {
    PhotoConfig.quality = value;
    state = state.copyWith(photoQuality: value);
    await _prefs.setInt('photoQuality', value);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);