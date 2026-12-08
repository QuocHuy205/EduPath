import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/assessment.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import 'assessment_review_screen.dart';
import 'assessment_state.dart';

class AssessmentHistoryScreen extends StatelessWidget {
  const AssessmentHistoryScreen({super.key, required this.kind});

  final AssessmentKind kind;

  @override
  Widget build(BuildContext context) {
    final history = AppStore.watch(
      context,
    ).assessmentHistory.where((record) => record['kind'] == kind.name).toList();
    final total = history.fold(0, (sum, item) => sum + (item['total'] as int));
    final correct = history.fold(
      0,
      (sum, item) => sum + (item['correct'] as int),
    );
    final title = switch (kind) {
      AssessmentKind.practice => 'Lịch sử luyện tập',
      AssessmentKind.quiz => 'Lịch sử bài kiểm tra',
      AssessmentKind.exam => 'Lịch sử thi thử',
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Image.asset('assets/images/logo.png', width: 80),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.space16),
          children: [
            Card(
              color: AppColors.primaryLight,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space16),
                child: Wrap(
                  spacing: AppTheme.space24,
                  runSpacing: AppTheme.space8,
                  children: [
                    Text('${history.length} bài đã làm', style: AppTheme.h3),
                    Text(
                      total == 0
                          ? 'Chưa có kết quả'
                          : 'Đúng $correct/$total câu',
                      style: AppTheme.h3,
                    ),
                  ],
                ),
              ),
            ),
            if (history.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppTheme.space24),
                child: Text(
                  'Hoàn thành một bài để xem kết quả tại đây.',
                  style: AppTheme.body,
                ),
              ),
            for (final item in history)
              Card(
                color: AppColors.cardBackground,
                elevation: 0,
                margin: const EdgeInsets.only(top: AppTheme.space12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppTheme.space16),
                  title: Text(item['title'] as String, style: AppTheme.h3),
                  subtitle: Text(
                    '${item['subject']}\n${item['correct']}/${item['total']} câu đúng · ${assessmentTime(Duration(seconds: item['seconds'] as int))}',
                  ),
                  trailing: Text(
                    '${item['percent']}%',
                    style: AppTheme.h3.copyWith(color: AppColors.primary),
                  ),
                  onTap: () {
                    final result = AssessmentResult.fromRecord(item);
                    if (result == null) return;
                    Navigator.of(context).push(
                      AppSlideRoute(
                        page: kind == AssessmentKind.exam
                            ? ExamAnalysisScreen(result: result)
                            : AssessmentReviewScreen(result: result),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
