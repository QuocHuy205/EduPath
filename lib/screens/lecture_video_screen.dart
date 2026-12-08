import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../data/app_store.dart';
import '../data/course_catalog.dart';
import '../data/mock_data.dart';
import '../theme/app_route.dart';
import 'assessment_state.dart';
import 'course_document_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/image_slot.dart';

/// Màn 33 – Bài giảng video
class LectureVideoScreen extends StatefulWidget {
  final String title;
  final CourseModel? course;
  final CourseLesson? lesson;

  const LectureVideoScreen({
    super.key,
    this.title = '1.2 Giới hạn của hàm số',
    this.course,
    this.lesson,
  });

  @override
  State<LectureVideoScreen> createState() => _LectureVideoScreenState();
}

class _LectureVideoScreenState extends State<LectureVideoScreen> {
  VideoPlayerController? _video;
  bool _failed = false;
  bool _started = false;
  bool _saving = false;

  CourseModel get course =>
      CourseCatalog.canonical(widget.course ?? MockData.suggestedCourses.first);
  CourseLesson get lesson =>
      widget.lesson ??
      CourseCatalog.lessons(course)
          .where(
            (lesson) => normalizeSearch(
              widget.title,
            ).contains(normalizeSearch(lesson.title)),
          )
          .firstOrNull ??
      CourseCatalog.lessons(course).first;

  @override
  void initState() {
    super.initState();
    final asset = switch (normalizeSearch(lesson.title)) {
      'gioi han cua ham so' => 'assets/videos/math_limits.mp4',
      'he dieu hanh' => 'assets/videos/operating_systems.mp4',
      _ => null,
    };
    if (asset != null) {
      final controller = VideoPlayerController.asset(asset);
      _video = controller;
      controller
          .initialize()
          .then((_) {
            if (mounted) setState(() {});
          })
          .catchError((Object _) {
            if (mounted) setState(() => _failed = true);
          });
    }
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    final video = _video;
    if (video == null || !video.value.isInitialized) return;
    if (video.value.isPlaying) {
      await video.pause();
      return;
    }
    if (video.value.position >= video.value.duration) {
      await video.seekTo(Duration.zero);
    }
    if (!mounted) return;
    setState(() => _started = true);
    await video.play();
  }

  Future<void> _completeLesson() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await AppStore.read(
        context,
      ).updateLesson(course.id, lesson.id, complete: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chưa thể lưu tiến độ bài học.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _player(VideoPlayerController video) => AnimatedBuilder(
    animation: video,
    builder: (context, _) {
      final status = video.value;
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 1.6,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_started && status.isInitialized)
                VideoPlayer(video)
              else
                Image.asset(
                  'assets/images/video_thumbnail_math.png',
                  fit: BoxFit.cover,
                ),
              Align(
                alignment: Alignment.center,
                child: IconButton.filledTonal(
                  onPressed: status.isInitialized && !status.hasError
                      ? _togglePlayback
                      : null,
                  tooltip: status.isPlaying ? 'Tạm dừng video' : 'Phát video',
                  icon: Icon(
                    status.isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              if (status.isInitialized)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ColoredBox(
                    color: Colors.black54,
                    child: Row(
                      children: [
                        Expanded(
                          child: VideoProgressIndicator(
                            video,
                            allowScrubbing: true,
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                        Text(
                          '${assessmentTime(status.position)} / ${assessmentTime(status.duration)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Mở toàn màn hình',
                          color: Colors.white,
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (_) => Dialog(
                              backgroundColor: Colors.black,
                              child: AspectRatio(
                                aspectRatio: status.aspectRatio,
                                child: VideoPlayer(video),
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.fullscreen),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final video = _video;
    final key = 'lesson:${course.id}:${lesson.id}';
    final done = store.completedLessons(course.id).contains(lesson.id);
    final lessons = CourseCatalog.lessons(course);
    final next = lessons
        .skip(lessons.indexWhere((item) => item.id == lesson.id) + 1)
        .where((item) => !item.quiz)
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
                      'Bài giảng',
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

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppTheme.space12),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space16,
                      ),
                      child: video == null || _failed
                          ? Text(
                              _failed
                                  ? 'Không thể mở video mẫu. Bạn vẫn có thể đọc nội dung bài học.'
                                  : 'Bài học này có tài liệu đọc.',
                              style: AppTheme.bodySmall,
                            )
                          : _player(video),
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Title
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space16,
                      ),
                      child: Text(
                        widget.title,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppTheme.space16),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space16,
                      ),
                      child: Wrap(
                        spacing: AppTheme.space8,
                        runSpacing: AppTheme.space4,
                        children: [
                          TextButton.icon(
                            onPressed: () => store.toggleSaved(key),
                            icon: Icon(
                              store.isSaved(key)
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                            ),
                            label: Text(store.isSaved(key) ? 'Đã lưu' : 'Lưu'),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(
                                  text: '${course.title} · ${lesson.title}',
                                ),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đã sao chép tên bài học.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.share_outlined),
                            label: const Text('Sao chép'),
                          ),
                          FilledButton.icon(
                            onPressed: _saving || done ? null : _completeLesson,
                            icon: const Icon(Icons.check),
                            label: Text(
                              done ? 'Đã hoàn thành' : 'Đánh dấu đã học',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Description
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space16,
                      ),
                      child: Text(
                        CourseCatalog.notes(course, lesson),
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppTheme.space24),

                    // Section: Tài liệu đi kèm
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space16,
                      ),
                      child: Text(
                        'Tài liệu đi kèm',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.space12),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space16,
                      ),
                      child: ListTile(
                        tileColor: AppColors.cardBackground,
                        leading: const Icon(Icons.description_outlined),
                        title: Text('Tài liệu · ${lesson.title}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          AppSlideRoute(
                            page: CourseDocumentScreen(
                              course: course,
                              lesson: lesson,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (next != null)
                      Padding(
                        padding: const EdgeInsets.all(AppTheme.space16),
                        child: ListTile(
                          tileColor: AppColors.cardBackground,
                          leading: const ImageSlot(
                            assetPath: 'assets/images/thumb_next_lecture.png',
                            width: 72,
                            height: 48,
                          ),
                          title: Text(next.title),
                          subtitle: const Text('Bài giảng tiếp theo'),
                          onTap: () async {
                            await _video?.pause();
                            if (!context.mounted) return;
                            await store.updateLesson(course.id, next.id);
                            if (!context.mounted) return;
                            Navigator.of(context).pushReplacement(
                              AppSlideRoute(
                                page: LectureVideoScreen(
                                  title: next.title,
                                  course: course,
                                  lesson: next,
                                ),
                              ),
                            );
                          },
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
