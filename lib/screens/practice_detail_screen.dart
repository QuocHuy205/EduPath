import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/assessment.dart';
import '../data/question_bank.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import '../widgets/edupath_mark.dart';
import '../widgets/widgets.dart';
import 'practice_setup_screen.dart';

class PracticeDetailScreen extends StatelessWidget {
  const PracticeDetailScreen({
    super.key,
    required this.title,
    required this.subject,
  });

  final String title;
  final String subject;

  @override
  Widget build(BuildContext context) {
    final history = AppStore.watch(context).assessmentHistory;
    final recent = history
        .where(
          (record) =>
              record['kind'] == AssessmentKind.practice.name &&
              record['title'] == title,
        )
        .firstOrNull;
    final tags = QuestionBank.questionsFor(
      subject,
      topic: title,
    ).map((question) => question.topic).toSet();
    void start() => Navigator.of(context).push(
      AppSlideRoute(
        page: PracticeSetupScreen(title: title, subject: subject),
      ),
    );

    return Scaffold(
      appBar: _practiceBar('Chi tiết bài luyện tập'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
          children: [
            AppCard(
              variant: AppCardVariant.highlight,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 108),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Luyện tập $title', style: AppTheme.h3),
                    const SizedBox(height: 8),
                    Text(subject, style: AppTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final (index, label) in [
                  '10–30 câu',
                  'Tuỳ thời gian',
                  'Tuỳ độ khó',
                ].indexed) ...[
                  if (index != 0) const SizedBox(width: 8),
                  Expanded(
                    child: AppCard(
                      child: Center(
                        child: Text(
                          label,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            Text('Chủ đề bao gồm', style: AppTheme.h3),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final tag in tags)
                  Chip(
                    label: Text(tag),
                    backgroundColor: AppColors.primaryLight,
                    side: const BorderSide(color: AppColors.primary),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lần làm gần nhất', style: AppTheme.h3),
                  const SizedBox(height: 8),
                  Text(
                    recent == null
                        ? 'Chưa làm bài này'
                        : '${recent['correct']}/${recent['total']} câu đúng (${recent['percent']}%)',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (subject == QuestionBank.computing)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    AppSlideRoute(
                      page: PracticeTopicScreen(initialTopic: title),
                    ),
                  ),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('Chọn chủ đề khác'),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: AppButton(text: 'Bắt đầu', height: 52, onPressed: start),
      ),
    );
  }
}

class PracticeTopicScreen extends StatefulWidget {
  const PracticeTopicScreen({super.key, this.initialTopic});

  final String? initialTopic;

  @override
  State<PracticeTopicScreen> createState() => _PracticeTopicScreenState();
}

class _PracticeTopicScreenState extends State<PracticeTopicScreen> {
  late final _selected = <String>{
    if (QuestionBank.computingTopics.contains(widget.initialTopic))
      widget.initialTopic!
    else if (widget.initialTopic != null)
      QuestionBank.computingTopics.first,
  };

  @override
  Widget build(BuildContext context) {
    final topics = QuestionBank.computingTopics;
    final all = _selected.length == topics.length;
    return Scaffold(
      appBar: _practiceBar('Chọn chủ đề luyện tập'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Chọn chương muốn luyện tập', style: AppTheme.h3),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                label: const Text('Chọn tất cả'),
                selected: all,
                onSelected: (value) => setState(() {
                  _selected.clear();
                  if (value) _selected.addAll(topics);
                }),
              ),
            ),
            const SizedBox(height: 16),
            for (final topic in topics)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Card(
                  elevation: 0,
                  color: AppColors.cardBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: CheckboxListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(topic, style: AppTheme.h3),
                    subtitle: Text(
                      '${QuestionBank.questionsFor(QuestionBank.computing, topic: topic).length} câu có sẵn',
                    ),
                    value: _selected.contains(topic),
                    onChanged: (value) => setState(() {
                      if (value == true) {
                        _selected.add(topic);
                      } else {
                        _selected.remove(topic);
                      }
                    }),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: AppButton(
          text: 'Tiếp tục (${_selected.length} chủ đề)',
          height: 52,
          onPressed: _selected.isEmpty
              ? null
              : () => Navigator.of(context).push(
                  AppSlideRoute(
                    page: PracticeSetupScreen(
                      title: _selected.length == 1
                          ? _selected.first
                          : 'Ôn tập nhiều chủ đề Tin học',
                      subject: QuestionBank.computing,
                      topics: _selected.toList(),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

PreferredSizeWidget _practiceBar(String title) => AppBar(
  title: Text(title),
  titleTextStyle: AppTheme.h2,
  backgroundColor: Colors.white,
  actions: const [
    Padding(padding: EdgeInsets.only(right: 16), child: EduPathMark()),
  ],
);
