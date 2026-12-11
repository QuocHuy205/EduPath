# EduPath · Báo cáo Phase 1

## Kết luận

**PHASE 1 COMPLETED — READY FOR PHASE 2.**

Phase 1 hoàn thành phần nền Flutter, Trang chủ v3, điều hướng chính và bộ tài liệu bàn giao. Phạm vi đối chiếu trực quan của đợt này là Trang chủ và thanh điều hướng trên Android.

## Workspace và phạm vi

- **PASS** Workspace `D:\AndroidStudioProjects\EduPath`, Git root trùng workspace. Remote `origin` là `https://github.com/QuocHuy205/EduPath.git`. Nhánh `main`, HEAD ban đầu và cuối đợt là `b34a425`. Working tree sạch khi bắt đầu.
- **PASS** Mọi chỉnh sửa Phase 1 nằm trong working tree của repo. Kết nối Figma được dùng ở chế độ đọc. Package Android vẫn là `com.example.edupath`.
- **PASS** Tài liệu bàn giao liệt kê đúng 50 frame có ảnh trong `design/`, node Figma, file Flutter, điểm vào, đích, trạng thái và phase. [Bản đồ màn hình và sơ đồ User Flow](EDUPATH_SCREEN_MAP.md)

## Nền tảng và điều hướng

- **FIX** Gộp hai khai báo `ChapterModel` thành một model dùng `int`. Màn chi tiết định dạng số chương hai chữ số khi hiển thị và đọc chương, thời lượng, số bài học từ môn đã chọn.
- **MERGE** Dùng một catalog kết quả với mẫu Toán cao cấp theo Figma. Giữ `SearchResultScreen` và `CourseDetailScreen`. Hai bản song song `SearchResultsScreen` và `SubjectDetailScreen` chỉ trỏ tới nhau, nên được loại bỏ sau khi kiểm tra toàn bộ nơi sử dụng. Hai lời gọi constructor có tham số thừa được xử lý cùng việc hợp nhất.
- **KEEP** Tận dụng `AppColors`, `AppTheme`, `AppCard`, `AppButton`, `AppChip`, `AppTextField`, route chuyển cảnh và các màn đích hiện có.
- **IMPROVE** Dùng một `AppBottomNavigation` và một trạng thái tab. Trang chủ, Khám phá, Học tập, Yêu thích và Cá nhân được giữ trong cùng `IndexedStack`. Chọn tab ở màn phụ quay về shell hiện tại. Back đóng màn chi tiết trước, rồi đưa tab cấp chính về Trang chủ. Hàng chip ở các màn liên quan có thể xuống dòng khi thiếu chiều rộng.
- **FIX** Cá nhân mở trực tiếp Hồ sơ 81. Các lối vào Môn học của tôi, Lịch học, Thông báo, Cài đặt và Trợ giúp nằm cuối nội dung hồ sơ. Đăng xuất vẫn truy cập được từ Cài đặt. Màn 13 và 15 có thanh dưới dùng chung. Tìm kiếm nhập được truy vấn, sử dụng catalog mẫu và báo đúng số kết quả.

## Trang chủ v3 và Design System

- **REBUILD** Dựng từ frame v3 393 × 1380. Header và thanh dưới cố định, nội dung cuộn dọc, danh sách môn cuộn ngang. Ô tìm kiếm cao 44, banner chuẩn cao 148 và ảnh thẻ môn rộng 114 tại chiều rộng tham chiếu. Header dùng vùng an toàn của Android.
- **PASS** Có đầy đủ truy cập nhanh, môn gợi ý và phần trăm tiến độ, kế hoạch hôm nay, bài học sắp tới và bốn lối tắt. Nút Kiểm tra mở danh sách đề thi. Nút Bắt đầu học mở chương 3 Kinh tế vi mô. Flashcards dẫn tới thư viện như prototype, Cheat Sheet mở chế độ đề cương và Hỏi đáp dẫn tới Trợ giúp.
- **IMPROVE** Chuẩn hóa wordmark, thanh tiến độ và thanh điều hướng thành widget dùng chung. Bổ sung các token nền, viền, chữ phụ, kích thước icon và vùng chạm cho Core UI. Bộ màu và các variant của màn cũ tiếp tục dùng theme hiện có.
- **ADD** Hai chế độ mới tái sử dụng màn 27 và 32 cho tài liệu đề cương và bài học đang tiếp nối. Hồ sơ có nhóm liên kết bổ sung trong vùng cuộn để giữ các đích của menu cũ. [Figma Trang chủ v3](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=990-6)

## Assets

- **PASS** Khôi phục năm ảnh thiếu `study_plan.png`, `video_thumbnail_math.png`, `quiz_result_badge.png`, `thumb_review_1.png` và `thumb_review_2.png` từ Figma. Màn 35 dùng khung ảnh theo tỷ lệ của huy hiệu gốc.
- **PASS** Thay ba ảnh bìa môn bằng nguồn Figma và thêm ảnh minh họa, logo, icon Trang chủ, năm icon tab, bộ lọc, tải và tùy chọn. Dùng lớp ảnh nguyên bản và vùng cắt của Figma cho banner. Tách nền phẳng của các glyph đơn sắc khi cần đặt trên nhiều nền.
- **PASS** Kiểm tra 54 đường dẫn hình và icon, kể cả đường dẫn ghép theo tên. `pubspec.yaml` khai báo đúng thư mục. `ImageSlot` hiển thị ảnh trực tiếp và vùng dự phòng có nhãn trợ năng nếu tải lỗi.
- **PASS** Đóng gói Inter 400, 500, 600, 700 và 800 cùng giấy phép OFL. Cấu hình Google Fonts dùng tệp cục bộ trong bản chạy.

## Kiểm thử và bản build

| Kiểm tra | Kết quả | Bằng chứng |
|---|---|---|
| `flutter --version`, `flutter doctor -v`, `flutter pub get` | **PASS** | Flutter 3.47.9, Dart 3.13.7. Doctor nhận Android SDK và emulator. Có cảnh báo giấy phép Android và thành phần Windows desktop. Android debug build thành công trên cấu hình hiện tại. |
| `flutter analyze --no-pub` | **PASS** | Ban đầu 13 lỗi và một cảnh báo thư mục asset. Kết quả cuối **No issues found**. |
| `flutter test --no-pub` | **PASS** | **6/6**. Kiểm tra khởi động, catalog, các tab qua màn tìm kiếm, Back, các nút Trang chủ và cuộn hai chiều ở 393 và 360 logical pixels. |
| `flutter build apk --debug --no-pub` | **PASS** | [app-debug.apk](../build/app/outputs/flutter-apk/app-debug.apk). Flutter cảnh báo trước về các phiên bản Gradle, AGP và Kotlin trong tương lai. |
| Chạy và đối chiếu Android | **PASS** | Emulator Android 13 `emulator-5556`, mật độ 440 dpi. 1080 × 2340 tương đương khoảng 393 logical pixels, 990 × 2178 tương đương 360 logical pixels. Đã khôi phục kích thước emulator sau khi thử. |
| Kiểm tra toàn bộ 50 màn và thiết bị thật | **NOT TESTED** | Đối chiếu trực quan từng màn và kiểm thử các luồng nghiệp vụ đầy đủ thuộc Phase 2–4. |

Ảnh Android đã xem lại: [Trang chủ 393](../build/phase1/verification/home_393_top.png) · [Nội dung sau khi cuộn](../build/phase1/verification/home_393_scroll.png) · [Danh sách cuộn ngang](../build/phase1/verification/home_393_horizontal.png) · [Trang chủ 360](../build/phase1/verification/home_360_top.png) · [Năm tab](../build/phase1/verification/tabs_393.png). Ảnh xác nhận header và thanh dưới đứng yên khi cuộn, nhãn Tiếng Anh nằm trên một dòng, mỗi tab hiển thị đúng màn và Back từ Cá nhân quay về Trang chủ. Log của phiên đối chiếu chưa ghi nhận tràn layout, lỗi tải font, lỗi tài nguyên hoặc crash.

Sai khác còn thấy ở mức chi tiết gồm vị trí chào người dùng theo vùng an toàn Android và một số sai số căn lề, ảnh cắt và nhịp chữ theo mật độ điểm ảnh. Ảnh kiểm thử là bằng chứng bố cục và luồng, chưa phải nghiệm thu pixel cho tất cả màn.

**NOT TESTED** Lần chụp bổ sung lúc bàn giao. ADB báo danh sách thiết bị trống. Các ảnh liên kết ở trên lấy từ phiên emulator đã kiểm tra thành công.

## File thay đổi

- Dữ liệu và khởi động: `lib/data/mock_data.dart`, `lib/main.dart`, `lib/navigation/app_tab_scope.dart`.
- Theme và widget: `app_colors.dart`, `app_theme.dart`, `app_bottom_navigation.dart`, `app_progress_bar.dart`, `app_wordmark.dart`, `image_slot.dart`.
- Màn Flutter: `home_screen.dart`, `main_navigation_screen.dart`, `login_screen.dart`, `register_screen.dart`, `subject_categories_screen.dart`, `search_screen.dart`, `search_result_screen.dart`, `course_detail_screen.dart`, `course_content_screen.dart`, `lecture_video_screen.dart`, `quiz_result_screen.dart`, `practice_list_screen.dart`, `mock_exam_list_screen.dart`, `favorites_screen.dart`, `my_courses_screen.dart`, `my_documents_screen.dart`, `overall_progress_screen.dart`, `subject_progress_screen.dart`, `monthly_schedule_screen.dart`, `notification_list_screen.dart`, `student_profile_screen.dart`, `help_center_screen.dart`, `dev_menu_screen.dart`. Hai bản song song nêu trên đã được loại khỏi repo.
- Tài nguyên và kiểm thử: `pubspec.yaml`, `assets/fonts/`, `assets/icons/`, các ảnh ghi ở mục Assets, `test/widget_test.dart`.
- Bàn giao: `docs/EDUPATH_SCREEN_MAP.md` và báo cáo này.

## Phần tiếp tục

- **Phase 2** Hoàn thiện áp dụng bộ lọc, các loại kết quả, bài giảng và tiến độ theo bài. Dùng chung trạng thái luyện tập qua 45–47. Thêm 54A và 54B trong phòng thi, rồi đồng bộ trạng thái nộp và kết quả. Các đích Flashcards, Cheat Sheet và Hỏi đáp hiện phục vụ luồng demo bằng thư viện, đề cương và Trợ giúp.
- **Phase 3** Hoàn thiện 08–10, hồ sơ và mục tiêu, dùng form 74 cho chế độ sửa 75, bổ sung lưu trạng thái cục bộ khi cần.
