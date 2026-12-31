import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/qualiva_store.dart';

class QualivaApp extends StatefulWidget {
  const QualivaApp({super.key});

  @override
  State<QualivaApp> createState() => _QualivaAppState();
}

class _QualivaAppState extends State<QualivaApp> {
  final QualivaStore _store = QualivaStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          themeMode: _store.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: SplashScreen(store: _store),
        );
      },
    );
  }
}
