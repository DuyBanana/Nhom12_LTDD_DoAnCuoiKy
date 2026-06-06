import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';

class AuthRepository extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  UserModel? currentUser;

  bool get isLoggedIn => currentUser != null;

  AuthRepository() {
    _initAuth();
  }

  void _initAuth() {
    _supabase.auth.onAuthStateChange.listen((data) {
      if (data.session == null) {
        currentUser = null;
        notifyListeners();
      } else {
        _fetchUserProfile(data.session!.user.id);
      }
    });
  }

  Future<void> _fetchUserProfile(String userId) async {
    try {
      final data = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (data != null) {
        currentUser = UserModel.fromJson(data);
        notifyListeners();
      } else {
        // Profile does not exist, let's create it now that we are authenticated
        final user = _supabase.auth.currentUser;
        if (user != null) {
          final newProfile = {
            'id': user.id,
            'name': user.userMetadata?['name'] ?? 'Người dùng',
            'email': user.email,
            'school': 'Chưa cập nhật',
            'area': 'Chưa cập nhật',
          };
          await _supabase.from('users').insert(newProfile);
          currentUser = UserModel.fromJson(newProfile);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
    }
  }

  Future<void> login(String email, String password) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signInWithGoogle() async {
    await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.baicao://login-callback/',
    );
  }

  Future<void> register(String name, String email, String password) async {
    await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
  }

  Future<void> forgotPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  Future<void> updatePassword(String newPassword) async {
    await _supabase.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> updateProfile({
    String? name,
    String? school,
    String? area,
    String? avatarUrl,
  }) async {
    if (currentUser == null) return;

    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (school != null) updates['school'] = school;
    if (area != null) updates['area'] = area;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    if (updates.isEmpty) return;

    try {
      await _supabase.from('users').update(updates).eq('id', currentUser!.id);
      await _fetchUserProfile(currentUser!.id);
    } catch (e) {
      debugPrint('Error updating profile: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}
