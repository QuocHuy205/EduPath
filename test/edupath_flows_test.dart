import 'package:edupath/data/app_store.dart';
import 'package:edupath/data/assessment.dart';
import 'package:edupath/data/course_catalog.dart';
import 'package:edupath/data/question_bank.dart';
import 'package:edupath/screens/account_setup_screen.dart';
import 'package:edupath/screens/course_materials_screen.dart';
import 'package:edupath/screens/create_goal_screen.dart';
import 'package:edupath/screens/create_schedule_screen.dart';
import 'package:edupath/screens/edit_profile_screen.dart';
import 'package:edupath/screens/exam_room_screen.dart';
import 'package:edupath/screens/login_screen.dart';
import 'package:edupath/screens/practice_question_screen.dart';
import 'package:edupath/screens/search_result_screen.dart';
import 'package:edupath/screens/weekly_schedule_screen.dart';
import 'package:edupath/screens/main_navigation_screen.dart';
import 'package:edupath/screens/notification_list_screen.dart';
import 'package:edupath/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> show(WidgetTester tester, AppStore store, Widget screen) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      AppStoreScope(
        store: store,
        child: MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.lightTheme,
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Trang chủ và thanh điều hướng trên màn hình hẹp', (
    tester,
  ) async {
    await show(tester, AppStore(), const MainNavigationScreen());
    await tester.binding.setSurfaceSize(const Size(320, 630));
    await tester.pumpAndSettle();
    expect(find.text('Khám phá'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Đăng nhập demo chấp nhận tên và mật khẩu tùy ý', (tester) async {
    final store = AppStore();
    await show(tester, store, const LoginScreen());
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'demo');
    await tester.enterText(fields.at(1), '1');
    final button = find.text('Đăng nhập');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(MainNavigationScreen), findsOneWidget);
    expect(store.isDemoSession, isTrue);
  });

  testWidgets('Tài liệu môn học lọc đúng khi tìm và đọc nội dung', (
    tester,
  ) async {
    await show(
      tester,
      AppStore(),
      CourseMaterialsScreen(course: CourseCatalog.byTitle(QuestionBank.math)!),
    );
    await tester.tap(find.text('Bài giảng'));
    await tester.enterText(find.byType(TextField), 'dao ham');
    await tester.pumpAndSettle();
    expect(find.text('Giáo trình Toán cao cấp'), findsNothing);
    final note = find.textContaining('Tóm tắt chương 3');
    expect(note, findsOneWidget);
    await tester.tap(note);
    await tester.pumpAndSettle();
    expect(find.textContaining('Đạo hàm đo tốc độ biến thiên'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Thông báo lịch học đánh dấu đọc và xóa theo từng buổi', (
    tester,
  ) async {
    final store = AppStore();
    await show(tester, store, const NotificationListScreen());
    expect(find.text('Chưa đọc (1)'), findsOneWidget);
    await tester.ensureVisible(find.text('Xem thông báo'));
    await tester.tap(find.text('Xem thông báo'));
    await tester.pumpAndSettle();
    expect(find.text('Chi tiết thông báo'), findsOneWidget);
    await tester.binding.setSurfaceSize(const Size(320, 630));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Xóa thông báo'),
      160,
      scrollable: find.byType(Scrollable),
    );
    await tester.tap(find.text('Xóa thông báo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa đọc (0)'), findsOneWidget);
    expect(find.text('Không có thông báo trong mục này.'), findsOneWidget);
    expect(store.schedule, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Việc cần làm cập nhật thống kê sau khi hoàn thành', (
    tester,
  ) async {
    final store = AppStore();
    await show(tester, store, const TodayScheduleScreen());
    expect(find.text('0 / 1 nhiệm vụ hoàn thành'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('1 / 1 nhiệm vụ hoàn thành'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mã xác minh bản demo phải trùng với mã đang hiển thị', (
    tester,
  ) async {
    await show(
      tester,
      AppStore(),
      const VerifyAccountScreen(email: 'an@example.edu.vn'),
    );
    final visible = tester
        .widget<Text>(find.textContaining('Mã dùng thử '))
        .data!;
    final code = visible.split(' ').last;
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '000000');
    await tester.pump();
    await tester.ensureVisible(find.text('Xác minh'));
    await tester.tap(find.text('Xác minh'));
    await tester.pumpAndSettle();
    expect(find.text('Mã xác minh chưa đúng.'), findsOneWidget);
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await tester.ensureVisible(find.text('Xác minh'));
    await tester.tap(find.text('Xác minh'));
    await tester.pumpAndSettle();
    expect(find.text('Mã xác minh chưa đúng.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lưu hồ sơ và tạo mục tiêu, lịch học từ biểu mẫu', (
    tester,
  ) async {
    final store = AppStore();
    await show(tester, store, const EditProfileScreen());
    final profileField = find.byType(TextField).first;
    await tester.ensureVisible(profileField);
    await tester.enterText(profileField, 'Nguyễn An');
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();
    expect(store.name, 'Nguyễn An');

    await show(tester, store, const CreateGoalScreen());
    final goalField = find.byType(TextField).first;
    await tester.ensureVisible(goalField);
    await tester.enterText(goalField, 'Đọc một bài');
    await tester.tap(find.text('Lưu mục tiêu'));
    await tester.pumpAndSettle();
    expect(store.goals.first['title'], 'Đọc một bài');

    await show(tester, store, const CreateScheduleScreen());
    final scheduleField = find.byType(TextField).first;
    await tester.ensureVisible(scheduleField);
    await tester.enterText(scheduleField, 'Ôn bảng tính');
    await tester.ensureVisible(find.text('Lưu kế hoạch học'));
    await tester.tap(find.text('Lưu kế hoạch học'));
    await tester.pumpAndSettle();
    expect(store.schedule.first['title'], 'Ôn bảng tính');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Phòng thi chuyển câu và chỉ nộp sau xác nhận', (tester) async {
    final store = AppStore();
    final questions = QuestionBank.questionsFor(
      QuestionBank.math,
    ).take(2).toList();
    final attempt = AssessmentSession(
      kind: AssessmentKind.exam,
      title: 'Đề kiểm thử',
      subject: QuestionBank.math,
      questions: questions,
      timeLimit: const Duration(minutes: 5),
    );
    await show(tester, store, ExamRoomScreen(attempt: attempt));
    expect(find.text('1/2'), findsOneWidget);
    expect(attempt.answeredCount, 0);
    await tester.tap(find.text(questions.first.correctAnswer));
    await tester.tap(find.text('Câu tiếp theo'));
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('Xác nhận nộp bài'), findsNothing);
    await tester.tap(find.text('Nộp bài'));
    await tester.pumpAndSettle();
    expect(find.text('Xác nhận nộp bài'), findsOneWidget);
    await tester.tap(find.text('Xác nhận nộp bài'));
    await tester.pumpAndSettle();
    expect(find.text('5.0 / 10'), findsOneWidget);
    expect(store.assessmentHistory.single['skipped'], 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Luyện tập phản hồi theo đáp án người dùng rồi chuyển câu', (
    tester,
  ) async {
    final store = AppStore();
    final questions = QuestionBank.questionsFor(
      QuestionBank.computing,
    ).take(2).toList();
    final attempt = AssessmentSession(
      kind: AssessmentKind.practice,
      title: 'Luyện kiểm thử',
      subject: QuestionBank.computing,
      questions: questions,
    );
    await show(tester, store, PracticeQuestionScreen(attempt: attempt));
    await tester.tap(find.text(questions.first.correctAnswer));
    await tester.pump();
    await tester.tap(find.text('Kiểm tra'));
    await tester.pumpAndSettle();
    expect(find.text('Chính xác'), findsOneWidget);
    await tester.tap(find.text('Câu tiếp theo'));
    await tester.pumpAndSettle();
    expect(find.text('Câu 2/2'), findsOneWidget);
    expect(find.text('Kết quả luyện tập'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tìm kiếm hiển thị trạng thái rỗng và dùng từ khóa gợi ý', (
    tester,
  ) async {
    await show(
      tester,
      AppStore(),
      const SearchResultScreen(initialQuery: 'zzzzzzz'),
    );
    expect(find.text('Không tìm thấy kết quả'), findsOneWidget);
    await tester.tap(find.text('Toán cao cấp'));
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy kết quả'), findsNothing);
    expect(find.text('Tìm thấy 0 kết quả'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
