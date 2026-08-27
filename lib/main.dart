import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'widgets/app_shell.dart';

void main() {
  runApp(const H2SSafeApp());
}

class H2SSafeApp extends StatelessWidget {
  const H2SSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      home: const AppShell(),
    );
  }
}
