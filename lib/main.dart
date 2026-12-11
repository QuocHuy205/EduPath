import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'navigation/app_tab_scope.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const EduPathApp());
}

class EduPathApp extends StatefulWidget {
  const EduPathApp({super.key});

  @override
  State<EduPathApp> createState() => _EduPathAppState();
}

class _EduPathAppState extends State<EduPathApp> {
  final _tab = ValueNotifier(AppTab.home);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduPath',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const OnboardingScreen(),
      builder: (context, child) => AppTabScope(notifier: _tab, child: child!),
    );
  }
}
