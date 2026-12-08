import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/course_catalog.dart';
import '../data/mock_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'course_materials_screen.dart';

class CourseDiscussionScreen extends StatefulWidget {
  const CourseDiscussionScreen({super.key, required this.course});

  final CourseModel course;

  @override
  State<CourseDiscussionScreen> createState() => _CourseDiscussionScreenState();
}

class _CourseDiscussionScreenState extends State<CourseDiscussionScreen> {
  static const _categories = ['Tất cả', 'Giải đáp', 'Chia sẻ', 'Thông báo'];
  int _category = 0;
  String _query = '';

  Future<void> _save(Future<void> operation) async {
    try {
      await operation;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chưa thể lưu thảo luận. Hãy thử lại.')),
        );
      }
    }
  }

  Future<void> _compose({String? postId}) async {
    final store = AppStore.read(context);
    var category = _category == 0 ? 1 : _category;
    var message = '';
    final form = GlobalKey<FormState>();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(postId == null ? 'Tạo bài thảo luận' : 'Trả lời'),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (postId == null)
                  DropdownButtonFormField<int>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Chủ đề'),
                    items: [
                      for (final (index, title) in _categories.indexed.skip(1))
                        DropdownMenuItem(value: index, child: Text(title)),
                    ],
                    onChanged: (value) => category = value ?? category,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  autofocus: true,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 1000,
                  decoration: const InputDecoration(labelText: 'Nội dung'),
                  onChanged: (value) => message = value,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Hãy nhập nội dung.'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(context, true);
            },
            child: Text(postId == null ? 'Đăng bài' : 'Gửi trả lời'),
          ),
        ],
      ),
    );
    if (submitted != true || !mounted) return;
    await _save(
      postId == null
          ? store.addDiscussionPost(
              courseId: widget.course.id,
              category: category,
              message: message,
            )
          : store.updateDiscussion(postId, reply: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final query = normalizeSearch(_query);
    final posts = store
        .courseDiscussion(widget.course.id)
        .where(
          (post) =>
              (_category == 0 || post['category'] == _category) &&
              normalizeSearch(
                '${post['author']} ${post['message']}',
              ).contains(query),
        )
        .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CourseSectionHeader(title: 'Thảo luận'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: CourseSectionSearch(
                      hint: 'Tìm kiếm bài thảo luận...',
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _compose,
                    child: const Text('+ Tạo bài'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CourseSectionFilters(
                labels: _categories,
                selected: _category,
                onSelect: (index) => setState(() => _category = index),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: posts.isEmpty
                  ? Center(
                      child: Text(
                        _query.trim().isEmpty && _category == 0
                            ? 'Chưa có bài thảo luận trên thiết bị này.'
                            : 'Không tìm thấy bài thảo luận.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        final id = post['id'] as String;
                        final author = post['author'] as String;
                        final liked = post['liked'] == true;
                        final replies = (post['replies'] as List? ?? [])
                            .whereType<String>();
                        return Card(
                          color: Colors.white,
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 17,
                                      backgroundColor: AppColors.primaryLight,
                                      foregroundColor: AppColors.primary,
                                      child: Text(
                                        author.trim().isEmpty
                                            ? 'E'
                                            : author.characters.first
                                                  .toUpperCase(),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            author,
                                            style: AppTheme.h3.copyWith(
                                              fontSize: 13,
                                            ),
                                          ),
                                          Text(
                                            _categories[post['category']
                                                as int],
                                            style: AppTheme.caption,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  post['message'] as String,
                                  style: AppTheme.body,
                                ),
                                const Divider(),
                                for (final reply in replies)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      reply,
                                      style: AppTheme.bodySmall,
                                    ),
                                  ),
                                Wrap(
                                  children: [
                                    TextButton.icon(
                                      onPressed: () =>
                                          _save(store.updateDiscussion(id)),
                                      icon: Icon(
                                        liked
                                            ? Icons.thumb_up
                                            : Icons.thumb_up_outlined,
                                        size: 17,
                                      ),
                                      label: Text(liked ? '1' : '0'),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => _compose(postId: id),
                                      icon: const Icon(
                                        Icons.reply_outlined,
                                        size: 17,
                                      ),
                                      label: Text(
                                        replies.isEmpty
                                            ? 'Trả lời'
                                            : 'Trả lời (${replies.length})',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemCount: posts.length,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
