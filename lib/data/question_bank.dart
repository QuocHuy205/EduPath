import 'assessment.dart';

class QuestionBank {
  static const math = 'Toán cao cấp';
  static const computing = 'Tin học đại cương';
  static const philosophy = 'Triết học Mác - Lênin';
  static const law = 'Pháp luật đại cương';

  static const subjects = [math, computing, philosophy, law];
  static const computingTopics = [
    'Chương 1 – Tổng quan máy tính',
    'Chương 2 – Hệ điều hành',
    'Chương 3 – Mạng máy tính',
    'Chương 4 – Bảng tính',
    'Chương 5 – An toàn thông tin',
  ];

  static AssessmentSession exam(String subject, String title) {
    final questions = subject == computing
        ? [
            for (final topic in computingTopics)
              ...questionsFor(subject, topic: topic).take(10),
          ]
        : questionsFor(subject).take(50).toList();
    return AssessmentSession(
      kind: AssessmentKind.exam,
      title: title,
      subject: subject,
      questions: questions,
      timeLimit: Duration(minutes: questions.length >= 50 ? 60 : 20),
      showFeedback: false,
    );
  }

  static List<StudyQuestion> questionsFor(String subject, {String? topic}) {
    switch (subject) {
      case computing:
        if (topic == null) {
          return [
            ..._hardware,
            ..._operatingSystems,
            ..._networking,
            ..._spreadsheets,
            ..._informationSafety,
          ];
        }
        return switch (topic) {
          'Chương 2 – Hệ điều hành' => _operatingSystems,
          'Chương 3 – Mạng máy tính' => _networking,
          'Chương 4 – Bảng tính' => _spreadsheets,
          'Chương 5 – An toàn thông tin' => _informationSafety,
          _ => _hardware,
        };
      case philosophy:
        return _concepts('philosophy', philosophy, _philosophyFacts);
      case law:
        return _concepts('law', law, _lawFacts);
      case math:
        return _mathematics;
      case 'Tiếng Anh':
      case 'Tiếng Anh cơ bản':
        return _concepts('english', 'Ngữ pháp tiếng Anh', const [
          (
            'Which sentence is correct?',
            [
              'She studies English.',
              'She study English.',
              'She studying English.',
              'She are studying English.',
            ],
            'Ở thì hiện tại đơn, động từ với “she” thêm -s hoặc đổi -y thành -ies.',
          ),
          (
            'Complete the sentence. I go to class ___ Monday.',
            ['on', 'in', 'at', 'to'],
            'Dùng “on” với ngày trong tuần.',
          ),
          (
            'Choose the correct plural form of “child”.',
            ['children', 'childs', 'childes', 'childrens'],
            '“Children” là số nhiều bất quy tắc của “child”.',
          ),
          (
            'Which question asks for directions?',
            [
              'How do I get to the library?',
              'What time is it?',
              'How old are you?',
              'What is your major?',
            ],
            '“How do I get to…” hỏi đường đến một địa điểm.',
          ),
        ]);
      case 'Kinh tế vi mô':
        return _concepts('economics', 'Kinh tế vi mô', const [
          (
            'Chi phí cơ hội của một lựa chọn là gì?',
            [
              'Giá trị của phương án tốt nhất bị bỏ qua',
              'Tổng tiền đã chi trong quá khứ',
              'Mọi khoản thuế',
              'Chi phí cố định hàng tháng',
            ],
            'Chi phí cơ hội xét phương án tốt nhất phải từ bỏ.',
          ),
          (
            'Cầu và cung ở trạng thái cân bằng khi nào?',
            [
              'Lượng cung bằng lượng cầu',
              'Mọi hàng hóa miễn phí',
              'Số người mua bằng số người bán',
              'Giá luôn bằng 0',
            ],
            'Giá cân bằng làm lượng người mua muốn mua bằng lượng người bán muốn bán.',
          ),
          (
            'Trong ngắn hạn, tiền thuê mặt bằng thường là chi phí nào?',
            ['Chi phí cố định', 'Doanh thu', 'Lợi nhuận', 'Giá bán'],
            'Khoản tiền thuê theo hợp đồng thường không đổi khi sản lượng thay đổi trong ngắn hạn.',
          ),
          (
            'Nếu cung không đổi và cầu tăng, giá cân bằng thường thay đổi thế nào?',
            ['Tăng', 'Giảm', 'Luôn bằng 0', 'Không thể thay đổi'],
            'Với đường cung dốc lên và các yếu tố khác giữ nguyên, cầu tăng đẩy giá cân bằng lên.',
          ),
        ]);
      case 'Kỹ năng thuyết trình':
        return _concepts('presentation', subject, const [
          (
            'Bước đầu khi chuẩn bị bài thuyết trình là gì?',
            [
              'Xác định mục tiêu và người nghe',
              'Chọn hiệu ứng trước',
              'Thêm mọi số liệu vào một slide',
              'Tập đọc thật nhanh',
            ],
            'Mục tiêu và người nghe định hướng nội dung và cách trình bày.',
          ),
          (
            'Cách trình bày nào giúp người nghe theo dõi số liệu?',
            [
              'Biểu đồ có nhãn và đơn vị rõ',
              'Bảng nhỏ với chữ khó đọc',
              'Một ảnh trang trí',
              'Đọc nhanh các hàng số liệu',
            ],
            'Nhãn và đơn vị giúp người nghe hiểu số liệu đang đo điều gì.',
          ),
          (
            'Nếu chưa biết câu trả lời, nên làm gì?',
            [
              'Ghi nhận câu hỏi và kiểm tra lại',
              'Đoán một đáp án',
              'Đổi chủ đề ngay',
              'Bỏ qua người hỏi',
            ],
            'Nêu rõ điều cần xác minh giúp duy trì độ tin cậy.',
          ),
        ]);
      default:
        return _concepts('study', subject, const [
          (
            'Thao tác nào giúp tự kiểm tra kiến thức sau bài học?',
            [
              'Tóm tắt bài bằng lời của mình và giải một ví dụ',
              'Chỉ nhìn tên bài',
              'Đếm số trang',
              'Bỏ qua phần chưa hiểu',
            ],
            'Tự giải thích và áp dụng kiến thức giúp phát hiện những phần cần ôn thêm.',
          ),
        ]);
    }
  }

  static final _mathematics = [
    for (var difficulty = 1; difficulty <= 3; difficulty++)
      for (var step = 1; step <= 30; step++) _mathQuestion(difficulty, step),
  ];

  static final _networking = [
    for (var difficulty = 1; difficulty <= 3; difficulty++)
      for (var step = 1; step <= 30; step++)
        _numberQuestion(
          'network-$difficulty-$step',
          'Mạng máy tính',
          difficulty,
          'Đường truyền gửi $difficulty megabit mỗi giây. Trong $step giây, nó truyền được bao nhiêu megabit nếu giữ nguyên tốc độ?',
          difficulty * step,
          'Lượng dữ liệu bằng tốc độ truyền nhân thời gian.',
          step,
        ),
  ];

  static final _spreadsheets = [
    for (var difficulty = 1; difficulty <= 3; difficulty++)
      for (var step = 1; step <= 30; step++)
        _numberQuestion(
          'spreadsheet-$difficulty-$step',
          'Bảng tính',
          difficulty,
          'Các ô A$step đến A${step + difficulty + 1} đều chứa giá trị $step. Công thức SUM cộng được bao nhiêu?',
          step * (difficulty + 2),
          'Vùng liên tục tính cả hai ô ở hai đầu. Nhân giá trị mỗi ô với số ô trong vùng.',
          step,
        ),
  ];

  static final _informationSafety = [
    ..._concepts('safety', 'An toàn thông tin', const [
      (
        'Bạn nên làm gì khi nhận được email yêu cầu cung cấp mật khẩu?',
        [
          'Kiểm tra người gửi và báo qua kênh chính thức',
          'Trả lời kèm mật khẩu',
          'Gửi tiếp cho cả lớp',
          'Tắt xác thực hai lớp',
        ],
        'Không chia sẻ thông tin đăng nhập. Liên hệ đơn vị phụ trách qua kênh đã biết.',
      ),
      (
        'Lựa chọn nào giúp giảm mất dữ liệu khi thiết bị hỏng?',
        [
          'Giữ bản sao lưu có thể khôi phục',
          'Đổi màu thư mục',
          'Dùng một bản duy nhất',
          'Tắt cập nhật',
        ],
        'Bản sao độc lập cho phép khôi phục khi bản chính gặp lỗi.',
      ),
    ]),
    for (var difficulty = 1; difficulty <= 3; difficulty++)
      for (var step = 1; step <= 30; step++)
        _numberQuestion(
          'backup-$difficulty-$step',
          'Sao lưu dữ liệu',
          difficulty,
          'Mỗi bản sao lưu cần ${step + 1} GiB. Chuẩn bị ${difficulty + 1} bản trên các thiết bị riêng. Tổng dung lượng cần bao nhiêu GiB?',
          (step + 1) * (difficulty + 1),
          'Nhân dung lượng một bản với số bản sao.',
          step,
        ),
  ];

  static StudyQuestion _mathQuestion(int difficulty, int step) {
    final a = step + difficulty;
    final b = difficulty + step % 5;
    final id = 'math-$difficulty-$step';
    switch (step % 3) {
      case 0:
        return _numberQuestion(
          id,
          'Đạo hàm',
          difficulty,
          'Cho f(x) = ${a}x² + ${b}x. Tính f′($difficulty).',
          2 * a * difficulty + b,
          'f′(x) = ${2 * a}x + $b. Thay x = $difficulty để tìm giá trị.',
          step,
        );
      case 1:
        return _numberQuestion(
          id,
          'Giới hạn',
          difficulty,
          'Tính giới hạn của ${a}x + $b khi x tiến đến $difficulty.',
          a * difficulty + b,
          'Hàm bậc nhất liên tục nên có thể thay x = $difficulty trực tiếp.',
          step,
        );
      default:
        return _numberQuestion(
          id,
          'Tích phân',
          difficulty,
          'Tính tích phân của ${2 * a}x trên đoạn [0, $difficulty].',
          a * difficulty * difficulty,
          'Nguyên hàm là ${a}x² + C. Lấy hiệu giá trị tại $difficulty và 0.',
          step,
        );
    }
  }

  static final _hardware = [
    ..._concepts('hardware', 'Kiến thức máy tính', [
      (
        'Thành phần nào xử lý lệnh và điều khiển hoạt động của máy tính?',
        ['CPU', 'RAM', 'Ổ cứng', 'Bộ nguồn'],
        'CPU thực hiện các lệnh của chương trình và điều phối xử lý.',
      ),
      (
        'Dữ liệu đang dùng thường nằm ở bộ nhớ nào để CPU truy cập nhanh?',
        ['RAM', 'Ổ đĩa quang', 'USB', 'ROM'],
        'RAM lưu dữ liệu tạm thời cho các chương trình đang chạy.',
      ),
      (
        'Thiết bị nào phù hợp để lưu tệp khi đã tắt máy?',
        ['SSD', 'Thanh ghi', 'RAM', 'Bộ nhớ đệm CPU'],
        'SSD là bộ nhớ lưu trữ không mất dữ liệu khi tắt điện.',
      ),
      (
        'Thiết bị nào là thiết bị nhập?',
        ['Bàn phím', 'Màn hình', 'Loa', 'Máy chiếu'],
        'Bàn phím chuyển thao tác của người dùng vào máy tính.',
      ),
    ]),
    for (var difficulty = 1; difficulty <= 3; difficulty++)
      for (var step = 1; step <= 30; step++)
        _hardwareQuestion(difficulty, step),
  ];

  static StudyQuestion _hardwareQuestion(int difficulty, int step) {
    final id = 'hardware-$difficulty-$step';
    final size = step + difficulty * 2;
    if (step.isEven) {
      return _numberQuestion(
        id,
        'Kiến thức máy tính',
        difficulty,
        'Có $size khối dữ liệu, mỗi khối $difficulty KiB. Tổng cộng bao nhiêu byte?',
        size * difficulty * 1024,
        'Mỗi KiB có 1024 byte. Nhân số khối với kích thước mỗi khối và 1024.',
        step,
      );
    }
    final number = size * (difficulty + 1);
    return _numberQuestion(
      id,
      'Kiến thức máy tính',
      difficulty,
      'Số nhị phân ${number.toRadixString(2)} biểu diễn số thập phân nào?',
      number,
      'Cộng các lũy thừa của 2 ở những vị trí có bit bằng 1.',
      step,
    );
  }

  static final _operatingSystems = [
    ..._concepts('os', 'Hệ điều hành', [
      (
        'Vai trò chính của hệ điều hành là gì?',
        [
          'Quản lý tài nguyên và cung cấp dịch vụ cho ứng dụng',
          'Soạn mọi văn bản',
          'Chỉ vẽ giao diện',
          'Thay thế CPU',
        ],
        'Hệ điều hành điều phối tiến trình, bộ nhớ, tệp và thiết bị.',
      ),
      (
        'Tiến trình khác chương trình ở điểm nào?',
        [
          'Tiến trình là một thể hiện của chương trình khi thực thi',
          'Tiến trình luôn là một tệp',
          'Tiến trình không dùng bộ nhớ',
          'Một chương trình chỉ có một tiến trình',
        ],
        'Tiến trình có trạng thái thực thi và tài nguyên được cấp.',
      ),
      (
        'Phân quyền tệp chủ yếu kiểm soát điều gì?',
        [
          'Ai được đọc, sửa hoặc thực thi tệp',
          'Kích thước của CPU',
          'Tốc độ Internet',
          'Màu biểu tượng',
        ],
        'Quyền truy cập quyết định thao tác người dùng được phép thực hiện trên tệp.',
      ),
      (
        'Bộ lập lịch CPU quyết định điều gì?',
        [
          'Tiến trình nào nhận CPU tiếp theo',
          'Mật khẩu của người dùng',
          'Vị trí đặt màn hình',
          'Độ sáng màn hình',
        ],
        'Bộ lập lịch chọn tiến trình sẵn sàng để cấp thời gian CPU.',
      ),
    ]),
    for (var difficulty = 1; difficulty <= 3; difficulty++)
      for (var step = 1; step <= 30; step++) _osQuestion(difficulty, step),
  ];

  static StudyQuestion _osQuestion(int difficulty, int step) {
    final id = 'os-$difficulty-$step';
    final count = step + 2;
    final unit = difficulty * 2;
    if (step.isEven) {
      return _numberQuestion(
        id,
        'Hệ điều hành',
        difficulty,
        'Một tiến trình dùng $count trang bộ nhớ, mỗi trang $unit KiB. Tổng dung lượng là bao nhiêu KiB?',
        count * unit,
        'Số trang nhân với kích thước trang cho biết tổng dung lượng.',
        step,
      );
    }
    final remainder = difficulty - 1;
    return _numberQuestion(
      id,
      'Hệ điều hành',
      difficulty,
      'Hệ thống cấp bộ nhớ theo trang $unit KiB. Một tiến trình cần ${count * unit - remainder} KiB. Cần bao nhiêu trang?',
      count,
      'Chia dung lượng yêu cầu cho kích thước trang rồi làm tròn lên.',
      step,
    );
  }

  static StudyQuestion _numberQuestion(
    String id,
    String topic,
    int difficulty,
    String prompt,
    int answer,
    String explanation,
    int position,
  ) {
    final correctIndex = position % 4;
    final options = ['${answer + 1}', '${answer + 2}', '${answer - 1}']
      ..insert(correctIndex, '$answer');
    return StudyQuestion(
      id: id,
      prompt: prompt,
      topic: topic,
      difficulty: difficulty,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
    );
  }

  static List<StudyQuestion> _concepts(
    String id,
    String topic,
    List<(String, List<String>, String)> facts,
  ) => [
    for (final (index, fact) in facts.indexed)
      StudyQuestion(
        id: '$id-concept-$index',
        prompt: fact.$1,
        explanation: fact.$3,
        topic: topic,
        difficulty: index % 3 + 1,
        correctIndex: index % 4,
        options: [...fact.$2.skip(1)]..insert(index % 4, fact.$2.first),
      ),
  ];

  static const _philosophyFacts = [
    (
      'Cặp phạm trù nào đề cập đến quan hệ giữa yếu tố ổn định và các biểu hiện đa dạng?',
      [
        'Bản chất và hiện tượng',
        'Số lượng và thứ tự',
        'Tốc độ và gia tốc',
        'Không gian và diện tích',
      ],
      'Hiện tượng là biểu hiện ra bên ngoài của bản chất trong những điều kiện cụ thể.',
    ),
    (
      'Khái niệm nào diễn tả hoạt động vật chất có mục đích mang tính lịch sử – xã hội?',
      ['Thực tiễn', 'Cảm giác', 'Dự đoán', 'Tưởng tượng'],
      'Thực tiễn là hoạt động vật chất có mục đích của con người trong xã hội.',
    ),
    (
      'Khi phân tích một sự vật trong những liên hệ và điều kiện của nó, ta áp dụng quan điểm nào?',
      [
        'Quan điểm toàn diện',
        'Chỉ đếm số yếu tố',
        'Tách rời bối cảnh',
        'Bỏ qua sự biến đổi',
      ],
      'Quan điểm toàn diện xem xét nhiều mối liên hệ và vai trò của chúng.',
    ),
    (
      'Theo phép biện chứng duy vật, khái niệm nào chỉ tính quy định vốn có giúp phân biệt sự vật này với sự vật khác?',
      ['Chất', 'Đơn vị đo', 'Tên gọi', 'Số thứ tự'],
      'Chất chỉ tính quy định khách quan, tương đối ổn định của sự vật.',
    ),
    (
      'Một giả thuyết được đối chiếu với hoạt động thực tiễn nhằm mục đích gì?',
      [
        'Kiểm nghiệm nhận thức',
        'Tăng kích thước của sự vật',
        'Đổi đơn vị đo',
        'Loại bỏ mọi quan sát',
      ],
      'Thực tiễn cung cấp căn cứ để kiểm nghiệm nhận thức trong điều kiện cụ thể.',
    ),
    (
      'Trong ví dụ nhiệt độ thay đổi đến ngưỡng làm nước chuyển pha, ngưỡng được gọi là gì trong phép biện chứng?',
      [
        'Điểm nút',
        'Hiện tượng ngẫu nhiên',
        'Phương thức sản xuất',
        'Hình thái ý thức',
      ],
      'Điểm nút là giới hạn mà biến đổi về lượng dẫn đến biến đổi về chất.',
    ),
  ];

  static const _lawFacts = [
    (
      'Trong một quy phạm, phần chỉ ra chủ thể phải, được hoặc không được làm gì gọi là gì?',
      ['Quy định', 'Chế tài', 'Dấu câu', 'Phụ lục'],
      'Phần quy định nêu cách xử sự được yêu cầu, cho phép hoặc ngăn cấm.',
    ),
    (
      'Biện pháp có thể áp dụng khi vi phạm quy phạm thường liên quan đến bộ phận nào?',
      ['Chế tài', 'Giả định', 'Tên cơ quan', 'Số hiệu'],
      'Chế tài quy định hậu quả hoặc biện pháp xử lý gắn với hành vi vi phạm.',
    ),
    (
      'Bộ phận nào nêu điều kiện, hoàn cảnh hoặc chủ thể mà quy phạm hướng đến?',
      ['Giả định', 'Chế tài', 'Lời nói đầu', 'Chữ ký'],
      'Giả định mô tả hoàn cảnh hoặc chủ thể mà quy phạm áp dụng.',
    ),
    (
      'Khi phân tích quan hệ pháp luật, bên tham gia vào quan hệ được gọi là gì?',
      ['Chủ thể', 'Bản sao', 'Phụ lục', 'Thời hạn'],
      'Chủ thể là các bên tham gia và có quyền hoặc nghĩa vụ trong quan hệ.',
    ),
    (
      'Quyền và nghĩa vụ của các bên là phần nào của quan hệ pháp luật?',
      ['Nội dung', 'Tên văn bản', 'Thời điểm ký', 'Số hiệu'],
      'Nội dung quan hệ pháp luật bao gồm quyền và nghĩa vụ của các chủ thể.',
    ),
    (
      'Sự kiện làm phát sinh, thay đổi hoặc chấm dứt một quan hệ pháp luật thường gọi là gì?',
      ['Sự kiện pháp lý', 'Tựa đề', 'Lời dẫn', 'Đơn vị hành chính'],
      'Sự kiện pháp lý là sự kiện mà pháp luật gắn với hậu quả pháp lý nhất định.',
    ),
  ];
}
