import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/route_names.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/repositories/auth_repository.dart';
import '../widgets/auth_header.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  
  String? nameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;
  
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    
    setState(() {
      nameError = null;
      emailError = null;
      passwordError = null;
      confirmPasswordError = null;
    });

    bool hasError = false;

    if (name.isEmpty) {
      nameError = 'Vui lòng nhập họ và tên';
      hasError = true;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (email.isEmpty) {
      emailError = 'Vui lòng nhập email';
      hasError = true;
    } else if (!emailRegex.hasMatch(email)) {
      emailError = 'Email không hợp lệ';
      hasError = true;
    }

    final passwordRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_])[A-Za-z\d\W_]{8,}$');
    if (password.isEmpty) {
      passwordError = 'Vui lòng nhập mật khẩu';
      hasError = true;
    } else if (!passwordRegex.hasMatch(password)) {
      passwordError = 'Mật khẩu phải có ít nhất 8 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt';
      hasError = true;
    }

    if (confirmPassword.isEmpty) {
      confirmPasswordError = 'Vui lòng xác nhận mật khẩu';
      hasError = true;
    } else if (password != confirmPassword) {
      confirmPasswordError = 'Mật khẩu xác nhận không khớp';
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }
    
    setState(() => isLoading = true);
    try {
      await context.read<AuthRepository>().register(name, email, password);
      if (!mounted) return;
      showAppMessage(context, 'Đăng ký thành công, đang tự động đăng nhập...');
      await context.read<AuthRepository>().login(email, password);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, RouteNames.main);
    } on AuthException catch (e) {
      if (mounted) {
        if (e.message.contains('Email not confirmed')) {
          showAppMessage(context, 'Đăng ký thành công! Vui lòng kiểm tra email để xác nhận tài khoản.');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 36),
            const AuthHeader(
              title: 'Tạo tài khoản',
              subtitle: 'Tạo hồ sơ để đăng sách, mượn sách và quản lý tài liệu của bạn.',
            ),
            const SizedBox(height: 28),
            CustomTextField(
              label: 'Họ và tên', 
              icon: Icons.person_outline, 
              controller: nameController,
              errorText: nameError,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Email', 
              icon: Icons.mail_outline, 
              controller: emailController,
              errorText: emailError,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Mật khẩu', 
              icon: Icons.lock_outline, 
              obscureText: true, 
              controller: passwordController,
              errorText: passwordError,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Xác nhận mật khẩu', 
              icon: Icons.lock_outline, 
              obscureText: true, 
              controller: confirmPasswordController,
              errorText: confirmPasswordError,
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: isLoading ? 'Đang xử lý...' : 'Đăng ký',
              onPressed: isLoading ? null : () => _handleRegister(),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đã có tài khoản? Đăng nhập'),
            ),
          ],
        ),
      ),
    );
  }
}
