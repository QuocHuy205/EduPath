import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../data/assessment.dart';
import '../data/question_bank.dart';
import 'assessment_state.dart';
import 'exam_result_screen.dart';
import 'submit_exam_screen.dart';

/// Màn 54 – Phòng thi (Làm bài thi thử chính thức)
class ExamRoomScreen extends StatefulWidget {
  const ExamRoomScreen({
    super.key,
    this.subjectTitle = QuestionBank.math,
    this.examTitle = 'Đề thi giữa kỳ 2026',
    this.attempt,
  });

  final String subjectTitle;
  final String examTitle;
  final AssessmentSession? attempt;

  @override
  State<ExamRoomScreen> createState() => _ExamRoomScreenState();
}

class _ExamRoomScreenState extends AssessmentState<ExamRoomScreen> {
  bool _confirming = false;
  bool _largeText = false;
  bool _selecting = false;

  @override
  AssessmentSession createSession() =>
      widget.attempt ??
      QuestionBank.exam(widget.subjectTitle, widget.examTitle);

  @override
  Widget resultPage(AssessmentResult result) =>
      ExamResultScreen(result: result, attempt: session);

  @override
  Future<void> complete() async {
    if (_selecting && mounted) Navigator.of(context).pop();
    _selecting = false;
    await super.complete();
  }

  Future<void> _pickQuestion() async {
    _selecting = true;
    final choice = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Column(
        children: [
          Text('Danh sách câu hỏi', style: AppTheme.h2),
          const SizedBox(height: AppTheme.space8),
          Text(
            'Đã trả lời ${session.answeredCount}/${session.questions.length}',
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(AppTheme.space16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 75,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: session.questions.length,
              itemBuilder: (context, index) {
                final question = session.questions[index];
                final answered = session.answerFor(question) != null;
                final flagged = session.isFlagged(question);
                return Semantics(
                  selected: session.index == index,
                  label:
                      'Câu ${index + 1}, ${answered ? 'đã trả lời' : 'chưa trả lời'}${flagged ? ', đã đánh dấu' : ''}',
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(index),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: flagged
                          ? AppColors.warningLight
                          : answered
                          ? AppColors.primaryLight
                          : AppColors.cardBackground,
                      side: BorderSide(
                        color: session.index == index
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Text('${index + 1}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
    _selecting = false;
    if (!mounted || choice == null || session.isFinished) return;
    setState(() => session.moveTo(choice));
  }

  @override
  Widget build(BuildContext context) {
    final question = session.current;
    final flagged = session.isFlagged(question);
    final time = assessmentTime(remaining ?? Duration.zero, hours: true);
    if (_confirming) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !saving) setState(() => _confirming = false);
        },
        child: SubmitExamScreen(
          subjectTitle: session.subject,
          examTitle: session.title,
          answeredCount: session.answeredCount,
          unansweredCount: session.unansweredCount,
          remainingTime: time,
          onConfirm: saving ? null : complete,
          onCancel: saving ? null : () => setState(() => _confirming = false),
        ),
      );
    }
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
                    tooltip: 'Thoát phòng thi',
                    onPressed: saving
                        ? null
                        : () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ), // TODO: thay icon Figma
                    color: AppColors.textPrimary,
                  ),
                  Expanded(
                    child: Text(
                      'Phòng thi',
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

            // Top Status Bar: Timer & Question Count
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.space16,
                vertical: AppTheme.space8,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space12,
                  vertical: AppTheme.space8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Timer pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space12,
                        vertical: AppTheme.space8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDE8E8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFF87171),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.alarm_rounded, // TODO: thay icon Figma
                            color: Color(0xFFDC2626),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),

                    TextButton.icon(
                      onPressed: saving ? null : _pickQuestion,
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.grid_view_rounded, size: 16),
                      label: Text(
                        '${session.index + 1}/${session.questions.length}',
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFE8E9FD),
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable Question Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space16,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.space8),

                    // Question Card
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
                          // Tags row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppTheme.space8,
                                      vertical: AppTheme.space4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0E7FF),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      session.subject,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4338CA),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppTheme.space8,
                                      vertical: AppTheme.space4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      question.topic,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.space8,
                                  vertical: AppTheme.space4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  const [
                                    'Cơ bản',
                                    'Thông hiểu',
                                    'Vận dụng',
                                  ][question.difficulty - 1],
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppTheme.space16),

                          // Question Title
                          Row(
                            children: [
                              Text(
                                'Câu ${session.index + 1}:',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '(${(10 / session.questions.length).toStringAsFixed(2)} điểm)',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.space8),

                          Text(
                            question.prompt,
                            style: GoogleFonts.inter(
                              fontSize: _largeText ? 20 : 16,
                              color: AppColors.textPrimary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: AppTheme.space16),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppTheme.space12),

                    Card(
                      elevation: 0,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: AppTheme.space8,
                        children: [
                          TextButton(
                            onPressed: () =>
                                setState(() => _largeText = !_largeText),
                            child: Text(_largeText ? 'A−' : 'A+'),
                          ),
                          TextButton.icon(
                            onPressed: saving
                                ? null
                                : () => setState(session.toggleFlag),
                            icon: Icon(
                              flagged ? Icons.bookmark : Icons.bookmark_border,
                            ),
                            label: Text(flagged ? 'Đã gắn cờ' : 'Gắn cờ'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.space8),

                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppTheme.space16,
                      children: [
                        TextButton(
                          onPressed: saving || session.index == 0
                              ? null
                              : () => setState(
                                  () => session.moveTo(session.index - 1),
                                ),
                          child: const Text('Câu trước'),
                        ),
                        TextButton(
                          onPressed: saving
                              ? null
                              : () => setState(() => _confirming = true),
                          child: const Text('Nộp bài'),
                        ),
                      ],
                    ),

                    // 4 Options
                    ...question.options.asMap().entries.map((entry) {
                      final index = entry.key;
                      final text = entry.value;
                      final isSelected = session.answerFor(question) == index;

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.space12,
                        ),
                        child: GestureDetector(
                          onTap: () {
                            setState(() => session.select(index));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.space16,
                              vertical: AppTheme.space16,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryLight
                                  : AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusCard,
                              ),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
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
                                        color: isSelected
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
                      );
                    }),

                    const SizedBox(height: AppTheme.space24),
                  ],
                ),
              ),
            ),

            // Bottom CTA: Câu tiếp theo →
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
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: saving || session.isLast
                        ? null
                        : () =>
                              setState(() => session.moveTo(session.index + 1)),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Câu tiếp theo',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textWhite,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded, // TODO: thay icon Figma
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
