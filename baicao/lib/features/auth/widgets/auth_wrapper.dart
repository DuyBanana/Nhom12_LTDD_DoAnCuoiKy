import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/routes/route_names.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../shared/bottom_nav/main_navigation.dart';
import '../screens/login_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      final session = data.session;

      if (data.event == AuthChangeEvent.passwordRecovery) {
        // Sự kiện khôi phục mật khẩu từ link trong email
        Navigator.of(context).pushReplacementNamed(RouteNames.resetPassword);
      } else {
        // Cập nhật lại UI dựa trên session mới mà không hủy AuthWrapper
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Trạng thái ban đầu
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      return const MainNavigation();
    }
    return const LoginScreen();
  }
}
