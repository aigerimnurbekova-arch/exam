import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'router.dart';
import 'theme.dart';

class SneakerStoreApp extends StatefulWidget {
  const SneakerStoreApp({super.key});

  @override
  State<SneakerStoreApp> createState() => _SneakerStoreAppState();
}

class _SneakerStoreAppState extends State<SneakerStoreApp> {
  // Created once, so a theme change does not reset the navigation.
  final GoRouter router = createRouter();

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sneaker Store',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: context.watch<ThemeProvider>().themeMode,
      routerConfig: router,
    );
  }
}
