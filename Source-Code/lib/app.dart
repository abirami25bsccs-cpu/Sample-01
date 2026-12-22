import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_screen.dart';

class AquapetApp extends StatelessWidget {
  const AquapetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aquapet',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const DashboardScreen(),
    );
  }
}
