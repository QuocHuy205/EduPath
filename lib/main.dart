import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/app_store.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_navigation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(
    EduPathApp(
      store: AppStore(preferences: await SharedPreferences.getInstance()),
    ),
  );
}

class EduPathApp extends StatefulWidget {
  const EduPathApp({super.key, this.store});

  final AppStore? store;

  @override
  State<EduPathApp> createState() => _EduPathAppState();
}

class _EduPathAppState extends State<EduPathApp> {
  late final AppStore _store = widget.store ?? AppStore();

  @override
  void dispose() {
    if (widget.store == null) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStoreScope(
      store: _store,
      child: MaterialApp(
        title: 'EduPath',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: _store.isSignedIn
            ? const MainNavigationScreen()
            : const OnboardingScreen(),
      ),
    );
  }
}
