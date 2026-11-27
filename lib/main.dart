
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/catalog/presentation/screens/rack_screen.dart';

void main() {
  runApp(const OffdayApp());
}

class OffdayApp extends StatelessWidget {
  const OffdayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offday',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RackScreen(),
    );
  }
}
