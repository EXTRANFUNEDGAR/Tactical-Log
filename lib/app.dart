import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/tactical_theme.dart';
import 'features/logs/presentation/home_screen.dart'; 

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
  ],
);

class TacticalApp extends StatelessWidget {
  const TacticalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Tactical Log',
      debugShowCheckedModeBanner: false,
      theme: TacticalTheme.light(),
      darkTheme: TacticalTheme.dark(),
      themeMode: ThemeMode.system, // sigue el modo del teléfono
      routerConfig: _router,
    );
  }
}