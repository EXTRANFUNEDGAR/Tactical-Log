import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/log_icons.dart';
import '../../../core/theme/tactical_theme.dart';
import '../../logs/data/log_providers.dart';
import '../data/backup_importer.dart';
import '../data/backup_providers.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  /// Bitácoras desmarcadas (por defecto todas están marcadas).
  final _deselected = <String>{};
  bool _busy = false;
  String _busyLabel = '';

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // -------------------------------------------------------------- exportar

  Future<File?> _buildZip(List<String> ids) async {
    setState(() {
      _busy = true;
      _busyLabel = 'Empaquetando…';
    });
    try {
      return await ref.read(backupExporterProvider).createZip(ids);
    } catch (e) {
      _snack('No se pudo crear el respaldo: $e');
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share(List<String> ids) async {
    final zip = await _buildZip(ids);
    if (zip == null || !mounted) return;
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(zip.path)],
          subject: 'Respaldo Tactical Log',
        ),
      );
    } catch (e) {
      _snack('No se pudo compartir: $e');
    }
  }

  Future<void> _saveAs(List<String> ids) async {
    final zip = await _buildZip(ids);
    if (zip == null || !mounted) return;
    try {
      final bytes = await zip.readAsBytes();
      final out = await FilePicker.saveFile(
        dialogTitle: 'Guardar respaldo',
        fileName: p.basename(zip.path),
        bytes: bytes,
        allowedExtensions: ['zip'],
      );
      if (out == null) return;

      // En escritorio el selector solo devuelve la ruta: hay que escribir.
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        await File(out.toFilePath()).writeAsBytes(bytes);
      }
      _snack('Respaldo guardado.');
    } catch (e) {
      _snack('No se pudo guardar: $e');
    }
  }

  // -------------------------------------------------------------- importar

  Future<void> _import() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    final path = files.isEmpty ? null : files.first.path;
    if (path == null || !mounted) return;

    final importer = ref.read(backupImporterProvider);
    setState(() {
      _busy = true;
      _busyLabel = 'Leyendo respaldo…';
    });

    try {
      final opened = await importer.open(File(path));
      if (!mounted) {
        await opened.dispose();
        return;
      }
      setState(() => _busy = false);
      await context.push('/backup/restore', extra: opened);
    } on BackupFormatException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('No se pudo abrir el archivo: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // -------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final logs = ref.watch(logSummariesProvider).value ?? const [];
    final selected = [
      for (final l in logs)
        if (!_deselected.contains(l.id)) l.id,
    ];
    final canExport = selected.isNotEmpty && !_busy;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('RESPALDOS',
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
          if (_busy)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_busyLabel,
                  style:
                      TacticalTheme.mono(size: 12, color: cs.onSurfaceVariant)),
            ),

          // ---- Exportar
          const _SectionLabel('EXPORTAR'),
          if (logs.isEmpty)
            Text('Aún no hay bitácoras que respaldar.',
                style: TextStyle(color: cs.onSurfaceVariant))
          else ...[
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  for (final l in logs)
                    CheckboxListTile(
                      value: !_deselected.contains(l.id),
                      onChanged: _busy
                          ? null
                          : (v) => setState(() {
                                if (v == true) {
                                  _deselected.remove(l.id);
                                } else {
                                  _deselected.add(l.id);
                                }
                              }),
                      secondary:
                          Icon(iconFor(l.icon), color: Color(l.accentColor)),
                      title: Text(l.name),
                      subtitle: Text(
                        '${l.entryCount.toString().padLeft(3, '0')} ENTRADAS',
                        style: TacticalTheme.mono(
                            size: 11, color: cs.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: canExport ? () => _share(selected) : null,
                    icon: const Icon(Icons.ios_share),
                    label: const Text('COMPARTIR'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: canExport ? () => _saveAs(selected) : null,
                    icon: const Icon(Icons.save_alt),
                    label: const Text('GUARDAR EN…'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Compartir permite enviarlo a Drive, correo, etc. '
              '"Guardar en…" lo deja en la carpeta que elijas.',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ],

          // ---- Importar
          const _SectionLabel('IMPORTAR'),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _import,
              icon: const Icon(Icons.folder_open),
              label: const Text('ELEGIR ARCHIVO .ZIP'),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Podrás elegir qué bitácoras restaurar y cómo hacerlo.',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),

          // ---- Drive (más adelante)
          const _SectionLabel('GOOGLE DRIVE'),
          Opacity(
            opacity: 0.5,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const ListTile(
                leading: Icon(Icons.cloud_outlined),
                title: Text('Respaldo en la nube'),
                subtitle: Text('Próximamente'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(text,
          style: TacticalTheme.mono(
              size: 11,
              letterSpacing: 2,
              color: Theme.of(context).colorScheme.onSurfaceVariant)),
    );
  }
}