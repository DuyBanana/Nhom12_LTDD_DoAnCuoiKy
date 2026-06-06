import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/route_names.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/repositories/auth_repository.dart';
import '../widgets/auth_header.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> _updatePassword() async {
    final password = passwordController.text.trim();

    if (password.length < 6) {
      showAppMessage(context, 'Mật khẩu phải chứa ít nhất 6 ký tự');
      return;
    }

    setState(() => isLoading = true);

    try {
      await context.read<AuthRepository>().updatePassword(password);
      if (!mounted) return;
      
      showAppMessage(context, 'Cập nhật mật khẩu thành công!');
      // Sau khi đổi xong, điều hướng về màn hình chính (vì user thực tế đã đăng nhập thông qua recovery session)
      Navigator.pushReplacementNamed(context, RouteNames.main);
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, 'Có lỗi xảy ra: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đổi mật khẩu'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const AuthHeader(
              title: 'Mật khẩu mới',
              subtitle: 'Vui lòng nhập mật khẩu mới cho tài khoản của bạn.',
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Mật khẩu mới',
              icon: Icons.lock_outline,
              obscureText: true,
              controller: passwordController,
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: isLoading ? 'Đang cập nhật...' : 'Cập nhật mật khẩu',
              onPressed: isLoading ? null : _updatePassword,
            ),
          ],
        ),
      ),
    );
  }
}
