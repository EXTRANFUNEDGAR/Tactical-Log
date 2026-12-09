import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tactical_theme.dart';
import '../../../core/utils/format.dart';
import '../data/settings.dart';
import '../data/storage_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late double _quality;
  StorageStats? _stats;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _quality = ref.read(settingsProvider).photoQuality.toDouble();
    _loadStats();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadStats() async {
    final s = await ref.read(storageServiceProvider).stats();
    if (mounted) setState(() => _stats = s);
  }

  Future<void> _cleanOrphans() async {
    final service = ref.read(storageServiceProvider);
    setState(() => _busy = true);
    try {
      final freed = await service.cleanOrphans();
      _snack(freed == 0
          ? 'No había archivos huérfanos.'
          : 'Liberados ${formatBytes(freed)}.');
    } catch (e) {
      _snack('No se pudo limpiar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
      _loadStats();
    }
  }

  Future<void> _emptyTrash() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Vaciar la papelera?'),
        content: const Text(
          'Se borrarán definitivamente las entradas, bitácoras y campos que '
          'eliminaste, junto con sus fotos.\n\n'
          'Esto no se puede deshacer. Además, si más tarde restauras un '
          'respaldo antiguo con "Fusionar", esas entradas volverían a aparecer.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Vaciar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final service = ref.read(storageServiceProvider);
    setState(() => _busy = true);
    try {
      final r = await service.emptyTrash();
      _snack(
        'Papelera vaciada: ${r.entries} entradas, ${r.logs} bitácoras, '
        '${r.fields} campos. Liberados ${formatBytes(r.freedBytes)}.',
      );
    } catch (e) {
      _snack('No se pudo vaciar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
      _loadStats();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('AJUSTES',
            style: TacticalTheme.mono(
                size: 16, weight: FontWeight.w700, letterSpacing: 2)),
        bottom: _busy
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: const LinearProgressIndicator(minHeight: 3),
              )
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ---- Apariencia
          const _Label('APARIENCIA'),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('Sistema')),
              ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => notifier.setThemeMode(s.first),
          ),

          // ---- Fotos
          const _Label('FOTOS NUEVAS'),
          Text('Tamaño máximo (lado mayor)',
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 1280, label: Text('1280 px')),
              ButtonSegment(value: 1920, label: Text('1920 px')),
              ButtonSegment(value: 2560, label: Text('2560 px')),
            ],
            selected: {settings.photoMaxSide},
            onSelectionChanged: (s) => notifier.setPhotoMaxSide(s.first),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Calidad JPEG',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              const Spacer(),
              Text('${_quality.round()}', style: TacticalTheme.mono(size: 14)),
            ],
          ),
          Slider(
            value: _quality,
            min: 60,
            max: 95,
            divisions: 7,
            label: '${_quality.round()}',
            onChanged: (v) => setState(() => _quality = v),
            onChangeEnd: (v) => notifier.setPhotoQuality(v.round()),
          ),
          Text(
            'Más tamaño y calidad = fotos más nítidas pero respaldos más '
            'pesados. Se aplica a las fotos que tomes desde ahora.',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),

          // ---- Almacenamiento
          const _Label('ALMACENAMIENTO'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: cs.outline),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.photo_library_outlined, color: cs.primary),
                const SizedBox(width: 12),
                Text(
                  _stats == null
                      ? 'Calculando…'
                      : '${_stats!.files} archivos · ${formatBytes(_stats!.bytes)}',
                  style: TacticalTheme.mono(size: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : _cleanOrphans,
            icon: const Icon(Icons.cleaning_services_outlined),
            label: const Text('LIMPIAR ARCHIVOS HUÉRFANOS'),
          ),
          const SizedBox(height: 4),
          Text(
            'Borra fotos que ninguna entrada usa. No toca las de entradas '
            'que eliminaste (esas siguen recuperables).',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
                    OutlinedButton.icon(
            onPressed: () => context.push('/trash'),
            icon: const Icon(Icons.restore_from_trash_outlined),
            label: const Text('VER PAPELERA'),
          ),
          const SizedBox(height: 4),
          Text(
            'Revisa y recupera lo que eliminaste.',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: cs.error),
            onPressed: _busy ? null : _emptyTrash,
            icon: const Icon(Icons.delete_forever_outlined),
            label: const Text('VACIAR PAPELERA'),
          ),
          const SizedBox(height: 4),
          Text(
            'Borra definitivamente todo lo que eliminaste, con sus fotos.',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 10),
      child: Text(text,
          style: TacticalTheme.mono(
              size: 11,
              letterSpacing: 2,
              color: Theme.of(context).colorScheme.onSurfaceVariant)),
    );
  }
}