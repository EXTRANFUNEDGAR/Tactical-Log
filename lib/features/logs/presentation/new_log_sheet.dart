import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/log_icons.dart';
import '../../../core/theme/tactical_theme.dart';
import '../data/log_providers.dart';

Future<void> showNewLogSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _NewLogSheet(),
    );

class _NewLogSheet extends ConsumerStatefulWidget {
  const _NewLogSheet();

  @override
  ConsumerState<_NewLogSheet> createState() => _NewLogSheetState();
}

class _NewLogSheetState extends ConsumerState<_NewLogSheet> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  int _color = TacticalColors.accents.first;
  String _icon = kLogIcons.keys.first;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);

    await ref.read(logRepositoryProvider).create(
          name: _name.text,
          description: _desc.text,
          icon: _icon,
          accentColor: _color,
        );

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('NUEVA BITÁCORA',
                style: TacticalTheme.mono(
                    size: 14, weight: FontWeight.w700, letterSpacing: 2)),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('COLOR',
                style: TacticalTheme.mono(size: 11, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                for (final c in TacticalColors.accents)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _color == c ? cs.onSurface : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('ÍCONO',
                style: TacticalTheme.mono(size: 11, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in kLogIcons.entries)
                  ChoiceChip(
                    label: Icon(e.value, size: 20),
                    selected: _icon == e.key,
                    onSelected: (_) => setState(() => _icon = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text('CREAR',
                    style: TacticalTheme.mono(
                        weight: FontWeight.w700, letterSpacing: 2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}