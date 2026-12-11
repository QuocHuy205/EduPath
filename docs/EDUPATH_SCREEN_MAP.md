# EduPath · Bản đồ màn hình và luồng sử dụng

Phạm vi chính gồm 50 frame có ảnh trong `design/`. Tên và node ID lấy từ trang Edupath hiện tại. Màn 11 dùng **Trang chủ v3**, node `990:6`. Cột trạng thái mô tả quyết định đối với mã nguồn. Hai số ở cột Phase biểu thị phần nền đã thay đổi trong Phase 1 và phần nghiệp vụ tiếp tục ở phase sau.

## 50 màn chính

| Frame | Màn hình | Node Figma | File Dart | Nhóm | Điểm vào | Đích | Trạng thái | Phase |
|---|---|---|---|---|---|---|---|---|
| 01 | Chào mừng | [326:2390](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=326-2390) | [onboarding_screen.dart](../lib/screens/onboarding_screen.dart) | Khởi đầu | Mở app | 02, 05 | KEEP | 3 |
| 02 | Giới thiệu | [347:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=347-2) | [onboarding_walkthrough_screen.dart](../lib/screens/onboarding_walkthrough_screen.dart) | Khởi đầu | 01 | 03, 05 | KEEP | 3 |
| 03 | Giới thiệu 2 | [335:3](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=335-3) | [onboarding_walkthrough_screen.dart](../lib/screens/onboarding_walkthrough_screen.dart) | Khởi đầu | 02 | 04, 05 | KEEP | 3 |
| 04 | Giới thiệu 1 | [335:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=335-2) | [onboarding_walkthrough_screen.dart](../lib/screens/onboarding_walkthrough_screen.dart) | Khởi đầu | 03 | 05 | KEEP | 3 |
| 05 | Đăng nhập | [326:2331](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=326-2331) | [login_screen.dart](../lib/screens/login_screen.dart) | Tài khoản | 01–04, 90 | 11, 06, 08 | FIX | 1/3 |
| 06 | Đăng ký tài khoản | [334:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=334-2) | [register_screen.dart](../lib/screens/register_screen.dart) | Tài khoản | 05 | 11 hiện tại, 07 hoặc 10 dự kiến | FIX | 1/3 |
| 11 | Trang chủ | [990:6](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=990-6) | [home_screen.dart](../lib/screens/home_screen.dart) | Điều hướng chính | 05, 06, tab Trang chủ | 12, 13, 16, 27, 32, 41, 51, 61, 71, 91 | REBUILD | 1 |
| 12 | Danh mục môn học | [355:56](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-56) | [subject_categories_screen.dart](../lib/screens/subject_categories_screen.dart) | Khám phá | Tab Khám phá, lối tắt và banner 11 | 13, 15 dự kiến cho thẻ danh mục | FIX | 1/2 |
| 13 | Tìm kiếm | [355:113](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-113) | [search_screen.dart](../lib/screens/search_screen.dart) | Tìm kiếm | 11, 12 | 14, 15, các tab chính | FIX | 1/2 |
| 14 | Bộ lọc tìm kiếm | [356:158](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=356-158) | [search_filter_screen.dart](../lib/screens/search_filter_screen.dart) | Tìm kiếm | 13, 15 dự kiến | 15 sau khi áp dụng bộ lọc | IMPROVE | 2 |
| 15 | Kết quả tìm kiếm | [355:208](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-208) | [search_result_screen.dart](../lib/screens/search_result_screen.dart) | Tìm kiếm | 13, từ khóa mẫu | 16, các tab chính | MERGE | 1/2 |
| 16 | Chi tiết môn học | [355:258](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-258) | [course_detail_screen.dart](../lib/screens/course_detail_screen.dart) | Môn học | 11, 15, 17, 19, 62 | 31, 32 hoặc 36 theo hành động | MERGE | 1/2 |
| 17 | Môn học của tôi | [355:287](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-287) | [my_courses_screen.dart](../lib/screens/my_courses_screen.dart) | Môn học | 81 | 16, 61, 65, 71 hiện tại, 32 và 74 dự kiến | FIX | 1/2 |
| 19 | Nội dung yêu thích | [355:389](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-389) | [favorites_screen.dart](../lib/screens/favorites_screen.dart) | Cá nhân | Tab Yêu thích | 16 | FIX | 1/3 |
| 21 | Trung tâm học tập cá nhân | [362:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=362-2) | [learning_center_screen.dart](../lib/screens/learning_center_screen.dart) | Học tập | Tab Học tập | 26, 61, 71, 73 hiện tại, 32, 41 và 27 dự kiến | IMPROVE | 2 |
| 26 | Bài tập của tôi | [362:251](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=362-251) | [my_assignments_screen.dart](../lib/screens/my_assignments_screen.dart) | Học tập | 21, 77 | 34 | KEEP | 2 |
| 27 | Tài liệu của tôi | [362:307](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=362-307) | [my_documents_screen.dart](../lib/screens/my_documents_screen.dart) | Học tập | 11, 21 dự kiến | Danh sách tài liệu, chế độ Đề cương, xem tài liệu dự kiến | IMPROVE | 1/2 |
| 31 | Tổng quan khóa học trước đăng ký | [385:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=385-2) | [course_overview_screen.dart](../lib/screens/course_overview_screen.dart) | Môn học | 16, 77 | 32, 36 dự kiến | KEEP | 2 |
| 32 | Nội dung khóa học | [385:42](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=385-42) | [course_content_screen.dart](../lib/screens/course_content_screen.dart) | Học tập | 11, 31, 77 | 33, 34, 41 cho bản xem trước Kinh tế vi mô | IMPROVE | 1/2 |
| 33 | Bài giảng video | [385:99](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=385-99) | [lecture_video_screen.dart](../lib/screens/lecture_video_screen.dart) | Học tập | 32, 35, 73 | 36, bài tiếp theo dự kiến | FIX | 1/2 |
| 34 | Bài tập / Kiểm tra | [385:137](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=385-137) | [quiz_screen.dart](../lib/screens/quiz_screen.dart) | Học tập | 26, 32, 35 | 35 | IMPROVE | 2 |
| 35 | Kết quả bài tập | [385:177](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=385-177) | [quiz_result_screen.dart](../lib/screens/quiz_result_screen.dart) | Học tập | 34 | 33, 34, 47 dự kiến | FIX | 1/2 |
| 41 | Danh sách bài luyện tập | [408:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-2) | [practice_list_screen.dart](../lib/screens/practice_list_screen.dart) | Luyện tập | 11, 32, 48 | 44, 51, 42 dự kiến khi cần | KEEP | 2 |
| 44 | Thiết lập luyện tập | [408:139](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-139) | [practice_setup_screen.dart](../lib/screens/practice_setup_screen.dart) | Luyện tập | 41, 43 dự kiến | 45 | IMPROVE | 2 |
| 45 | Màn hình câu hỏi | [408:198](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-198) | [practice_question_screen.dart](../lib/screens/practice_question_screen.dart) | Luyện tập | 44, 48, 49, 73, 77 | 46, câu trước | FIX | 2 |
| 46 | Phản hồi sau khi chọn đáp án | [408:244](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-244) | [practice_feedback_screen.dart](../lib/screens/practice_feedback_screen.dart) | Luyện tập | 45 | 47, 48 hiện tại, 45 dự kiến cho câu tiếp theo | FIX | 2 |
| 47 | Giải thích đáp án | [408:296](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-296) | [practice_explanation_screen.dart](../lib/screens/practice_explanation_screen.dart) | Luyện tập | 46, 49 | 48, kiến thức liên quan 33 dự kiến | REBUILD | 2 |
| 48 | Kết quả luyện tập | [408:330](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-330) | [practice_result_screen.dart](../lib/screens/practice_result_screen.dart) | Luyện tập | 46, 47 | 41, 45, 49 | IMPROVE | 2 |
| 49 | Xem lại câu sai | [408:388](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-388) | [review_wrong_answers_screen.dart](../lib/screens/review_wrong_answers_screen.dart) | Luyện tập | 48 | 47, 45 hiện tại, 44 dự kiến để chọn cấu hình | IMPROVE | 2 |
| 51 | Danh sách đề thi thử | [422:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-2) | [mock_exam_list_screen.dart](../lib/screens/mock_exam_list_screen.dart) | Thi thử | 11, 41 | 52 | KEEP | 2 |
| 52 | Chi tiết đề thi | [422:41](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-41) | [exam_detail_screen.dart](../lib/screens/exam_detail_screen.dart) | Thi thử | 51, làm lại từ 56 hiện tại | 53 | KEEP | 2 |
| 53 | Hướng dẫn làm bài | [422:76](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-76) | [exam_instructions_screen.dart](../lib/screens/exam_instructions_screen.dart) | Thi thử | 52, 56 dự kiến khi làm lại | 54 | KEEP | 2 |
| 54 | Màn hình làm bài | [422:103](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-103) | [exam_room_screen.dart](../lib/screens/exam_room_screen.dart) | Thi thử | 53 | 55 hiện tại, 54A và 54B dự kiến | FIX | 2 |
| 55 | Xác nhận nộp bài | [422:132](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-132) | [submit_exam_screen.dart](../lib/screens/submit_exam_screen.dart) | Thi thử | 54, 54A dự kiến | 56, quay lại câu đang làm | IMPROVE | 2 |
| 56 | Kết quả bài thi | [422:156](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-156) | [exam_result_screen.dart](../lib/screens/exam_result_screen.dart) | Thi thử | 55 | 52 hiện tại, 53 và 57 dự kiến | FIX | 2 |
| 61 | Tiến độ tổng quan | [422:396](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-396) | [overall_progress_screen.dart](../lib/screens/overall_progress_screen.dart) | Tiến độ | 11, 17, 21 | 62, các tab chính | IMPROVE | 1/3 |
| 62 | Tiến độ theo môn | [422:437](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-437) | [subject_progress_screen.dart](../lib/screens/subject_progress_screen.dart) | Tiến độ | 61 | 16, các tab chính | IMPROVE | 1/3 |
| 65 | Mục tiêu học tập | [422:583](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-583) | [learning_goals_screen.dart](../lib/screens/learning_goals_screen.dart) | Mục tiêu | 17 | 66 | KEEP | 3 |
| 66 | Tạo mục tiêu | [422:618](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-618) | [create_goal_screen.dart](../lib/screens/create_goal_screen.dart) | Mục tiêu | 65 | 65 | IMPROVE | 3 |
| 71 | Lịch tháng | [436:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-2) | [monthly_schedule_screen.dart](../lib/screens/monthly_schedule_screen.dart) | Lịch học | 11, 17, 21, 81 | 73, 72 và 74 dự kiến, các tab chính | IMPROVE | 1/3 |
| 73 | Chi tiết lịch học | [436:204](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-204) | [schedule_detail_screen.dart](../lib/screens/schedule_detail_screen.dart) | Lịch học | 71, 21 | 33, 45, 74 hiện tại, 75 dự kiến khi sửa | FIX | 3 |
| 74 | Tạo kế hoạch học | [436:229](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-229) | [create_schedule_screen.dart](../lib/screens/create_schedule_screen.dart) | Lịch học | 73 hiện tại, 71 dự kiến khi tạo mới | Màn gọi, chế độ 75 dự kiến | IMPROVE | 3 |
| 77 | Danh sách thông báo | [436:316](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-316) | [notification_list_screen.dart](../lib/screens/notification_list_screen.dart) | Thông báo | 81 | 26, 31, 32, 45, 78 dự kiến, các tab chính | IMPROVE | 1/3 |
| 81 | Hồ sơ cá nhân | [436:438](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-438) | [student_profile_screen.dart](../lib/screens/student_profile_screen.dart) | Cá nhân | Tab Cá nhân | 17, 71, 77, 82, 84, 91 | FIX | 1/3 |
| 82 | Chỉnh sửa hồ sơ | [436:481](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-481) | [edit_profile_screen.dart](../lib/screens/edit_profile_screen.dart) | Cá nhân | 81 | 81, 83 dự kiến | IMPROVE | 3 |
| 84 | Cài đặt tài khoản | [436:524](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-524) | [account_settings_screen.dart](../lib/screens/account_settings_screen.dart) | Cài đặt | 81 | 85, 90, 76 và 87–89 dự kiến khi cần | KEEP | 3 |
| 85 | Đổi mật khẩu | [436:561](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-561) | [change_password_screen.dart](../lib/screens/change_password_screen.dart) | Cài đặt | 84 | 84 | KEEP | 3 |
| 90 | Xác nhận đăng xuất | [436:663](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-663) | [logout_confirmation_screen.dart](../lib/screens/logout_confirmation_screen.dart) | Tài khoản | 84 | 05 hoặc quay lại 84 | KEEP | 3 |
| 91 | Trung tâm trợ giúp | [436:676](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-676) | [help_center_screen.dart](../lib/screens/help_center_screen.dart) | Trợ giúp | 11, 81 | 93, 92 dự kiến, các tab chính | FIX | 1/3 |
| 93 | Liên hệ hỗ trợ | [436:734](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-734) | [contact_support_screen.dart](../lib/screens/contact_support_screen.dart) | Trợ giúp | 91 | Xác nhận, 91 | KEEP | 3 |

## Frame và trạng thái phụ thuộc

| Frame | Màn hình hoặc trạng thái | Node Figma | Điểm vào và cách triển khai | Trạng thái | Phase |
|---|---|---|---|---|---|
| 07 | Xác minh tài khoản | [334:3](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=334-3) | Rà lại cùng 06 và 10, chỉ đưa vào demo khi cần trạng thái xác minh. | ADD | 3 |
| 08 | Quên mật khẩu | [340:2](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=340-2) | Mở từ 05 với email mẫu, tiếp tục 09. | ADD | 3 |
| 09 | Đặt lại mật khẩu | [340:3](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=340-3) | Nhập và xác nhận mật khẩu, quay lại 05. | ADD | 3 |
| 10 | Thiết lập hồ sơ | [340:4](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=340-4) | Vào từ 06 hoặc 07, hoàn tất rồi vào 11. | ADD | 3 |
| 18 | Nội dung đề xuất | [355:340](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-340) | Cân nhắc dùng chung danh mục hoặc kết quả tìm kiếm cho “Xem tất cả”. | ADD | 2 |
| 20 | Lịch sử truy cập | [355:435](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=355-435) | Mở từ bộ tìm kiếm khi bổ sung dữ liệu lịch sử. | ADD | 2 |
| 24 | Lịch học cá nhân | [362:144](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=362-144) | Dùng chung dữ liệu và cấu trúc với 71. | MERGE | 3 |
| 25 | Tiến độ học tập | [362:202](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=362-202) | Cân nhắc hợp nhất với 61 khi chuẩn hóa dashboard. | MERGE | 3 |
| 28 | Ghi chú của tôi | [362:366](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=362-366) | Bổ sung từ Trung tâm học tập hoặc hồ sơ nếu cần luồng ghi chú. | ADD | 3 |
| 36 | Tài liệu môn học | [385:217](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=385-217) | Bản xem đề cương đang dùng giao diện 27. Kết nối tài liệu theo khóa học ở Phase 2. | ADD | 2 |
| 37 | Thảo luận | [385:278](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=385-278) | Trạng thái đích của tab trong 32 nếu triển khai thảo luận mẫu. | ADD | 2 |
| 42 | Chi tiết bài luyện tập | [408:51](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-51) | Dùng khi người dùng cần xem nội dung trước khi chọn cấu hình. | ADD | 2 |
| 43 | Chọn chủ đề luyện tập | [408:89](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=408-89) | Có thể tích hợp vào form 44. | MERGE | 2 |
| 54A | Câu hỏi tiếp theo | [975:6](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=975-6) | Trạng thái câu 13 của `exam_room_screen.dart`, nút Nộp bài mở 55. | ADD | 2 |
| 54B | Chọn câu hỏi | [978:6](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=978-6) | Lớp phủ trong `exam_room_screen.dart`, chọn câu rồi đóng lớp phủ. | ADD | 2 |
| 57 | Phân tích kết quả | [422:189](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-189) | Đích từ nút Phân tích chi tiết ở 56. | ADD | 2 |
| 58 | Xem lại bài làm | [422:231](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-231) | Dùng dữ liệu phiên thi đã nộp nếu mở từ 57. | ADD | 2 |
| 59 | Chi tiết câu sai | [422:330](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=422-330) | Dùng chung thành phần giải thích ở 47 khi hợp lý. | ADD | 2 |
| 72 | Lịch tuần | [436:118](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-118) | Dùng cùng model sự kiện với 71. | ADD | 3 |
| 75 | Chỉnh sửa kế hoạch | [436:259](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-259) | Chế độ sửa của form 74 với dữ liệu khởi tạo từ 73. | ADD | 3 |
| 76 | Cài đặt nhắc nhở | [436:290](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-290) | Đích từ lịch hoặc cài đặt tài khoản. | ADD | 3 |
| 78 | Chi tiết thông báo | [436:349](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-349) | Đích khi cần mở nội dung thông báo dài từ 77. | ADD | 3 |
| 83 | Đổi ảnh đại diện | [436:503](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-503) | Đích từ 82, dùng ảnh cục bộ. | ADD | 3 |
| 92 | Câu hỏi thường gặp | [436:705](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-705) | Có thể tái sử dụng accordion trong 91. | MERGE | 3 |
| 94 | Gửi phản hồi | [436:756](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-756) | Rà lại với thông báo đã gửi ở 93. | MERGE | 3 |
| 99 | Không có kết quả | [436:872](https://www.figma.com/design/IiFo3zHRaFZd3r9bM4Cjm4/UX-UI?node-id=436-872) | Chuẩn hóa trạng thái rỗng đang hiển thị trong 15. | IMPROVE | 2 |

## Luồng tổng thể

Mũi tên nét liền thể hiện đường đi đã có. Mũi tên nét đứt thể hiện phần tiếp tục ở Phase 2 hoặc Phase 3.

```mermaid
flowchart TD
    Welcome["01 Chào mừng"] --> Intro["02–04 Giới thiệu"]
    Welcome --> Login["05 Đăng nhập"]
    Intro --> Login
    Login --> Register["06 Đăng ký"]
    Login -.-> Reset["08 → 09 Quên và đặt lại mật khẩu"]
    Register -.-> Setup["10 Thiết lập hồ sơ"]
    Login --> Tabs["Thanh điều hướng chung"]
    Register --> Tabs
    Setup -.-> Tabs

    Tabs --> Home["11 Trang chủ"]
    Tabs --> Explore["12 Khám phá"]
    Tabs --> Study["21 Học tập"]
    Tabs --> Favorites["19 Yêu thích"]
    Tabs --> Profile["81 Cá nhân"]

    Home --> Search["13 Tìm kiếm"]
    Explore --> Search
    Search --> Results["15 Kết quả"]
    Search --> Filter["14 Bộ lọc"]
    Filter -.-> Results
    Results --> Course["16 Môn học"]
    Favorites --> Course
    Home --> Course
    Course --> Overview["31 Tổng quan khóa học"]
    Overview --> Content["32 Nội dung khóa học"]
    Study -.-> Content
    Home --> Content
    Content --> Video["33 Bài giảng"]
    Content --> Quiz["34 → 35 Quiz và kết quả"]

    Home --> Practice["41 → 44 Luyện tập và thiết lập"]
    Practice --> Answers["45–49 Câu hỏi, phản hồi, lời giải"]
    Home --> ExamList["51–53 Chọn đề và đọc hướng dẫn"]
    ExamList --> Exam["54 Phòng thi"]
    Exam -.-> Palette["54A / 54B Đổi và chọn câu"]
    Exam --> Submit["55 → 56 Nộp và xem kết quả"]

    Home --> Calendar["71 → 73 Lịch học"]
    Home --> Progress["61 → 62 Tiến độ"]
    Profile --> Calendar
    Profile --> MyCourses["17 Môn học của tôi"]
    MyCourses --> Goals["65 → 66 Mục tiêu"]
    Profile --> Account["82 / 84 / 85 / 90 Hồ sơ và tài khoản"]
    Profile --> Help["91 → 93 Trợ giúp"]
```

## Quyết định về cấu trúc

- **KEEP** bảng màu EduPath, kiểu chữ Inter, `AppCard`, `AppButton`, `AppChip`, `AppTextField` và `AppSlideRoute`. Tái sử dụng các màn đích hiện có khi nối Trang chủ.
- **MERGE / REMOVE** hợp nhất dữ liệu chương và catalog kết quả. Giữ `SearchResultScreen` và `CourseDetailScreen` làm điểm vào duy nhất cho 15–16. Hai bản `SearchResultsScreen` và `SubjectDetailScreen` chỉ tham chiếu lẫn nhau, đã loại bỏ sau khi xác minh nơi sử dụng.
- **FIX** màn 13, 15, 17 và các màn phụ có thanh dưới dùng chung thành phần điều hướng. Chọn tab từ màn phụ quay về shell đang tồn tại. Back trong màn chi tiết quay về màn gọi. Back ở tab cấp chính ngoài Trang chủ quay về Trang chủ.
- **REBUILD** màn 11 theo frame v3. Chương 3 Kinh tế vi mô mở nội dung theo ngữ cảnh từ màn 32. Flashcards mở thư viện 27, Cheat Sheet mở chế độ đề cương của 27 và Hỏi đáp mở trung tâm trợ giúp 91 theo đích trợ giúp trong prototype.
- **IMPROVE** Hồ sơ 81 nhận vai trò tab Cá nhân. Các lối vào Môn học của tôi, Lịch học, Thông báo, Cài đặt và Trợ giúp được đặt sau phần hồ sơ trong vùng cuộn. Đăng xuất mở từ Cài đặt tài khoản.
- **ADD** chưa tạo thêm màn độc lập ở Phase 1. Các chế độ hiển thị mới tái sử dụng màn 27 và 32. 08–10, 54A/54B và 75 có đích cụ thể cho phase tiếp theo.
