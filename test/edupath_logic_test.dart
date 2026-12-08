import 'package:edupath/data/app_store.dart';
import 'package:edupath/data/assessment.dart';
import 'package:edupath/data/course_catalog.dart';
import 'package:edupath/data/question_bank.dart';
import 'package:edupath/data/study_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Dữ liệu phiên demo tách khỏi tài khoản đã đăng ký', () async {
    final store = AppStore();
    await store.register(
      'Tài khoản đăng ký',
      'account@example.edu.vn',
      'Original123',
    );
    await store.signOut();
    expect(await store.signIn('account@example.edu.vn', '1'), isFalse);
    await store.startDemoSession();
    expect(store.isSignedIn, isTrue);
    expect(store.name, isNot('Tài khoản đăng ký'));
    await store.saveProfile({'name': 'Bản demo'});
    await store.signOut();
    expect(await store.signIn('account@example.edu.vn', 'Original123'), isTrue);
    expect(store.name, 'Tài khoản đăng ký');
  });
  test('Phiên thi tính đúng số câu và khóa kết quả khi nộp lại', () {
    final start = DateTime(2026, 1, 1, 8);
    final session = AssessmentSession(
      kind: AssessmentKind.exam,
      title: 'Đề mẫu',
      subject: QuestionBank.math,
      questions: QuestionBank.questionsFor(QuestionBank.math).take(3).toList(),
      startedAt: start,
      timeLimit: const Duration(minutes: 5),
    );
    expect(session.index, 0);
    expect(session.answerFor(session.current), isNull);
    session.select(session.current.correctIndex, now: start);
    session.toggleFlag();
    session.moveTo(1);
    session.select((session.current.correctIndex + 1) % 4, now: start);
    session.moveTo(0);
    expect(session.isFlagged(session.current), isTrue);
    final result = session.finish(now: start.add(const Duration(minutes: 6)));
    expect([result.correct, result.incorrect, result.skipped], [1, 1, 1]);
    expect(result.percent, 33);
    expect(result.duration, const Duration(minutes: 5));
    expect(identical(session.finish(), result), isTrue);
    expect(session.retry().answeredCount, 0);
  });

  test('Ngân hàng luyện tập có đủ 30 câu cho từng mức độ', () {
    for (final (subject, topic) in [
      (QuestionBank.math, 'Ôn tập kiến thức cơ bản'),
      for (final topic in QuestionBank.computingTopics)
        (QuestionBank.computing, topic),
    ]) {
      final questions = QuestionBank.questionsFor(subject, topic: topic);
      for (final difficulty in [1, 2, 3]) {
        expect(
          questions
              .where((question) => question.difficulty == difficulty)
              .length,
          greaterThanOrEqualTo(30),
        );
      }
      expect(
        questions.map((question) => question.id).toSet().length,
        questions.length,
      );
    }
  });

  test('Tìm tiếng Việt và lọc kết quả theo loại nội dung', () {
    final plain = StudySearch.find('TOAN CAO CAP', const SearchFilters());
    final accented = StudySearch.find('Toán cao cấp', const SearchFilters());
    expect(
      plain.map((entry) => entry.title),
      accented.map((entry) => entry.title),
    );
    expect(plain, isNotEmpty);
    final documents = StudySearch.find(
      'toan cao cap',
      const SearchFilters(type: StudyContent.document),
    );
    expect(documents.single.title, 'Đề cương Toán cao cấp');
    expect(StudySearch.find('zzz', const SearchFilters()), isEmpty);
  });

  test('Lưu hồ sơ, lịch, mục tiêu và tiến độ qua lần mở lại', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final store = AppStore(preferences: preferences);
    final course = CourseCatalog.byTitle('Tiếng Anh cơ bản')!;
    expect(
      await store.register('Nguyễn An', 'an@example.edu.vn', 'MatKhauDemo123'),
      isTrue,
    );
    await store.saveProfile({'name': 'Nguyễn An mới'});
    await store.savePlan('goals', {'title': 'Mục tiêu kiểm thử'});
    await store.savePlan('schedule', {'title': 'Lịch kiểm thử'});
    await store.updateLesson(course.id, 'lesson-1', complete: true);
    final result = QuestionBank.exam(QuestionBank.math, 'Đề thử').finish();
    await store.recordAssessment(result);
    await store.recordAssessment(result);

    final reopened = AppStore(preferences: preferences);
    expect(reopened.isSignedIn, isTrue);
    expect(reopened.name, 'Nguyễn An mới');
    expect(reopened.goals.single['title'], 'Mục tiêu kiểm thử');
    expect(reopened.schedule.single['title'], 'Lịch kiểm thử');
    expect(reopened.completedLessons(course.id), ['lesson-1']);
    final savedResult = AssessmentResult.fromRecord(
      reopened.assessmentHistory.single,
    )!;
    expect(savedResult.questions.length, result.questions.length);
    expect(
      preferences.getString('edupath.local.v1'),
      isNot(contains('MatKhauDemo123')),
    );
    await reopened.signOut();
    expect(
      await reopened.signIn('an@example.edu.vn', 'MatKhauDemo123'),
      isTrue,
    );
  });

  test('Bài thảo luận, lượt thích và trả lời lưu theo môn học', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final store = AppStore(preferences: preferences);
    await store.addDiscussionPost(
      courseId: 'informatics',
      category: 1,
      message: 'Cách dùng hàm SUM?',
    );
    final id = store.courseDiscussion('informatics').single['id'] as String;
    await Future.wait([
      store.updateDiscussion(id),
      store.updateDiscussion(id, reply: 'Dùng SUM(A1:A5) để tính tổng.'),
    ]);
    final reopened = AppStore(preferences: preferences);
    final post = reopened.courseDiscussion('informatics').single;
    expect(post['liked'], isTrue);
    expect(post['replies'], ['Dùng SUM(A1:A5) để tính tổng.']);
    expect(reopened.courseDiscussion('course_1'), isEmpty);
  });

  test(
    'Sửa một buổi lặp giữ nguyên các buổi khác và trạng thái hoàn thành',
    () async {
      final store = AppStore();
      final first = DateTime(2026, 12, 7);
      final next = offsetScheduleDay(first, 1);
      final edited = offsetScheduleDay(first, 3);
      final plan = {
        'id': 'recurring-test',
        'title': 'Học theo lịch',
        'repeat': 1,
        'date': scheduleDateKey(first),
        'start': 480,
        'end': 510,
      };
      await store.savePlan('schedule', plan);
      await store.toggleScheduleComplete('recurring-test', next);
      await store.editScheduleOccurrence(
        id: 'recurring-test',
        occurrence: next,
        edit: {
          ...plan,
          'date': scheduleDateKey(edited),
          'title': 'Buổi đã dời',
        },
      );
      final original = store.schedule.firstWhere(
        (item) => item['id'] == 'recurring-test',
      );
      final occurrence = store.schedule.firstWhere(
        (item) => item['title'] == 'Buổi đã dời',
      );
      expect(scheduleOccurs(original, next), isFalse);
      expect(scheduleOccurs(original, offsetScheduleDay(first, 2)), isTrue);
      expect(scheduleOccurs(occurrence, edited), isTrue);
      expect(scheduleCompleted(occurrence, edited), isTrue);
      expect(scheduleCompleted(original, next), isFalse);
    },
  );
}
