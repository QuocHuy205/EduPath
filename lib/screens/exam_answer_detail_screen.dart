import 'package:flutter/material.dart';

import '../data/assessment.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/edupath_mark.dart';

class ExamAnswerDetailScreen extends StatefulWidget {
  const ExamAnswerDetailScreen({
    super.key,
    required this.result,
    required this.questions,
    required this.initialIndex,
  });

  final AssessmentResult result;
  final List<StudyQuestion> questions;
  final int initialIndex;

  @override
  State<ExamAnswerDetailScreen> createState() => _ExamAnswerDetailScreenState();
}

class _ExamAnswerDetailScreenState extends State<ExamAnswerDetailScreen> {
  late int _index = widget.initialIndex;
  final _scroll = ScrollController();

  void _go(int index) {
    setState(() => _index = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_index];
    final result = widget.result;
    final number =
        result.questions.indexWhere((item) => item.id == question.id) + 1;
    final answer = result.answers[question.id];
    final correct = answer == question.correctIndex;
    final status = correct
        ? 'Đúng'
        : answer == null
        ? 'Chưa trả lời'
        : 'Sai';
    final statusColor = correct
        ? AppColors.success
        : answer == null
        ? AppColors.warning
        : AppColors.error;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          correct ? 'Chi tiết câu trả lời' : 'Chi tiết câu sai',
          style: AppTheme.h2.copyWith(fontSize: 17),
        ),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 20), child: EduPathMark()),
        ],
      ),
      body: SafeArea(
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(19, 32, 19, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Câu $number / ${result.questions.length}',
                    style: AppTheme.h2.copyWith(fontSize: 17),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 23,
                      vertical: 10,
                    ),
                    child: Text(
                      status,
                      style: AppTheme.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  left: BorderSide(color: AppColors.info, width: 4),
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NỘI DUNG ĐỀ BÀI', style: AppTheme.caption),
                  const SizedBox(height: 12),
                  Text(question.prompt, style: AppTheme.h3),
                ],
              ),
            ),
            const SizedBox(height: 24),
            for (final (index, option) in question.options.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 62),
                  decoration: BoxDecoration(
                    color: index == answer
                        ? correct
                              ? AppColors.primaryLight
                              : const Color(0xFFFFF0EF)
                        : Colors.white,
                    border: Border.all(
                      color: index == answer ? statusColor : Colors.transparent,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: index == answer
                            ? statusColor
                            : AppColors.border,
                        foregroundColor: index == answer
                            ? Colors.white
                            : AppColors.textPrimary,
                        child: Text(String.fromCharCode(65 + index)),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          option,
                          style: AppTheme.body.copyWith(
                            fontSize: 13,
                            fontWeight: index == answer
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Card(
              color: Colors.white,
              elevation: 1,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.menu_book_outlined,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('Lời giải chi tiết', style: AppTheme.h3),
                        ),
                      ],
                    ),
                    const Divider(),
                    Text(question.explanation, style: AppTheme.body),
                    const SizedBox(height: 12),
                    Text(
                      'Đáp án đúng · ${String.fromCharCode(65 + question.correctIndex)}. ${question.correctAnswer}',
                      style: AppTheme.body.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: _index == 0 ? null : () => _go(_index - 1),
              child: const Text('Câu trước'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _index == widget.questions.length - 1
                  ? null
                  : () => _go(_index + 1),
              child: const Text('Câu tiếp theo →'),
            ),
          ],
        ),
      ),
    );
  }
}
