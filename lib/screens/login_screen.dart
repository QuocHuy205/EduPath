import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_route.dart';
import '../widgets/widgets.dart';
import 'register_screen.dart';
import 'account_setup_screen.dart';
import '../data/app_store.dart';
import 'main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _error;
  bool _busy = false;

  Future<void> _login() async {
    if (_busy) return;
    final login = _emailController.text.trim();
    final password = _passwordController.text;
    if (login.isEmpty || password.trim().isEmpty) {
      setState(() => _error = 'Nhập tài khoản và mật khẩu để tiếp tục.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final store = AppStore.read(context);
      if (!await store.signIn(login, password)) {
        await store.startDemoSession();
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        AppSlideRoute(page: const MainNavigationScreen()),
        (_) => false,
      );
    } catch (_) {
      if (mounted) setState(() => _error = 'Chưa thể lưu phiên đăng nhập.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showDemo({bool social = false}) {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(social ? 'Đăng nhập bản demo' : 'Khôi phục mật khẩu'),
        content: Text(
          social
              ? 'Bản demo lưu tài khoản trên thiết bị. Bạn có thể dùng tài khoản mẫu.'
              : 'Khôi phục qua email cần dịch vụ xác thực. Bạn có thể dùng tài khoản mẫu nếu đang trình diễn.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('Đóng'),
          ),
          TextButton(
            onPressed: () {
              _emailController.text = AppStore.demoEmail;
              _passwordController.text = AppStore.demoPassword;
              Navigator.of(dialog).pop();
            },
            child: const Text('Điền tài khoản mẫu'),
          ),
        ],
      ),
    );
  }

  void _goToRegister() {
    Navigator.of(context).push(AppSlideRoute(page: const RegisterScreen()));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Khối tròn trang trí góc trên bên phải
          Positioned(
            top: -60,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.space24,
                vertical: AppTheme.space16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppTheme.space16),

                  // Logo EduPath
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 72,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: AppTheme.space24),

                  // Tiêu đề chào mừng
                  Text(
                    'Chào mừng trở lại!',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.space8),

                  Text(
                    'Nhập tài khoản và mật khẩu bất kỳ để dùng thử',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppTheme.space24),

                  // Thẻ điểm nhấn thông điệp (Highlight Card)
                  AppCard(
                    variant: AppCardVariant.highlight,
                    padding: const EdgeInsets.all(AppTheme.space16),
                    child: Row(
                      children: [
                        const SizedBox(width: AppTheme.space12),
                        SizedBox(
                          width: 92,
                          height: 98,
                          child: Stack(
                            children: [
                              Positioned(
                                left: 0,
                                top: -12,
                                width: 183.81,
                                height: 122.19,
                                child: Image.asset(
                                  'assets/images/login_illustration_figma.png',
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppTheme.space16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Học đúng lộ trình',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppTheme.space4),
                              Text(
                                'Ôn đúng trọng tâm',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppTheme.space4),
                              Text(
                                'Theo dõi tiến độ mỗi ngày',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppTheme.space24),

                  AppTextField(
                    label: 'Tài khoản',
                    hintText: 'Nhập tên tài khoản hoặc email',
                    controller: _emailController,
                  ),

                  const SizedBox(height: AppTheme.space16),

                  // Ô nhập Mật khẩu
                  AppTextField(
                    label: 'Mật khẩu',
                    hintText: 'Nhập mật khẩu',
                    controller: _passwordController,
                    isPassword: true,
                  ),

                  const SizedBox(height: AppTheme.space12),

                  // Quên mật khẩu link
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () async {
                        final reset = await Navigator.of(context).push(
                          AppSlideRoute<bool>(
                            page: const ForgotDemoPasswordScreen(),
                          ),
                        );
                        if (!context.mounted || reset != true) return;
                        _emailController.text = AppStore.demoEmail;
                        _passwordController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Mật khẩu mẫu đã được cập nhật.'),
                          ),
                        );
                      },
                      child: Text(
                        'Quên mật khẩu?',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.space24),

                  if (_error case final message?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppTheme.space8),
                      child: Text(
                        message,
                        style: AppTheme.bodySmall.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  // Nút Đăng nhập
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: AppButton(
                        text: _busy ? 'Đang đăng nhập…' : 'Đăng nhập',
                        height: 52,
                        borderRadius: 12,
                        onPressed: _busy ? null : _login,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.space24),

                  // Hoặc đăng nhập bằng
                  Text(
                    'Hoặc đăng nhập bằng',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppTheme.space16),

                  // Các nút đăng nhập mạng xã hội
                  Row(
                    children: [
                      Expanded(
                        child: _SocialButton(
                          iconPath: 'assets/images/ic_facebook.png',
                          onTap: () => _showDemo(social: true),
                        ),
                      ),
                      const SizedBox(width: AppTheme.space12),
                      Expanded(
                        child: _SocialButton(
                          iconPath: 'assets/images/ic_google.png',
                          onTap: () => _showDemo(social: true),
                        ),
                      ),
                      const SizedBox(width: AppTheme.space12),
                      Expanded(
                        child: _SocialButton(
                          iconPath: 'assets/images/ic_apple.png',
                          onTap: () => _showDemo(social: true),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.space24),

                  // Liên kết chuyển sang Đăng ký
                  Center(
                    child: GestureDetector(
                      onTap: _goToRegister,
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                          children: [
                            const TextSpan(text: 'Chưa có tài khoản? '),
                            TextSpan(
                              text: 'Đăng ký',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.space16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String iconPath;
  final VoidCallback onTap;

  const _SocialButton({required this.iconPath, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Image.asset(
              iconPath,
              width: 26,
              height: 26,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
