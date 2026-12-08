import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../data/assessment.dart';
import '../data/question_bank.dart';
import 'assessment_state.dart';
import 'practice_explanation_screen.dart';
import 'practice_result_screen.dart';

/// Màn 45 – Màn hình câu hỏi (Luyện tập)
class PracticeQuestionScreen extends StatefulWidget {
  const PracticeQuestionScreen({
    super.key,
    this.attempt,
    this.previewFeedback = false,
  });

  final AssessmentSession? attempt;
  final bool previewFeedback;

  @override
  State<PracticeQuestionScreen> createState() => _PracticeQuestionScreenState();
}

class _PracticeQuestionScreenState
    extends AssessmentState<PracticeQuestionScreen> {
  bool _feedback = false;
  bool _explaining = false;

  @override
  AssessmentSession createSession() {
    final attempt =
        widget.attempt ??
        AssessmentSession(
          kind: AssessmentKind.practice,
          title: 'Kiến thức máy tính',
          subject: QuestionBank.computing,
          questions: QuestionBank.questionsFor(
            QuestionBank.computing,
            topic: 'Máy tính',
          ).take(10).toList(),
        );
    if (widget.previewFeedback) {
      attempt.select(
        (attempt.current.correctIndex + 1) % attempt.current.options.length,
      );
      attempt.checkCurrent();
      _feedback = true;
    }
    return attempt;
  }

  @override
  void initState() {
    super.initState();
    session;
  }

  @override
  Widget resultPage(AssessmentResult result) =>
      PracticeResultScreen(result: result, attempt: session);

  @override
  Future<void> complete() async {
    if (_explaining && mounted) Navigator.of(context).pop();
    _explaining = false;
    await super.complete();
  }

  void _advance() {
    if (session.isLast || session.isFinished) {
      complete();
      return;
    }
    setState(() {
      session.moveTo(session.index + 1);
      _feedback = session.showFeedback && session.isChecked(session.current);
    });
  }

  Future<void> _explain() async {
    _explaining = true;
    final shouldAdvance = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PracticeExplanationContent(question: session.current),
    );
    _explaining = false;
    if (mounted && shouldAdvance == true && !session.isFinished) _advance();
  }

  @override
  Widget build(BuildContext context) {
    final question = session.current;
    final selected = session.answerFor(question);
    final answeredCorrectly = selected == question.correctIndex;
    final total = session.questions.length;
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
                    tooltip: 'Quay lại',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ), // TODO: thay icon Figma
                    color: AppColors.textPrimary,
                  ),
                  Expanded(
                    child: Text(
                      _feedback
                          ? 'Phản hồi sau khi chọn đáp án'
                          : 'Màn hình câu hỏi',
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

            // Question Progress & Timer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Câu ${session.index + 1}/$total',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        remaining == null ? '' : assessmentTime(remaining!),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.space8),

                  // Segmented dash progress bar
                  Row(
                    children: List.generate(total, (index) {
                      final isCompleted = index < (session.index + 1);
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(
                            right: index < total - 1 ? 4 : 0,
                          ),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.space16),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category Tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space12,
                        vertical: AppTheme.space8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary, width: 1),
                      ),
                      child: Text(
                        question.topic,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppTheme.space16),

                    // Question Text
                    Text(
                      question.prompt,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: AppTheme.space24),

                    // 4 Options
                    ...question.options.asMap().entries.map((entry) {
                      final index = entry.key;
                      final text = entry.value;
                      final isSelected = selected == index;
                      final correctOption =
                          _feedback && index == question.correctIndex;
                      final wrongOption =
                          _feedback && isSelected && !correctOption;
                      final highlighted = isSelected || correctOption;
                      final tone = wrongOption
                          ? AppColors.error
                          : AppColors.primary;

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.space12,
                        ),
                        child: Semantics(
                          selected: isSelected,
                          button: true,
                          child: GestureDetector(
                            onTap: _feedback || saving
                                ? null
                                : () => setState(() => session.select(index)),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.space16,
                                vertical: AppTheme.space16,
                              ),
                              decoration: BoxDecoration(
                                color: highlighted
                                    ? (wrongOption
                                          ? AppColors.errorLight
                                          : AppColors.primaryLight)
                                    : AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusCard,
                                ),
                                border: Border.all(
                                  color: highlighted ? tone : AppColors.border,
                                  width: highlighted ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: highlighted
                                          ? tone
                                          : Colors.transparent,
                                      shape: BoxShape.circle,
                                      border: isSelected
                                          ? null
                                          : Border.all(
                                              color: AppColors.border,
                                              width: 1,
                                            ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(65 + index),
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: highlighted
                                              ? AppColors.textWhite
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.space16),
                                  Expanded(
                                    child: Text(
                                      text,
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: AppTheme.space24),
                    if (_feedback)
                      Text(
                        answeredCorrectly
                            ? 'Chính xác'
                            : 'Chưa đúng · Đáp án chính xác là ${String.fromCharCode(65 + question.correctIndex)}. ${question.correctAnswer}',
                        style: AppTheme.bodySmall.copyWith(
                          color: answeredCorrectly
                              ? AppColors.primary
                              : AppColors.error,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Bottom Navigation Buttons
            Container(
              padding: const EdgeInsets.all(AppTheme.space16),
              decoration: const BoxDecoration(
                color: AppColors.cardBackground,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Câu trước
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: saving
                              ? null
                              : _feedback
                              ? _explain
                              : session.index == 0
                              ? null
                              : () => setState(() {
                                  session.moveTo(session.index - 1);
                                  _feedback =
                                      session.showFeedback &&
                                      session.isChecked(session.current);
                                }),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusButton,
                              ),
                            ),
                          ),
                          child: Text(
                            _feedback ? 'Xem giải thích' : 'Câu trước',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.space12),
                    // Kiểm tra
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed:
                              saving ||
                                  (selected == null &&
                                      session.showFeedback &&
                                      !session.isFinished)
                              ? null
                              : () {
                                  if (session.isFinished ||
                                      _feedback ||
                                      !session.showFeedback) {
                                    _advance();
                                  } else {
                                    setState(() {
                                      session.checkCurrent();
                                      _feedback = true;
                                    });
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textWhite,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusButton,
                              ),
                            ),
                          ),
                          child: Text(
                            _feedback || !session.showFeedback
                                ? (session.isLast
                                      ? 'Xem kết quả'
                                      : 'Câu tiếp theo')
                                : 'Kiểm tra',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ),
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
