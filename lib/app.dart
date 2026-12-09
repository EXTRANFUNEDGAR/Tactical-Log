import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/trash/presentation/trash_screen.dart';
import 'features/search/presentation/search_screen.dart';

import 'core/theme/tactical_theme.dart';
import 'features/backup/data/backup_importer.dart';
import 'features/backup/presentation/backup_screen.dart';
import 'features/backup/presentation/restore_screen.dart';
import 'features/entries/presentation/entry_detail_screen.dart';
import 'features/entries/presentation/entry_editor_screen.dart';
import 'features/logs/presentation/fields_screen.dart';
import 'features/logs/presentation/home_screen.dart';
import 'features/logs/presentation/log_screen.dart';
import 'features/settings/data/settings.dart';
import 'features/settings/presentation/settings_screen.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'log/:id',
          builder: (_, state) => LogScreen(logId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'fields',
              builder: (_, state) =>
                  FieldsScreen(logId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'new',
              builder: (_, state) =>
                  EntryEditorScreen(logId: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'entry/:entryId',
              builder: (_, state) => EntryDetailScreen(
                  entryId: state.pathParameters['entryId']!),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, state) => EntryEditorScreen(
                    logId: state.pathParameters['id']!,
                    entryId: state.pathParameters['entryId'],
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'backup',
          builder: (_, _) => const BackupScreen(),
          routes: [
            GoRoute(
              path: 'restore',
              builder: (_, state) {
                final backup = state.extra;
                if (backup is! OpenedBackup) {
                  return const Scaffold(
                    body: Center(child: Text('Respaldo no disponible.')),
                  );
                }
                return RestoreScreen(backup: backup);
              },
            ),
          ],
        ),
        GoRoute(
          path: 'settings',
          builder: (_, _) => const SettingsScreen(),
        ),
                GoRoute(
          path: 'trash',
          builder: (_, _) => const TrashScreen(),
        ),
                GoRoute(
          path: 'search',
          builder: (_, _) => const SearchScreen(),
        ),
      ],
    ),
  ],
);

class TacticalApp extends ConsumerWidget {
  const TacticalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));

    return MaterialApp.router(
      title: 'Tactical Log',
      debugShowCheckedModeBanner: false,
      theme: TacticalTheme.light(),
      darkTheme: TacticalTheme.dark(),
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}