import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_route.dart';
import '../theme/app_theme.dart';
import '../widgets/edupath_mark.dart';
import '../widgets/widgets.dart';

class VerifyAccountScreen extends StatefulWidget {
  const VerifyAccountScreen({
    super.key,
    required this.email,
    this.recovery = false,
  });

  final String email;
  final bool recovery;

  @override
  State<VerifyAccountScreen> createState() => _VerifyAccountScreenState();
}

class _VerifyAccountScreenState extends State<VerifyAccountScreen> {
  String _input = '';
  late String _code = _newCode();
  DateTime _expires = DateTime.now().add(const Duration(minutes: 5));
  String? _error;
  final _controller = TextEditingController();

  String _newCode() => (100000 + Random.secure().nextInt(900000)).toString();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    if (DateTime.now().isAfter(_expires)) {
      setState(() => _error = 'Mã đã hết hạn. Hãy tạo mã mới.');
    } else if (_code != _input) {
      setState(() => _error = 'Mã xác minh chưa đúng.');
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) => _AccountFrame(
    title: 'Xác minh tài khoản',
    subtitle: 'Xác minh địa chỉ email của bạn trong bản demo.',
    illustration: SizedBox(
      width: 212,
      height: 168,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 212,
            height: 146,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          Positioned(
            top: 0,
            left: 20,
            right: 20,
            height: 115,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Icon(Icons.check, color: AppColors.primary, size: 36),
              ),
            ),
          ),
          Container(
            width: 183,
            height: 73,
            decoration: BoxDecoration(
              color: AppColors.primaryAccent,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    ),
    children: [
      Card(
        color: AppColors.primaryLight,
        elevation: 0,
        child: ListTile(
          title: Text(widget.email, style: AppTheme.bodySmall),
          trailing: TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Thay đổi'),
          ),
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 58,
        child: Stack(
          fit: StackFit.expand,
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: const InputDecoration(
                labelText: 'Mã xác minh',
                border: InputBorder.none,
              ),
              style: const TextStyle(color: Colors.transparent),
              showCursor: false,
              onChanged: (value) => setState(() => _input = value),
              onSubmitted: (_) => _verify(),
            ),
            IgnorePointer(
              child: Row(
                children: [
                  for (var index = 0; index < 6; index++)
                    Expanded(
                      child: Container(
                        alignment: Alignment.center,
                        margin: EdgeInsets.only(right: index == 5 ? 0 : 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: index == _input.length
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          index < _input.length ? _input[index] : '',
                          style: AppTheme.h2,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Mã dùng thử $_code',
        style: AppTheme.body,
        textAlign: TextAlign.center,
      ),
      TextButton(
        onPressed: () => setState(() {
          _code = _newCode();
          _input = '';
          _controller.clear();
          _error = null;
          _expires = DateTime.now().add(const Duration(minutes: 5));
        }),
        child: const Text('Tạo mã mới'),
      ),
      if (_error case final message?) _FormError(message),
      const SizedBox(height: 16),
      AppButton(
        text: 'Xác minh',
        height: 54,
        onPressed: _input.length == 6 ? _verify : null,
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: Text(widget.recovery ? 'Quay lại' : 'Quay lại đăng ký'),
      ),
    ],
  );
}

class ForgotDemoPasswordScreen extends StatefulWidget {
  const ForgotDemoPasswordScreen({super.key});

  @override
  State<ForgotDemoPasswordScreen> createState() =>
      _ForgotDemoPasswordScreenState();
}

class _ForgotDemoPasswordScreenState extends State<ForgotDemoPasswordScreen> {
  final _email = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _recover() async {
    if (_email.text.trim().toLowerCase() != AppStore.demoEmail) {
      setState(
        () => _error =
            'Khôi phục tại đây áp dụng cho tài khoản mẫu ${AppStore.demoEmail}.',
      );
      return;
    }
    final verified = await Navigator.of(context).push(
      AppSlideRoute<bool>(
        page: const VerifyAccountScreen(
          email: AppStore.demoEmail,
          recovery: true,
        ),
      ),
    );
    if (!mounted || verified != true) return;
    final reset = await Navigator.of(
      context,
    ).push(AppSlideRoute<bool>(page: const _ResetDemoPasswordScreen()));
    if (mounted && reset == true) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => _AccountFrame(
    title: 'Quên mật khẩu?',
    subtitle: 'Nhập email của tài khoản mẫu để đặt lại mật khẩu trên thiết bị.',
    illustration: SizedBox(
      width: 281,
      height: 244,
      child: Stack(
        children: [
          Positioned(
            left: -304.21,
            top: -47,
            width: 1876.60,
            height: 1252.04,
            child: Image.asset(
              'assets/images/home_hero_figma.png',
              fit: BoxFit.fill,
            ),
          ),
        ],
      ),
    ),
    children: [
      AppTextField(
        label: 'Email sinh viên',
        hintText: 'Nhập email của bạn',
        controller: _email,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 20),
      Text(
        'Mã xác minh được hiển thị trong bản demo.',
        style: AppTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
      if (_error case final text?) _FormError(text),
      const SizedBox(height: 16),
      AppButton(
        text: 'Tiếp tục đặt lại mật khẩu',
        height: 54,
        onPressed: _recover,
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Quay lại đăng nhập'),
      ),
    ],
  );
}

class _ResetDemoPasswordScreen extends StatefulWidget {
  const _ResetDemoPasswordScreen();

  @override
  State<_ResetDemoPasswordScreen> createState() =>
      _ResetDemoPasswordScreenState();
}

class _ResetDemoPasswordScreenState extends State<_ResetDemoPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final password = _password.text;
    if (password.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[a-z]').hasMatch(password) ||
        !RegExp(r'[0-9\W]').hasMatch(password) ||
        password != _confirm.text) {
      setState(
        () =>
            _error = 'Kiểm tra các yêu cầu mật khẩu và nhập lại phần xác nhận.',
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await AppStore.read(context).resetDemoPassword(password);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Chưa thể lưu mật khẩu mới.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => _AccountFrame(
    title: 'Đặt lại mật khẩu',
    subtitle: 'Tạo mật khẩu mới cho tài khoản mẫu.',
    illustration: SizedBox(
      width: 142,
      height: 200,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: 337.43,
            height: 224.24,
            child: Image.asset(
              'assets/images/reset_password_figma.png',
              fit: BoxFit.fill,
            ),
          ),
        ],
      ),
    ),
    children: [
      AppTextField(
        label: 'Mật khẩu mới',
        hintText: 'Nhập mật khẩu mới',
        controller: _password,
        isPassword: true,
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: 'Xác nhận mật khẩu mới',
        hintText: 'Nhập lại mật khẩu mới',
        controller: _confirm,
        isPassword: true,
      ),
      const SizedBox(height: 16),
      Text(
        'Ít nhất 8 ký tự. Có chữ hoa, chữ thường và số hoặc ký tự đặc biệt.',
        style: AppTheme.bodySmall,
      ),
      if (_error case final message?) _FormError(message),
      const SizedBox(height: 16),
      AppButton(
        text: 'Đặt lại mật khẩu',
        height: 54,
        onPressed: _saving ? null : _reset,
      ),
    ],
  );
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.name});

  final String name;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final _name = TextEditingController(text: widget.name);
  final _school = TextEditingController();
  final _faculty = TextEditingController();
  final _subjects = <String>{};
  String? _avatar;
  int _minutes = 30;

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    _faculty.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 82,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (mounted) setState(() => _avatar = base64Encode(bytes));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa thể mở thư viện ảnh.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _AccountFrame(
    title: 'Thiết lập hồ sơ của bạn',
    subtitle:
        'Hoàn thiện thông tin để có trải nghiệm học tập tốt hơn cùng EduPath.',
    children: [
      Row(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundImage: _avatar == null
                ? const AssetImage('assets/images/profile_avatar_figma.png')
                : MemoryImage(base64Decode(_avatar!)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextButton(
              onPressed: _pickAvatar,
              child: const Text('Thêm ảnh đại diện'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      AppTextField(
        label: 'Họ và tên',
        hintText: 'Nhập họ và tên của bạn',
        controller: _name,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppTextField(
              label: 'Trường',
              hintText: 'Đại học …',
              controller: _school,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppTextField(
              label: 'Khoa / Lớp',
              hintText: 'Nhập khoa',
              controller: _faculty,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text('Môn học quan tâm', style: AppTheme.h3),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final name in [
            'Tin học đại cương',
            'Tiếng Anh cơ bản',
            'Toán cao cấp',
            'Triết học Mác - Lênin',
            'Pháp luật đại cương',
            'Kỹ năng mềm',
          ])
            FilterChip(
              label: Text(name),
              selected: _subjects.contains(name),
              onSelected: (selected) => setState(() {
                if (selected) {
                  _subjects.add(name);
                } else {
                  _subjects.remove(name);
                }
              }),
            ),
        ],
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<int>(
        decoration: const InputDecoration(
          labelText: 'Mục tiêu học tập mỗi ngày',
        ),
        initialValue: _minutes,
        items: [
          for (final value in [15, 30, 45, 60])
            DropdownMenuItem(value: value, child: Text('$value phút')),
        ],
        onChanged: (value) {
          if (value != null) setState(() => _minutes = value);
        },
      ),
      const SizedBox(height: 16),
      AppButton(
        text: 'Hoàn tất',
        height: 54,
        onPressed: _name.text.trim().isEmpty
            ? null
            : () {
                Navigator.of(context).pop(<String, dynamic>{
                  'name': _name.text.trim(),
                  'school': _school.text.trim(),
                  'faculty': _faculty.text.trim(),
                  'interests': _subjects.toList(),
                  'dailyMinutes': _minutes,
                  'avatar': _avatar,
                });
              },
      ),
    ],
  );
}

class _AccountFrame extends StatelessWidget {
  const _AccountFrame({
    required this.title,
    required this.subtitle,
    required this.children,
    this.illustration,
  });

  final String title;
  final String subtitle;
  final Widget? illustration;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: AppColors.background,
      actions: const [
        Padding(padding: EdgeInsets.only(right: 16), child: EduPathMark()),
      ],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (illustration case final image?) Center(child: image),
          if (illustration != null) const SizedBox(height: 16),
          Text(title, style: AppTheme.h1, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    ),
  );
}

class _FormError extends StatelessWidget {
  const _FormError(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      message,
      style: AppTheme.bodySmall.copyWith(color: AppColors.error),
    ),
  );
}
