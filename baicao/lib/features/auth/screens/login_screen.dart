import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/route_names.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/repositories/auth_repository.dart';
import '../widgets/auth_header.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with WidgetsBindingObserver {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && isLoading) {
      // Khi quay lại app từ trình duyệt, tắt loading
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) return;

    setState(() => isLoading = true);
    try {
      await context.read<AuthRepository>().login(email, password);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, RouteNames.main);
    } on AuthException catch (e) {
      if (mounted) {
        if (e.message.contains('Email not confirmed')) {
          showAppMessage(
            context,
            'Vui lòng kiểm tra email để xác nhận tài khoản trước khi đăng nhập.',
          );
        } else {
          showAppMessage(context, 'Lỗi: ${e.message}');
        }
      }
    } catch (e) {
      if (mounted) showAppMessage(context, 'Lỗi hệ thống: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => isLoading = true);
    try {
      await context.read<AuthRepository>().signInWithGoogle();
      // Không gọi Navigator.pushReplacementNamed ở đây nữa
      // AuthWrapper sẽ tự động bắt sự kiện đăng nhập thành công và chuyển trang
    } catch (e) {
      if (mounted) {
        showAppMessage(context, 'Lỗi đăng nhập Google: $e');
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 36),
            const AuthHeader(
              title: 'Đăng nhập',
              subtitle:
                  'Chia sẻ sách giấy, tài liệu số và kết nối với cộng đồng học tập quanh bạn.',
            ),
            const SizedBox(height: 28),
            CustomTextField(
              label: 'Email',
              icon: Icons.mail_outline,
              controller: emailController,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Mật khẩu',
              icon: Icons.lock_outline,
              obscureText: true,
              controller: passwordController,
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: isLoading ? 'Đang xử lý...' : 'Đăng nhập',
              onPressed: isLoading ? null : () => _handleLogin(),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, RouteNames.register),
              child: const Text('Chưa có tài khoản? Đăng ký'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, RouteNames.forgotPassword),
              child: const Text('Quên mật khẩu?'),
            ),
            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: isLoading ? null : _handleGoogleLogin,
              icon: const Icon(Icons.g_mobiledata),
              label: const Text('Tiếp tục với Google'),
            ),
          ],
        ),
      ),
    );
  }
}
