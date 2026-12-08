import 'package:flutter/material.dart';

import '../data/course_catalog.dart';
import '../data/mock_data.dart';
import '../data/question_bank.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import '../widgets/edupath_mark.dart';
import 'course_document_screen.dart';

class CourseMaterialsScreen extends StatefulWidget {
  const CourseMaterialsScreen({super.key, required this.course});

  final CourseModel course;

  @override
  State<CourseMaterialsScreen> createState() => _CourseMaterialsScreenState();
}

typedef _Material = ({String title, int category, String text});

class _CourseMaterialsScreenState extends State<CourseMaterialsScreen> {
  static const _filters = ['Tất cả', 'Bài giảng', 'Bài tập', 'Đề thi'];
  late final _materials = _makeMaterials();
  int _category = 0;
  String _query = '';

  List<_Material> _makeMaterials() {
    final course = widget.course;
    final chapters = CourseCatalog.lessons(course).where((item) => !item.quiz);
    final notes = chapters
        .map((item) => '${item.title}\n${CourseCatalog.notes(course, item)}')
        .join('\n\n');
    final questions = QuestionBank.questionsFor(course.title);
    final exercises = questions.take(5).toList();
    final sampleExam = questions.skip(5).take(10).toList();
    return [
      (title: 'Giáo trình ${course.title}', category: 1, text: notes),
      for (final chapter in chapters)
        (
          title: 'Tóm tắt chương ${chapter.chapter} · ${chapter.title}',
          category: 1,
          text: CourseCatalog.notes(course, chapter),
        ),
      if (exercises.isNotEmpty)
        (
          title: 'Bài tập ôn tập',
          category: 2,
          text: exercises
              .map(
                (item) =>
                    '${item.prompt}\nĐáp án: ${item.correctAnswer}\n${item.explanation}',
              )
              .join('\n\n'),
        ),
      if (sampleExam.isNotEmpty)
        (
          title: 'Đề thi mẫu',
          category: 3,
          text: [
            for (final (index, item) in sampleExam.indexed)
              '${index + 1}. ${item.prompt}\n${item.options.join('\n')}',
            'Đáp án',
            for (final (index, item) in sampleExam.indexed)
              '${index + 1}. ${item.correctAnswer}',
          ].join('\n\n'),
        ),
    ];
  }

  void _open(_Material material) {
    Navigator.of(context).push(
      AppSlideRoute(
        page: Scaffold(
          appBar: AppBar(title: Text(material.title)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [SelectableText(material.text, style: AppTheme.body)],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = normalizeSearch(_query);
    final visible = _materials
        .where(
          (item) =>
              (_category == 0 || item.category == _category) &&
              normalizeSearch(
                '${item.title} ${widget.course.title}',
              ).contains(query),
        )
        .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CourseSectionHeader(title: 'Tài liệu môn học'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CourseSectionFilters(
                labels: _filters,
                selected: _category,
                onSelect: (category) => setState(() => _category = category),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 22, 15),
              child: CourseSectionSearch(
                hint: 'Tìm kiếm tài liệu...',
                onChanged: (query) => setState(() => _query = query),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const Center(child: Text('Không tìm thấy tài liệu.'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      separatorBuilder: (_, _) => const SizedBox(height: 15),
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final material = visible[index];
                        return Material(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Color(0xFFDFEAE3)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _open(material),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 66,
                                    height: 66,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: index.isEven
                                          ? const Color(0xFFFFF0E8)
                                          : const Color(0xFFE4F2FF),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      '▤',
                                      style: TextStyle(
                                        fontSize: 26,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          material.title,
                                          style: AppTheme.body.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'TXT · ${_filters[material.category]}',
                                          style: AppTheme.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Lưu ${material.title}',
                                    color: AppColors.primary,
                                    icon: const Icon(
                                      Icons.download_outlined,
                                      size: 18,
                                    ),
                                    onPressed: () => saveCourseText(
                                      context,
                                      key:
                                          '${widget.course.id} ${material.title}',
                                      title: material.title,
                                      content: material.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

class CourseSectionHeader extends StatelessWidget {
  const CourseSectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 20, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const EduPathMark(),
        const SizedBox(height: 10),
        Row(
          children: [
            const BackButton(),
            Expanded(
              child: Text(title, style: AppTheme.h2.copyWith(fontSize: 18)),
            ),
          ],
        ),
      ],
    ),
  );
}

class CourseSectionFilters extends StatelessWidget {
  const CourseSectionFilters({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, label) in labels.indexed)
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == labels.length - 1 ? 0 : 8),
            child: Semantics(
              selected: index == selected,
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () => onSelect(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: index == selected
                          ? AppColors.primary
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 2,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTheme.caption.copyWith(
                        fontSize: 10,
                        color: index == selected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: index == selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class CourseSectionSearch extends StatelessWidget {
  const CourseSectionSearch({
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      constraints: const BoxConstraints(minHeight: 44),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      hintText: hint,
      hintStyle: AppTheme.body.copyWith(color: AppColors.textSecondary),
      prefixIcon: const Icon(
        Icons.search,
        size: 18,
        color: AppColors.textSecondary,
      ),
      prefixIconConstraints: const BoxConstraints.tightFor(
        width: 40,
        height: 40,
      ),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}
