import 'package:edupath/data/mock_data.dart';
import 'package:edupath/main.dart';
import 'package:edupath/screens/screens.dart';
import 'package:edupath/widgets/app_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> _openHome(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const EduPathApp());
  await tester.pumpAndSettle();

  final loginLink = find.textContaining('Đã có tài khoản?', findRichText: true);
  await tester.ensureVisible(loginLink);
  await tester.tap(loginLink);
  await tester.pumpAndSettle();
  final loginButton = find.text('Đăng nhập');
  await tester.ensureVisible(loginButton);
  await tester.tap(loginButton);
  await tester.pumpAndSettle();
}

Finder _tab(String label) => find.descendant(
  of: find.byType(AppBottomNavigation),
  matching: find.text(label),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('EduPath app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EduPathApp());

    expect(find.text('HỌC TẬP THÔNG MINH'), findsOneWidget);
    expect(find.text('Bắt đầu ngay'), findsOneWidget);
    expect(find.text('Nền tảng học tập và ôn luyện'), findsOneWidget);
  });

  test(
    'Catalog returns stable course identities and integer chapter numbers',
    () {
      final courses = MockData.searchCourses(' Toán cao cấp ');
      expect(courses.map((course) => course.id).toSet(), hasLength(4));
      expect(courses.first, same(MockData.mathCourse));
      expect(courses.first.chapters.map((chapter) => chapter.number), [
        1,
        2,
        3,
        4,
      ]);
      expect(MockData.searchCourses('Kinh tế vi mô'), [MockData.econCourse]);
      expect(MockData.searchCourses('không có môn này'), isEmpty);
    },
  );

  testWidgets('Search results shares working tabs and Back returns Home', (
    tester,
  ) async {
    await _openHome(tester, const Size(393, 852));
    await tester.tap(find.text('Tìm kiếm môn học, bài giảng...'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Kinh tế vi mô');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Kết quả tìm kiếm'), findsOneWidget);
    expect(find.text('Tìm thấy 1 kết quả'), findsOneWidget);
    expect(find.byType(AppBottomNavigation), findsOneWidget);

    await tester.tap(_tab('Cá nhân'));
    await tester.pumpAndSettle();
    expect(find.text('Hồ sơ cá nhân'), findsOneWidget);
    expect(find.text('Kết quả tìm kiếm'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Học mỗi ngày'), findsOneWidget);

    for (final (tab, title) in [
      ('Khám phá', 'Danh mục môn học'),
      ('Học tập', 'Trung tâm học tập'),
      ('Yêu thích', 'Nội dung yêu thích'),
      ('Trang chủ', 'Học mỗi ngày'),
    ]) {
      await tester.tap(_tab(tab));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.byType(AppBottomNavigation), findsOneWidget);
    }
  });

  testWidgets('Home shortcuts open their intended routes', (tester) async {
    await _openHome(tester, const Size(393, 852));
    await tester.tap(find.text('Khám phá ngay →'));
    await tester.pumpAndSettle();
    expect(find.byType(SubjectCategoriesScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    const destinations = <(String, Type)>[
      ('Luyện tập', PracticeListScreen),
      ('Kiểm tra', MockExamListScreen),
      ('Tài liệu', MyDocumentsScreen),
      ('Toán cao cấp', CourseDetailScreen),
      ('Xem lịch ›', MonthlyScheduleScreen),
      ('Bắt đầu học →', CourseContentScreen),
      ('Luyện đề thi thử', MockExamListScreen),
      ('Flashcards ghi nhớ', MyDocumentsScreen),
      ('Cheat Sheet tóm tắt', MyDocumentsScreen),
      ('Hỏi đáp AI 24/7', HelpCenterScreen),
    ];
    for (final (label, destination) in destinations) {
      final shortcut = find.text(label);
      await tester.ensureVisible(shortcut);
      await tester.tap(shortcut);
      await tester.pumpAndSettle();
      expect(find.byType(destination), findsOneWidget, reason: label);
      expect(tester.takeException(), isNull, reason: label);
      if (destination == CourseContentScreen) {
        expect(find.text('Kinh tế vi mô · Chương 3'), findsOneWidget);
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
  });

  for (final width in [393.0, 360.0]) {
    testWidgets('Home scrolls in both axes at width $width', (tester) async {
      await _openHome(tester, Size(width, 800));
      final vertical = find.byKey(const PageStorageKey('home-vertical'));
      final horizontal = find.byKey(
        const PageStorageKey('home-suggested-courses'),
      );

      expect(find.text('Học mỗi ngày'), findsOneWidget);
      await tester.ensureVisible(horizontal);
      final initialX = tester.getTopLeft(find.text('Kinh tế vi mô')).dx;
      await tester.drag(horizontal, const Offset(-135, 0));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Kinh tế vi mô')).dx,
        lessThan(initialX),
      );

      await tester.drag(vertical, const Offset(0, -680));
      await tester.pumpAndSettle();
      expect(find.text('Lối tắt học tập').hitTestable(), findsOneWidget);
      expect(find.textContaining('Xin chào,').hitTestable(), findsOneWidget);
      expect(_tab('Trang chủ').hitTestable(), findsOneWidget);

      await tester.ensureVisible(find.text('Cheat Sheet tóm tắt'));
      await tester.tap(find.text('Cheat Sheet tóm tắt'));
      await tester.pumpAndSettle();
      expect(find.text('Đề cương ôn tập.pdf'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
