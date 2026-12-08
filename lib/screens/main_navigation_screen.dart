import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_route.dart';
import '../data/app_store.dart';
import 'home_screen.dart';
import 'subject_categories_screen.dart';
import 'search_screen.dart';
import 'learning_center_screen.dart';
import 'favorites_screen.dart';
import 'my_courses_screen.dart';
import 'notification_list_screen.dart';
import 'monthly_schedule_screen.dart';
import 'student_profile_screen.dart';
import 'account_settings_screen.dart';
import 'logout_confirmation_screen.dart';
import 'help_center_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeScreen(
        onOpenSearch: () {
          Navigator.of(context).push(
            AppSlideRoute(page: SearchScreen(onSelectTab: _onTabSelected)),
          );
        },
        onOpenCategories: () {
          setState(() {
            _currentIndex = 1;
          });
        },
      ),
      const SubjectCategoriesScreen(showBackButton: false),
      const LearningCenterScreen(showBackButton: false),
      const FavoritesScreen(showBackButton: false),
      const _ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  0,
                  'Trang chủ',
                  Icons.home_rounded,
                  Icons.home_outlined,
                ),
                _buildNavItem(
                  1,
                  'Khám phá',
                  Icons.search_rounded,
                  Icons.search_rounded,
                ),
                _buildNavItem(
                  2,
                  'Học tập',
                  Icons.article_rounded,
                  Icons.article_outlined,
                ),
                _buildNavItem(
                  3,
                  'Yêu thích',
                  Icons.favorite_rounded,
                  Icons.favorite_outline_rounded,
                ),
                _buildNavItem(
                  4,
                  'Cá nhân',
                  Icons.person_rounded,
                  Icons.person_outline_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    String label,
    IconData activeIcon,
    IconData inactiveIcon,
  ) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;

    return Expanded(
      child: Semantics(
        selected: isSelected,
        button: true,
        child: InkWell(
          onTap: () => _onTabSelected(index),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : inactiveIcon,
                color: color,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen();

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.space24),
          child: Column(
            children: [
              const SizedBox(height: AppTheme.space16),
              InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: () {
                  Navigator.of(context).push(
                    AppSlideRoute(
                      settings: const RouteSettings(
                        name: StudentProfileScreen.routeName,
                      ),
                      page: const StudentProfileScreen(),
                    ),
                  );
                },
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryLight,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/banner_student.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.space16),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    AppSlideRoute(
                      settings: const RouteSettings(
                        name: StudentProfileScreen.routeName,
                      ),
                      page: const StudentProfileScreen(),
                    ),
                  );
                },
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          store.name,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: AppTheme.space8),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.space4),
                    Text(
                      store.activeEmail ?? AppStore.demoEmail,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.space24),
              _buildProfileOption(
                context,
                Icons.school_outlined,
                'Tiến độ học tập',
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(AppSlideRoute(page: const MyCoursesScreen()));
                },
              ),
              _buildProfileOption(
                context,
                Icons.calendar_month_outlined,
                'Lịch học & Thời khóa biểu',
                onTap: () {
                  Navigator.of(context).push(
                    AppSlideRoute(
                      settings: const RouteSettings(
                        name: MonthlyScheduleScreen.routeName,
                      ),
                      page: const MonthlyScheduleScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.notifications_outlined,
                'Thông báo',
                onTap: () {
                  Navigator.of(context).push(
                    AppSlideRoute(
                      settings: const RouteSettings(
                        name: NotificationListScreen.routeName,
                      ),
                      page: const NotificationListScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.settings_outlined,
                'Cài đặt tài khoản',
                onTap: () {
                  Navigator.of(context).push(
                    AppSlideRoute(
                      settings: const RouteSettings(
                        name: AccountSettingsScreen.routeName,
                      ),
                      page: const AccountSettingsScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.logout_rounded,
                'Đăng xuất tài khoản',
                onTap: () {
                  Navigator.of(context).push(
                    AppSlideRoute(
                      settings: const RouteSettings(
                        name: LogoutConfirmationScreen.routeName,
                      ),
                      page: const LogoutConfirmationScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.help_outline_rounded,
                'Trợ giúp & Hỗ trợ',
                onTap: () {
                  Navigator.of(context).push(
                    AppSlideRoute(
                      settings: const RouteSettings(
                        name: HelpCenterScreen.routeName,
                      ),
                      page: const HelpCenterScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    BuildContext context,
    IconData icon,
    String title, {
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.space12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.space16,
              vertical: AppTheme.space12,
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(width: AppTheme.space16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textSecondary,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
