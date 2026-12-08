import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_route.dart';
import '../data/mock_data.dart';
import '../data/app_store.dart';
import '../data/course_catalog.dart';
import 'course_detail_screen.dart';
import 'search_filter_screen.dart';
import 'main_navigation_screen.dart';
import 'search_result_screen.dart';

class SearchScreen extends StatefulWidget {
  final bool showBackButton;
  final ValueChanged<int>? onSelectTab;

  const SearchScreen({super.key, this.showBackButton = true, this.onSelectTab});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  SearchFilters _filters = const SearchFilters();

  Future<void> _search(String query) async {
    final value = query.trim();
    if (value.isNotEmpty) {
      try {
        await AppStore.read(context).rememberSearch(value);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chưa lưu được lịch sử tìm kiếm.')),
        );
      }
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      AppSlideRoute(
        page: SearchResultScreen(initialQuery: value, filters: _filters),
      ),
    );
  }

  Future<void> _openFilter() async {
    final picked = await Navigator.of(context).push(
      AppSlideRoute<SearchFilters>(page: SearchFilterScreen(initial: _filters)),
    );
    if (!mounted || picked == null) return;
    setState(() => _filters = picked);
    await _search(_searchController.text);
  }

  void _openTab(int index) {
    final callback = widget.onSelectTab;
    if (callback != null) {
      callback(index);
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        AppSlideRoute(page: MainNavigationScreen(initialIndex: index)),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.space16,
            vertical: AppTheme.space12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Thanh tiêu đề trên cùng
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (widget.showBackButton) ...[
                        IconButton(
                          onPressed: () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                          },
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: AppColors.textPrimary,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: AppTheme.space12),
                      ],
                      Text(
                        'Tìm kiếm',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Image.asset(
                    'assets/images/logo.png',
                    height: 36,
                    fit: BoxFit.contain,
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.space16),

              // Ô nhập tìm kiếm với nút bộ lọc
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.space16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  border: Border.all(color: AppColors.inputBorder, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: AppTheme.space12),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _search,
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm môn học, bài giảng...',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.inputBorder,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _openFilter,
                      icon: const Icon(
                        Icons.filter_alt_rounded,
                        color: AppColors.textPrimary,
                        size: 22,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.space24),

              // Phần "Tìm kiếm gần đây"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tìm kiếm gần đây',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: store.clearSearchHistory,
                    child: Text(
                      'Xem tất cả ›',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.space12),

              // Danh sách thẻ tìm kiếm gần đây dạng lưới 2 cột
              Wrap(
                spacing: AppTheme.space8,
                runSpacing: AppTheme.space8,
                children: store.recentSearches.map((tag) {
                  return InkWell(
                    onTap: () => _search(tag),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.space16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Text(
                        tag,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppTheme.space24),

              // Phần "Đề xuất cho bạn"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Đề xuất cho bạn',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _search(''),
                    child: Text(
                      'Xem tất cả ›',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.space12),

              // Danh sách thẻ đề xuất
              ...MockData.searchRecommendations.map((item) {
                return InkWell(
                  onTap: () => Navigator.of(context).push(
                    AppSlideRoute(
                      page: CourseDetailScreen(
                        course: CourseCatalog.canonical(item),
                      ),
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: AppTheme.space12),
                    padding: const EdgeInsets.all(AppTheme.space12),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            item.iconImage!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: AppTheme.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppTheme.space4),
                              Text(
                                '${item.category} • ${item.credits}',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.primary,
                          size: 14,
                        ),
                        const SizedBox(width: AppTheme.space4),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: AppTheme.space24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSearchNavItem(
                  context,
                  label: 'Trang chủ',
                  icon: Icons.home_outlined,
                  onTap: () => _openTab(0),
                ),
                _buildSearchNavItem(
                  context,
                  label: 'Khám phá',
                  icon: Icons.search_rounded,
                  onTap: () => _openTab(1),
                ),
                _buildSearchNavItem(
                  context,
                  label: 'Học tập',
                  icon: Icons.article_outlined,
                  onTap: () => _openTab(2),
                ),
                _buildSearchNavItem(
                  context,
                  label: 'Yêu thích',
                  icon: Icons.favorite_outline_rounded,
                  onTap: () => _openTab(3),
                ),
                _buildSearchNavItem(
                  context,
                  label: 'Cá nhân',
                  icon: Icons.person_outline_rounded,
                  onTap: () => _openTab(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchNavItem(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
