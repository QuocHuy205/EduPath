import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/course_catalog.dart';
import '../data/study_schedule.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import '../widgets/edupath_mark.dart';
import 'course_materials_screen.dart';
import 'schedule_detail_screen.dart';

class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({super.key, required this.notice});

  final ScheduleNotice notice;

  Future<void> _dismiss(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa thông báo?'),
        content: const Text('Buổi học vẫn có trong lịch của bạn.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    try {
      await AppStore.read(context).dismissNotice(notice.id);
      if (context.mounted) Navigator.of(context).pop();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chưa thể xóa thông báo.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = CourseCatalog.byTitle(notice.subject);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.chevron_left, color: AppColors.primary),
        ),
        title: Text(
          'Chi tiết thông báo',
          style: AppTheme.h2.copyWith(fontSize: 18),
        ),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 16), child: EduPathMark()),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 102),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notice.isExam
                              ? 'NHẮC NHỞ KỲ THI'
                              : 'NHẮC NHỞ LỊCH HỌC',
                          style: AppTheme.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(notice.title, style: AppTheme.h3),
                        Text(
                          scheduleDate(notice.date),
                          style: AppTheme.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _section(
              'NỘI DUNG THÔNG BÁO',
              Text(
                notice.notes.isEmpty
                    ? 'Bạn có một buổi học trong lịch cá nhân.'
                    : notice.notes,
                style: AppTheme.body,
              ),
              minHeight: 172,
            ),
            const SizedBox(height: 22),
            _section(
              'THÔNG TIN LỊCH',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notice.subject, style: AppTheme.h3),
                  const SizedBox(height: 8),
                  Text(
                    '${scheduleDate(notice.date)} · ${notice.time}',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
              minHeight: 150,
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 50)),
              onPressed: () => Navigator.of(context).push(
                AppSlideRoute(
                  page: ScheduleDetailScreen(
                    planId: notice.planId,
                    occurrence: notice.date,
                  ),
                ),
              ),
              child: const Text('Xem lịch học'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _dismiss(context),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Xóa thông báo'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                backgroundColor: Colors.white,
                minimumSize: const Size(0, 45),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            if (course != null) ...[
              const SizedBox(height: 22),
              _section(
                'NỘI DUNG LIÊN QUAN',
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tài liệu môn học'),
                  subtitle: Text(course.title),
                  titleTextStyle: AppTheme.body.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  subtitleTextStyle: AppTheme.caption,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    AppSlideRoute(page: CourseMaterialsScreen(course: course)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _section(String title, Widget content, {double minHeight = 77}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.body.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: minHeight,
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Align(
                  alignment: Alignment.topLeft,
                  heightFactor: 1,
                  child: content,
                ),
              ),
            ),
          ),
        ],
      );
}
