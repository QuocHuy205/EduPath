import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/assessment.dart';
import '../data/question_bank.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class PracticeExplanationScreen extends StatelessWidget {
  const PracticeExplanationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final question = QuestionBank.questionsFor(QuestionBank.computing).first;
    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: PracticeExplanationContent(
            question: question,
            canAdvance: false,
          ),
        ),
      ),
    );
  }
}

class PracticeExplanationContent extends StatelessWidget {
  const PracticeExplanationContent({
    super.key,
    required this.question,
    this.canAdvance = true,
  });

  final StudyQuestion question;
  final bool canAdvance;

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final saved = store.isQuestionSaved(question.id);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Giải thích đáp án', style: AppTheme.h2),
            const SizedBox(height: AppTheme.space24),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space16),
                child: Text(
                  'Đáp án đúng: ${String.fromCharCode(65 + question.correctIndex)}. ${question.correctAnswer}',
                  style: AppTheme.h3,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.space16),
            Text(question.explanation, style: AppTheme.body),
            const SizedBox(height: AppTheme.space24),
            Text('Kiến thức liên quan', style: AppTheme.h3),
            Text(question.topic, style: AppTheme.bodySmall),
            const SizedBox(height: AppTheme.space16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppTheme.space8,
              children: [
                TextButton(
                  onPressed: () async {
                    try {
                      await store.toggleSavedQuestion(question.id);
                    } catch (_) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Chưa thể lưu câu hỏi.')),
                      );
                    }
                  },
                  child: Text(saved ? 'Bỏ lưu câu hỏi' : 'Lưu câu hỏi'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(canAdvance),
                  child: Text(canAdvance ? 'Câu tiếp theo' : 'Đóng'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
