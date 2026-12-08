import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_route.dart';
import 'lecture_video_screen.dart';
import 'quiz_screen.dart';
import '../data/app_store.dart';
import '../data/course_catalog.dart';
import '../data/mock_data.dart';
import 'course_discussion_screen.dart';
import 'course_materials_screen.dart';

/// Màn 32 – Nội dung khóa học
class CourseContentScreen extends StatefulWidget {
  const CourseContentScreen({super.key, this.course, this.initialLesson});

  final CourseModel? course;
  final CourseLesson? initialLesson;

  @override
  State<CourseContentScreen> createState() => _CourseContentScreenState();
}

class _CourseContentScreenState extends State<CourseContentScreen> {
  int _selectedFilter = 0;
  CourseModel get course =>
      CourseCatalog.canonical(widget.course ?? MockData.suggestedCourses.first);

  @override
  void initState() {
    super.initState();
    final lesson = widget.initialLesson;
    if (lesson != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open(lesson);
      });
    }
  }

  Future<void> _open(CourseLesson lesson) async {
    try {
      await AppStore.read(context).updateLesson(course.id, lesson.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa thể lưu vị trí đang học.')),
      );
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      AppSlideRoute(
        page: lesson.quiz
            ? QuizScreen(
                title: lesson.title,
                subject: course.title,
                courseId: course.id,
                lessonId: lesson.id,
              )
            : LectureVideoScreen(
                title: lesson.title,
                course: course,
                lesson: lesson,
              ),
      ),
    );
  }

  final List<String> _filters = [
    'Tất cả',
    'Bài giảng',
    'Tài liệu',
    'Thảo luận',
  ];

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final lessons = CourseCatalog.lessons(course);
    final completed = store.completedLessons(course.id);
    final progress = CourseCatalog.progress(course, completed);
    final last = lessons
        .where((lesson) => lesson.id == store.lastLesson(course.id))
        .firstOrNull;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.only(
                left: AppTheme.space4,
                right: AppTheme.space16,
                top: AppTheme.space8,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ), // TODO: thay icon Figma
                    color: AppColors.textPrimary,
                  ),
                  Expanded(
                    child: Text(
                      'Nội dung khóa học',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/images/logo.png',
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.space12),

            // Filter Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.asMap().entries.map((entry) {
                    final isSelected = _selectedFilter == entry.key;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppTheme.space8),
                      child: GestureDetector(
                        onTap: () {
                          if (entry.key >= 2) {
                            Navigator.of(context).push(
                              AppSlideRoute(
                                page: entry.key == 2
                                    ? CourseMaterialsScreen(course: course)
                                    : CourseDiscussionScreen(course: course),
                              ),
                            );
                            return;
                          }
                          setState(() => _selectedFilter = entry.key);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.space16,
                            vertical: AppTheme.space8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(20),
                            border: isSelected
                                ? null
                                : Border.all(color: AppColors.border, width: 1),
                          ),
                          child: Text(
                            entry.value,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? AppColors.textWhite
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: AppTheme.space16),

            // Scrollable Lessons
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress Card
                    Container(
                      padding: const EdgeInsets.all(AppTheme.space16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusCard,
                        ),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tiến độ học tập',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${(progress * 100).round()}%',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.space8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: AppColors.border,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppTheme.space8),
                          Text(
                            'Hoàn thành ${(progress * lessons.length).round()}/${lessons.length} bài học',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppTheme.space24),

                    Text(course.title, style: AppTheme.h2),
                    if (last != null)
                      TextButton(
                        onPressed: () => _open(last),
                        child: Text('Tiếp tục học · ${last.title}'),
                      ),
                    const SizedBox(height: AppTheme.space12),
                    for (final lesson in lessons.where(
                      (lesson) => _selectedFilter == 0 || !lesson.quiz,
                    )) ...[
                      _buildLessonCard(
                        context,
                        icon: completed.contains(lesson.id)
                            ? Icons.check_rounded
                            : lesson.quiz
                            ? Icons.description_outlined
                            : Icons.play_arrow_rounded,
                        iconBg: AppColors.primaryLight,
                        title: '${lesson.chapter} · ${lesson.title}',
                        subtitle: completed.contains(lesson.id)
                            ? 'Đã hoàn thành'
                            : lesson.quiz
                            ? 'Bài tập'
                            : 'Bài giảng',
                        onTap: () => _open(lesson),
                      ),
                      const SizedBox(height: AppTheme.space12),
                    ],
                    const SizedBox(height: AppTheme.space24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonCard(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.space16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: AppTheme.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.space4),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded, // TODO: thay icon Figma
              color: AppColors.primary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
