import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/welcome_screen.dart';

class RutaAmigaApp extends StatelessWidget {
  const RutaAmigaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RutaAmiga',
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}