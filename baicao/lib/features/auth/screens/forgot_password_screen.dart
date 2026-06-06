import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/repositories/auth_repository.dart';
import '../widgets/auth_header.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();

  bool isLoading = false;

  Future<void> _resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      showAppMessage(context, 'Vui lòng nhập email');
      return;
    }

    setState(() => isLoading = true);

    try {
      await context.read<AuthRepository>().forgotPassword(email);

      if (!mounted) return;

      showAppMessage(
        context,
        'Liên kết đặt lại mật khẩu đã được gửi tới email của bạn.',
      );
      emailController.clear();
    } catch (e) {
      if (!mounted) return;

      showAppMessage(context, 'Có lỗi xảy ra: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quên mật khẩu'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const AuthHeader(
              title: 'Khôi phục mật khẩu',
              subtitle:
                  'Nhập email đã đăng ký để nhận liên kết đặt lại mật khẩu.',
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Email',
              icon: Icons.mail_outline,
              controller: emailController,
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: isLoading
                  ? 'Đang gửi...'
                  : 'Gửi liên kết đặt lại mật khẩu',
              onPressed: isLoading ? null : _resetPassword,
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Quay lại đăng nhập'),
            ),
          ],
        ),
      ),
    );
  }
}
