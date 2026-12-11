import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation/app_tab_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../widgets/app_bottom_navigation.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'learning_center_screen.dart';
import 'student_profile_screen.dart';
import 'subject_categories_screen.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  static void open(BuildContext context) {
    final selection = AppTabScope.maybeOf(context);
    if (selection != null) selection.value = AppTab.home;
    Navigator.of(context).pushAndRemoveUntil(
      AppSlideRoute<void>(
        settings: const RouteSettings(name: AppTabScope.routeName),
        page: const MainNavigationScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = AppTabScope.maybeOf(context)?.value ?? AppTab.home;
    return PopScope<void>(
      canPop: tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && tab != AppTab.home) {
          AppTabScope.select(context, AppTab.home);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: AppColors.surface,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarContrastEnforced: false,
        ),
        child: Scaffold(
          body: IndexedStack(
            index: tab.index,
            children: const [
              HomeScreen(),
              SubjectCategoriesScreen(showBackButton: false),
              LearningCenterScreen(showBackButton: false),
              FavoritesScreen(showBackButton: false),
              StudentProfileScreen(showBackButton: false),
            ],
          ),
          bottomNavigationBar: const AppBottomNavigation(),
        ),
      ),
    );
  }
}
