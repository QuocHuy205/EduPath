import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../data/course_catalog.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';

Future<void> saveCourseText(
  BuildContext context, {
  required String key,
  required String title,
  required String content,
}) async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    final filename = '${normalizeSearch(key).replaceAll(' ', '-')}.txt';
    final file = File('${directory.path}/$filename');
    await file.writeAsString('$title\n\n$content', flush: true);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã lưu $filename trên thiết bị.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa thể lưu tài liệu. Hãy thử lại.')),
      );
    }
  }
}

class CourseDocumentScreen extends StatelessWidget {
  const CourseDocumentScreen({super.key, required this.course, this.lesson});

  final CourseModel course;
  final CourseLesson? lesson;

  @override
  Widget build(BuildContext context) {
    final lessons = lesson == null
        ? CourseCatalog.lessons(course).where((item) => !item.quiz).toList()
        : [lesson!];
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson == null ? 'Tài liệu môn học' : 'Tài liệu bài giảng'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.space16),
          children: [
            Text(course.title, style: AppTheme.h1),
            const SizedBox(height: AppTheme.space8),
            Text('Đề cương học tập', style: AppTheme.body),
            for (final item in lessons) ...[
              const SizedBox(height: AppTheme.space24),
              Text(
                'Chương ${item.chapter} · ${item.title}',
                style: AppTheme.h3,
              ),
              const SizedBox(height: AppTheme.space8),
              Text(CourseCatalog.notes(course, item), style: AppTheme.body),
            ],
          ],
        ),
      ),
    );
  }
}
