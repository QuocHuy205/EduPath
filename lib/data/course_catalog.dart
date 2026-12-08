import 'mock_data.dart';

String normalizeSearch(String input) {
  const vowels = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };
  var result = input.toLowerCase();
  for (final MapEntry(:key, :value) in vowels.entries) {
    result = result.replaceAll(RegExp('[$value]'), key);
  }
  return result
      .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
}

enum StudyContent { course, lesson, document }

class CourseLesson {
  const CourseLesson(this.id, this.title, this.chapter, {this.quiz = false});

  final String id;
  final String title;
  final int chapter;
  final bool quiz;
}

class CourseCatalog {
  static final courses = <CourseModel>[
    ...{
      for (final course in [
        ...MockData.favoriteCourses,
        ...MockData.searchResults,
        ...MockData.searchRecommendations,
        ...MockData.myCoursesInProgress,
        const CourseModel(
          id: 'informatics',
          title: 'Tin học đại cương',
          category: 'Công nghệ',
          iconImage: 'assets/images/cat_tech.png',
        ),
        ...MockData.suggestedCourses,
      ])
        normalizeSearch(course.title): course,
    }.values,
  ];

  static CourseModel canonical(CourseModel course) =>
      byTitle(course.title) ?? course;

  static CourseModel? byTitle(String title) {
    final key = normalizeSearch(title);
    return courses
        .where((course) => normalizeSearch(course.title) == key)
        .firstOrNull;
  }

  static List<CourseLesson> lessons(CourseModel course) {
    final title = normalizeSearch(course.title);
    final topics = switch (title) {
      'toan cao cap' => [
        'Khái niệm hàm số',
        'Giới hạn của hàm số',
        'Đạo hàm và ứng dụng',
        'Tích phân',
      ],
      'tieng anh co ban' => [
        'Chào hỏi và giới thiệu',
        'Thì hiện tại đơn',
        'Hỏi và chỉ đường',
        'Nghe hiểu hội thoại',
      ],
      'tin hoc dai cuong' => [
        'Cấu trúc máy tính',
        'Hệ điều hành',
        'Văn bản',
        'Bảng tính',
      ],
      'kinh te vi mo' => [
        'Khan hiếm và lựa chọn',
        'Cung và cầu',
        'Độ co giãn',
        'Chi phí sản xuất',
      ],
      'phap luat dai cuong' => [
        'Quy phạm pháp luật',
        'Quan hệ pháp luật',
        'Sự kiện pháp lý',
        'Trách nhiệm pháp lý',
      ],
      'ky nang thuyet trinh' => [
        'Xác định mục tiêu',
        'Xây dựng dàn ý',
        'Trình bày trước nhóm',
        'Trả lời câu hỏi',
      ],
      'lich su viet nam' => [
        'Đọc tài liệu lịch sử',
        'Lập dòng thời gian',
        'Phân tích bối cảnh',
        'Đối chiếu nguồn',
      ],
      'marketing can ban' => [
        'Nghiên cứu khách hàng',
        'Phân khúc thị trường',
        'Định vị',
        'Các kênh tiếp cận',
      ],
      'toan roi rac' => ['Mệnh đề', 'Tập hợp', 'Quan hệ', 'Đồ thị'],
      'giai tich' => ['Dãy số', 'Giới hạn', 'Đạo hàm', 'Tích phân'],
      'xac suat thong ke' => [
        'Biến cố',
        'Xác suất có điều kiện',
        'Biến ngẫu nhiên',
        'Thống kê mô tả',
      ],
      _ => [course.title],
    };
    return [
      for (final (index, topic) in topics.indexed)
        CourseLesson('lesson-${index + 1}', topic, index + 1),
      if (title == 'toan cao cap' ||
          title == 'tin hoc dai cuong' ||
          title == 'phap luat dai cuong')
        const CourseLesson('quiz-1', 'Bài tập chương 1', 1, quiz: true),
    ];
  }

  static double progress(CourseModel course, List<String> completed) {
    final available = lessons(course);
    return available.where((lesson) => completed.contains(lesson.id)).length /
        available.length;
  }

  static String notes(CourseModel course, CourseLesson lesson) {
    return switch (lesson.title) {
      'Khái niệm hàm số' =>
        'Hàm số gán cho mỗi giá trị x thuộc tập xác định đúng một giá trị f(x). Hãy lập bảng giá trị và vẽ đồ thị của f(x) = 2x + 1.',
      'Giới hạn của hàm số' =>
        'Giới hạn mô tả giá trị mà f(x) tiến gần khi x tiến đến một điểm. Với hàm liên tục tại điểm đó, thay trực tiếp x vào biểu thức. Ví dụ khi x tiến đến 2, 3x + 1 tiến đến 7.',
      'Đạo hàm và ứng dụng' =>
        'Đạo hàm đo tốc độ biến thiên tức thời. Với f(x) = x², ta có f′(x) = 2x. Tại x = 3, tiếp tuyến có hệ số góc 6.',
      'Tích phân' =>
        'Tích phân xác định được tính bằng hiệu hai giá trị của một nguyên hàm. Với hàm 2x trên [0, 3], kết quả là 9.',
      'Cấu trúc máy tính' =>
        'CPU thực thi lệnh. RAM giữ dữ liệu tạm thời và SSD lưu dữ liệu lâu dài. Hãy giải thích dữ liệu nào mất khi tắt nguồn.',
      'Hệ điều hành' =>
        'Hệ điều hành phân phối thời gian CPU, quản lý bộ nhớ, tiến trình, tệp và thiết bị. So sánh một chương trình lưu trên đĩa với tiến trình đang chạy.',
      'Văn bản' =>
        'Sử dụng kiểu tiêu đề để tạo cấu trúc tài liệu. Với văn bản có nhiều mục, xây dựng mục lục từ các tiêu đề thay vì nhập thủ công.',
      'Bảng tính' =>
        'Công thức bắt đầu bằng dấu bằng. Dùng SUM(A1:A5) để cộng năm ô và dùng địa chỉ tuyệt đối như \$A\$1 khi cần cố định ô tham chiếu.',
      'Chào hỏi và giới thiệu' =>
        'Thực hành một đoạn hội thoại bắt đầu bằng “Hello, my name is…”. Hỏi tên, ngành học và sở thích của người đối thoại.',
      'Thì hiện tại đơn' =>
        'Dùng hiện tại đơn cho thói quen và sự thật. Với he, she, it, động từ thường thêm -s hoặc -es. Đổi “She studies English” sang câu phủ định để luyện tập.',
      'Hỏi và chỉ đường' =>
        'Dùng “How do I get to…?” để hỏi đường. Tập sử dụng go straight, turn left, turn right và next to khi chỉ dẫn.',
      'Nghe hiểu hội thoại' =>
        'Nghe lần đầu để xác định ngữ cảnh, rồi nghe lại để ghi từ khóa. Tóm tắt ai đang nói, họ ở đâu và họ cần gì.',
      'Khan hiếm và lựa chọn' =>
        'Khi nguồn lực có hạn, mỗi lựa chọn đi kèm chi phí cơ hội. Xác định phương án tốt nhất bị bỏ qua khi bạn dành một giờ để học.',
      'Cung và cầu' =>
        'Điểm cân bằng là giao điểm đường cung và đường cầu. Hãy dự đoán giá cân bằng thay đổi thế nào khi cầu tăng và cung giữ nguyên.',
      'Độ co giãn' =>
        'Độ co giãn của cầu theo giá đo phần trăm thay đổi lượng cầu so với phần trăm thay đổi giá. Phân biệt độ co giãn lớn hơn và nhỏ hơn 1 theo trị tuyệt đối.',
      'Chi phí sản xuất' =>
        'Phân biệt chi phí cố định và chi phí biến đổi. Chi phí biên cho biết tổng chi phí tăng thêm khi sản xuất thêm một đơn vị.',
      _ =>
        'Ôn các khái niệm của chủ đề ${lesson.title} trong môn ${course.title}. Chuẩn bị một ví dụ, giải thích các bước và ghi lại câu hỏi cần trao đổi.',
    };
  }
}

class SearchFilters {
  const SearchFilters({
    this.type,
    this.categories = const {},
    this.sort = 0,
    this.level = 0,
  });

  final StudyContent? type;
  final Set<String> categories;
  final int sort;
  final int level;
}

class SearchEntry {
  const SearchEntry({
    required this.course,
    required this.type,
    required this.title,
    this.lesson,
    this.level = 1,
  });

  final CourseModel course;
  final StudyContent type;
  final String title;
  final CourseLesson? lesson;
  final int level;
}

class StudySearch {
  static final entries = [
    for (final course in CourseCatalog.courses) ...[
      SearchEntry(
        course: course,
        type: StudyContent.course,
        title: course.title,
        level: course.category == 'Chuyên ngành' ? 2 : 1,
      ),
      for (final lesson in CourseCatalog.lessons(course))
        SearchEntry(
          course: course,
          type: StudyContent.lesson,
          title: lesson.title,
          lesson: lesson,
          level: lesson.chapter >= 3 ? 2 : 1,
        ),
      SearchEntry(
        course: course,
        type: StudyContent.document,
        title: 'Đề cương ${course.title}',
      ),
    ],
  ];

  static List<SearchEntry> find(
    String query,
    SearchFilters filters, {
    StudyContent? tab,
    String? category,
  }) {
    final words = normalizeSearch(
      query,
    ).split(' ').where((word) => word.isNotEmpty);
    final wanted = filters.categories.map(normalizeSearch).toSet();
    final categoryWords = category == null ? '' : normalizeSearch(category);
    final found = entries.where((entry) {
      final courseCategory = normalizeSearch(entry.course.category);
      final haystack = normalizeSearch(
        '${entry.title} ${entry.course.title} ${entry.course.category}',
      );
      final bucket = courseCategory == 'dai cuong'
          ? 'mon dai cuong'
          : courseCategory;
      final belongs = switch (categoryWords) {
        '' => true,
        'toan hoc' => const [
          'toan cao cap',
          'toan roi rac',
          'giai tich',
          'xac suat thong ke',
        ].contains(normalizeSearch(entry.course.title)),
        'tieng anh' => courseCategory == 'ngoai ngu',
        _ => haystack.contains(categoryWords),
      };
      return belongs &&
          words.every(haystack.contains) &&
          (tab == null || entry.type == tab) &&
          (filters.type == null || entry.type == filters.type) &&
          (filters.level == 0 || entry.level == filters.level) &&
          (wanted.isEmpty ||
              wanted.contains(bucket) ||
              (wanted.contains('tai lieu') &&
                  entry.type == StudyContent.document));
    }).toList();
    if (filters.sort == 1) {
      return found.reversed.toList();
    }
    if (filters.sort == 2) {
      found.sort(
        (left, right) => right.course.progress.compareTo(left.course.progress),
      );
    }
    return found;
  }
}
