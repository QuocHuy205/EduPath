import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/mock_data.dart';
import '../navigation/app_tab_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_progress_bar.dart';
import '../widgets/app_wordmark.dart';
import 'course_content_screen.dart';
import 'course_detail_screen.dart';
import 'help_center_screen.dart';
import 'mock_exam_list_screen.dart';
import 'monthly_schedule_screen.dart';
import 'my_documents_screen.dart';
import 'overall_progress_screen.dart';
import 'practice_list_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _gutter = AppTheme.space20;
  static const _goalCompleted = 2;
  static const _goalTotal = 3;

  void _open(BuildContext context, Widget screen, {String? routeName}) {
    Navigator.of(context).push(
      AppSlideRoute(
        page: screen,
        settings: RouteSettings(name: routeName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    void explore() => AppTabScope.select(context, AppTab.explore);
    void openSearch() => _open(context, const SearchScreen());
    void openPractice() => _open(
      context,
      const PracticeListScreen(),
      routeName: PracticeListScreen.routeName,
    );
    void openExams() => _open(context, const MockExamListScreen());
    void openDocuments() => _open(context, const MyDocumentsScreen());
    void openProgress() => _open(context, const OverallProgressScreen());

    final systemTop = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: AppColors.canvasSoft,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HomeHeader(systemTop: systemTop),
            Expanded(
              child: SingleChildScrollView(
                key: const PageStorageKey('home-vertical'),
                padding: const EdgeInsets.only(top: 14, bottom: 21),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _gutter),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppCard(
                            onTap: openSearch,
                            borderRadius: 12,
                            customBorder: Border.all(
                              color: AppColors.borderSoft,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppTheme.minTouchExtent,
                              ),
                              child: Row(
                                spacing: 12,
                                children: [
                                  const _HomeIcon('home_search'),
                                  Expanded(
                                    child: Text(
                                      'Tìm kiếm môn học, bài giảng...',
                                      style: _homeText(
                                        11,
                                        color: AppColors.labelMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _DailyBanner(onExplore: explore),
                          const SizedBox(height: 27),
                          _SectionHeading(
                            title: 'Truy cập nhanh',
                            actionText: 'Xem tất cả ›',
                            onTap: explore,
                          ),
                          const SizedBox(height: 21),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppTheme.space8,
                            children: [
                              Expanded(
                                child: _QuickAccessCard(
                                  label: 'Danh mục',
                                  icon: const _HomeIcon('home_categories'),
                                  background: AppColors.primaryLight,
                                  onTap: explore,
                                ),
                              ),
                              Expanded(
                                child: _QuickAccessCard(
                                  label: 'Luyện tập',
                                  icon: const _HomeIcon('home_practice'),
                                  background: const Color(0xFFDDF3FF),
                                  onTap: openPractice,
                                ),
                              ),
                              Expanded(
                                child: _QuickAccessCard(
                                  label: 'Kiểm tra',
                                  icon: const _HomeIcon('home_exam'),
                                  background: const Color(0xFFE8F8ED),
                                  onTap: openExams,
                                ),
                              ),
                              Expanded(
                                child: _QuickAccessCard(
                                  label: 'Tài liệu',
                                  icon: const _HomeIcon('home_documents'),
                                  background: const Color(0xFFFFF2D9),
                                  onTap: openDocuments,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 31),
                          _SectionHeading(
                            title: 'Môn học gợi ý cho bạn',
                            actionText: 'Xem tất cả ›',
                            onTap: explore,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    SingleChildScrollView(
                      key: const PageStorageKey('home-suggested-courses'),
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 27,
                        children: [
                          for (final course in MockData.suggestedCourses)
                            _SuggestedCourse(
                              course: course,
                              onOpen: () => _open(
                                context,
                                CourseDetailScreen(course: course),
                              ),
                              onProgress: openProgress,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _gutter),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SectionHeading(
                            title: 'Kế hoạch học tập hôm nay',
                            size: 17,
                            weight: FontWeight.w600,
                            actionText: 'Xem lịch ›',
                            actionSize: 11,
                            actionWeight: FontWeight.w400,
                            onTap: () =>
                                _open(context, const MonthlyScheduleScreen()),
                          ),
                          const SizedBox(height: 15),
                          _DailyPlan(
                            completed: _goalCompleted,
                            total: _goalTotal,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Bài học sắp tới',
                            style: _homeText(17, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 9),
                          _UpcomingLesson(
                            onTap: () => _open(
                              context,
                              const CourseContentScreen(
                                course: MockData.econCourse,
                                chapterNumber: 3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Lối tắt học tập',
                            style: _homeText(18, weight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            spacing: AppTheme.space8,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _StudyShortcut(
                                  title: 'Luyện đề thi thử',
                                  subtitle: 'Bộ câu hỏi các môn đại cương',
                                  icon: 'home_shortcut_exam',
                                  onTap: openExams,
                                ),
                              ),
                              Expanded(
                                child: _StudyShortcut(
                                  title: 'Flashcards ghi nhớ',
                                  subtitle: 'Công thức & khái niệm',
                                  icon: 'home_flashcards',
                                  onTap: openDocuments,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            spacing: AppTheme.space8,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _StudyShortcut(
                                  title: 'Cheat Sheet tóm tắt',
                                  subtitle: 'Đề cương cô đọng dễ nhớ',
                                  icon: 'home_cheat_sheet',
                                  onTap: () => _open(
                                    context,
                                    const MyDocumentsScreen(
                                      showStudyOutline: true,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _StudyShortcut(
                                  title: 'Hỏi đáp AI 24/7',
                                  subtitle: 'Giải đáp nhanh kiến thức',
                                  icon: 'home_help',
                                  onTap: () =>
                                      _open(context, const HelpCenterScreen()),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

TextStyle _homeText(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.textPrimary,
}) {
  return GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.2,
    letterSpacing: 0,
  );
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.systemTop});

  final double systemTop;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: math.max(0, 120 - systemTop)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(21, math.max(8, 34 - systemTop), 32, 16),
        child: Row(
          spacing: AppTheme.space8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text(
                    'Xin chào, ${MockData.currentUser.name} ! 👋',
                    style: _homeText(19, weight: FontWeight.w700),
                  ),
                  Text(
                    'Hôm nay bạn muốn học gì?',
                    style: _homeText(12, color: AppColors.labelMuted),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -10),
              child: const AppWordmark(),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyBanner extends StatelessWidget {
  const _DailyBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.highlight,
      borderRadius: 18,
      padding: EdgeInsets.zero,
      onTap: onExplore,
      child: Stack(
        children: [
          const Positioned(top: 6, right: 21, child: _HomeHero()),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 141, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Học mỗi ngày',
                  style: _homeText(
                    18,
                    color: AppColors.primary,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Tiến gần ước mơ',
                  style: _homeText(11, color: AppColors.labelMuted),
                ),
                const SizedBox(height: 19),
                Container(
                  width: 122,
                  constraints: const BoxConstraints(minHeight: 27),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    'Khám phá ngay →',
                    textAlign: TextAlign.center,
                    style: _homeText(
                      10,
                      color: AppColors.textWhite,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        width: 118,
        height: 121,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Figma's image-fill offset and scale on layer 990:38.
            Positioned(
              left: -118 * 5.7344,
              top: -121 * 0.1741,
              child: Image.asset(
                'assets/images/home_hero_source.png',
                width: 118 * 7.8769,
                height: 121 * 5.0945,
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.actionText,
    required this.onTap,
    this.size = 16,
    this.weight = FontWeight.w700,
    this.actionSize = 10,
    this.actionWeight = FontWeight.w700,
  });

  final String title;
  final String actionText;
  final VoidCallback onTap;
  final double size;
  final FontWeight weight;
  final double actionSize;
  final FontWeight actionWeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppTheme.space8,
      children: [
        Expanded(
          child: Text(title, style: _homeText(size, weight: weight)),
        ),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(right: 10, top: 3, bottom: 3),
            child: Text(
              actionText,
              style: _homeText(
                actionSize,
                color: AppColors.primary,
                weight: actionWeight,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.label,
    required this.icon,
    required this.background,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.flat,
      customBackgroundColor: background,
      borderRadius: 13,
      padding: const EdgeInsets.fromLTRB(3, 12, 3, 10),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 65),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            SizedBox(height: 28, child: Center(child: icon)),
            Text(
              label,
              textAlign: TextAlign.center,
              style: _homeText(11, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestedCourse extends StatelessWidget {
  const _SuggestedCourse({
    required this.course,
    required this.onOpen,
    required this.onProgress,
  });

  final CourseModel course;
  final VoidCallback onOpen;
  final VoidCallback onProgress;

  @override
  Widget build(BuildContext context) {
    const coverSize = 114.0;
    final borderRadius = BorderRadius.circular(AppTheme.radiusCard);
    final progress = (course.progress * 100).round();
    return SizedBox(
      width: coverSize,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: borderRadius,
            onTap: onOpen,
            child: Column(
              spacing: 8,
              children: [
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: ClipRRect(
                    borderRadius: borderRadius,
                    child: Image.asset(
                      course.coverImage!,
                      width: coverSize,
                      height: coverSize,
                      fit: BoxFit.cover,
                      cacheWidth: 456,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    course.title,
                    textAlign: TextAlign.center,
                    style: _homeText(13, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onProgress,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                spacing: 7,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Tiến độ học tập ',
                      children: [
                        TextSpan(
                          text: '$progress%',
                          style: _homeText(
                            9,
                            color: AppColors.primary,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: _homeText(9, color: AppColors.textSecondary),
                  ),
                  AppProgressBar(value: course.progress),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyPlan extends StatelessWidget {
  const _DailyPlan({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.flat,
      borderRadius: 12,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppTheme.space12,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: _HomeIcon('home_plan')),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 7,
                  children: [
                    Text(
                      'Hoàn thành mục tiêu mỗi ngày',
                      style: _homeText(13, weight: FontWeight.w600),
                    ),
                    Text(
                      '$completed/$total nhiệm vụ đã hoàn thành',
                      style: _homeText(11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppProgressBar(
            value: completed / total,
            color: AppColors.primaryAccent,
          ),
          const SizedBox(height: 10),
          Text(
            'Còn ${total - completed} bài luyện tập để đạt mục tiêu',
            style: _homeText(11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _UpcomingLesson extends StatelessWidget {
  const _UpcomingLesson({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.flat,
      borderRadius: 12,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 14, 8, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${MockData.econCourse.title} · Chương 3',
                  style: _homeText(14, weight: FontWeight.w600),
                ),
                const SizedBox(height: 7),
                Text(
                  'Ôn tập cung – cầu và làm 10 câu trắc nghiệm',
                  style: _homeText(11, color: AppColors.textSecondary),
                ),
                Text(
                  'Bắt đầu học →',
                  textAlign: TextAlign.end,
                  style: _homeText(
                    11,
                    weight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudyShortcut extends StatelessWidget {
  const _StudyShortcut({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.flat,
      borderRadius: 13,
      padding: const EdgeInsets.all(AppTheme.space12),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 77),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Center(child: _HomeIcon(icon)),
            ),
            const SizedBox(height: 8),
            Text(title, style: _homeText(12, weight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(subtitle, style: _homeText(9, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _HomeIcon extends StatelessWidget {
  const _HomeIcon(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/icons/$asset.png', excludeFromSemantics: true);
  }
}
