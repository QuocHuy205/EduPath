import 'package:flutter/material.dart';

import '../data/assessment.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import 'exam_answer_detail_screen.dart';
import 'practice_explanation_screen.dart';
import 'practice_question_screen.dart';

class AssessmentReviewScreen extends StatefulWidget {
  const AssessmentReviewScreen({
    super.key,
    required this.result,
    this.attempt,
    this.wrongOnly = false,
  });

  final AssessmentResult result;
  final AssessmentSession? attempt;
  final bool wrongOnly;

  @override
  State<AssessmentReviewScreen> createState() => _AssessmentReviewScreenState();
}

class _AssessmentReviewScreenState extends State<AssessmentReviewScreen> {
  late bool _wrongOnly = widget.wrongOnly;

  void _retry() {
    final questions = widget.result.incorrectQuestions;
    final attempt = AssessmentSession(
      kind: AssessmentKind.practice,
      title: 'Luyện lại câu sai',
      subject: widget.result.subject,
      questions: questions,
    );
    Navigator.of(context).pushReplacement(
      AppSlideRoute(page: PracticeQuestionScreen(attempt: attempt)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final selected = _wrongOnly ? result.incorrectQuestions : result.questions;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.wrongOnly ? 'Xem lại câu sai' : 'Xem lại bài làm'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Image.asset('assets/images/logo.png', width: 80),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.space16,
                vertical: AppTheme.space8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Chỉ câu sai'),
                      selected: _wrongOnly,
                      onSelected: (_) => setState(() => _wrongOnly = true),
                    ),
                  ),
                  const SizedBox(width: AppTheme.space12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Tất cả'),
                      selected: !_wrongOnly,
                      onSelected: (_) => setState(() => _wrongOnly = false),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: selected.isEmpty
                  ? const Center(
                      child: Text('Bạn đã trả lời đúng tất cả các câu.'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppTheme.space16),
                      itemCount: selected.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppTheme.space16),
                      itemBuilder: (context, index) {
                        final question = selected[index];
                        final answer = result.answers[question.id];
                        final number = result.questions.indexOf(question) + 1;
                        final correct = answer == question.correctIndex;
                        return Card(
                          color: AppColors.cardBackground,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusCard,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppTheme.space16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Câu $number · ${correct
                                      ? 'Chính xác'
                                      : answer == null
                                      ? 'Chưa trả lời'
                                      : 'Câu trả lời chưa chính xác'}',
                                  style: AppTheme.h3,
                                ),
                                const SizedBox(height: AppTheme.space8),
                                Text(question.prompt, style: AppTheme.body),
                                const SizedBox(height: AppTheme.space8),
                                Text(
                                  'Bạn chọn: ${answer == null ? 'Chưa trả lời' : question.options[answer]}',
                                  style: AppTheme.bodySmall,
                                ),
                                Text(
                                  'Đáp án đúng: ${question.correctAnswer}',
                                  style: AppTheme.bodySmall,
                                ),
                                const SizedBox(height: AppTheme.space12),
                                TextButton(
                                  onPressed: result.kind == AssessmentKind.exam
                                      ? () => Navigator.of(context).push(
                                          AppSlideRoute(
                                            page: ExamAnswerDetailScreen(
                                              result: result,
                                              questions: selected,
                                              initialIndex: index,
                                            ),
                                          ),
                                        )
                                      : () => showModalBottomSheet<void>(
                                          context: context,
                                          showDragHandle: true,
                                          useSafeArea: true,
                                          isScrollControlled: true,
                                          builder: (_) =>
                                              PracticeExplanationContent(
                                                question: question,
                                                canAdvance: false,
                                              ),
                                        ),
                                  child: const Text('Xem giải thích →'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: result.incorrectQuestions.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space16),
                child: ElevatedButton(
                  onPressed: _retry,
                  child: Text(
                    'Luyện lại ${result.incorrectQuestions.length} câu',
                  ),
                ),
              ),
            ),
    );
  }
}

class ExamAnalysisScreen extends StatelessWidget {
  const ExamAnalysisScreen({super.key, required this.result, this.attempt});

  final AssessmentResult result;
  final AssessmentSession? attempt;

  @override
  Widget build(BuildContext context) {
    final topics = <String, List<StudyQuestion>>{};
    for (final question in result.questions) {
      topics.putIfAbsent(question.topic, () => []).add(question);
    }
    void review(bool wrongOnly) => Navigator.of(context).push(
      AppSlideRoute(
        page: AssessmentReviewScreen(
          result: result,
          attempt: attempt,
          wrongOnly: wrongOnly,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Phân tích kết quả')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.space16),
          children: [
            Card(
              color: AppColors.cardBackground,
              child: ListTile(
                title: Text(result.title),
                subtitle: Text('${result.score.toStringAsFixed(1)} / 10 điểm'),
                trailing: Text(
                  '${result.percent}%',
                  style: AppTheme.h2.copyWith(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.space24),
            Text('Tỉ lệ đúng theo chương', style: AppTheme.h2),
            for (final MapEntry(:key, :value) in topics.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTheme.space12),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text(key)),
                    Expanded(
                      flex: 3,
                      child: LinearProgressIndicator(
                        value:
                            value
                                .where(
                                  (question) =>
                                      result.answers[question.id] ==
                                      question.correctIndex,
                                )
                                .length /
                            value.length,
                        borderRadius: BorderRadius.circular(8),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppTheme.space24),
            OutlinedButton(
              onPressed: result.incorrectQuestions.isEmpty
                  ? null
                  : () => review(true),
              child: const Text('Luyện lại các câu sai'),
            ),
            ElevatedButton(
              onPressed: () => review(false),
              child: const Text('Xem câu trả lời'),
            ),
          ],
        ),
      ),
    );
  }
}
