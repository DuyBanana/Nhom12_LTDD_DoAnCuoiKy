import 'package:flutter/material.dart';

import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/auth/widgets/auth_wrapper.dart';
import '../../shared/bottom_nav/main_navigation.dart';
import 'route_names.dart';

class AppRoutes {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final page = switch (settings.name) {
      RouteNames.register => const RegisterScreen(),
      RouteNames.forgotPassword => const ForgotPasswordScreen(),
      RouteNames.resetPassword => const ResetPasswordScreen(),
      RouteNames.main => const MainNavigation(),
      _ => const AuthWrapper(),
    };

    return MaterialPageRoute(builder: (_) => page);
  }
}
