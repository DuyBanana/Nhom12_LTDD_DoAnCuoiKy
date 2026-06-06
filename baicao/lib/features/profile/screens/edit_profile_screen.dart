import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/repositories/auth_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _schoolController = TextEditingController();
  final _areaController = TextEditingController();
  
  File? _imageFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthRepository>().currentUser;
      if (user != null) {
        _nameController.text = user.name;
        _schoolController.text = user.school;
        _areaController.text = user.area;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _schoolController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        showAppMessage(context, 'Không thể mở thư viện ảnh');
      }
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final school = _schoolController.text.trim();
    final area = _areaController.text.trim();

    if (name.isEmpty) {
      showAppMessage(context, 'Vui lòng nhập họ và tên');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepo = context.read<AuthRepository>();
      String? avatarUrl;

      if (_imageFile != null) {
        final userId = authRepo.currentUser!.id;
        final ext = _imageFile!.path.split('.').last;
        final fileName = 'avatar_$userId.${DateTime.now().millisecondsSinceEpoch}.$ext';
        final storage = Supabase.instance.client.storage.from('avatars');
        
        await storage.upload(
          fileName,
          _imageFile!,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
        );
        avatarUrl = storage.getPublicUrl(fileName);
      }

      await authRepo.updateProfile(
        name: name,
        school: school,
        area: area,
        avatarUrl: avatarUrl,
      );

      if (mounted) {
        showAppMessage(context, 'Đã lưu hồ sơ thành công');
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Update profile error: $e');
      if (mounted) {
        showAppMessage(context, 'Có lỗi xảy ra, vui lòng thử lại.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().currentUser;
    final initial = user?.name.trim().isEmpty == true ? '?' : user?.name.characters.first ?? '?';
    final currentAvatarUrl = user?.avatarUrl;

    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa hồ sơ')),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: user?.avatarColor ?? Colors.teal,
                  backgroundImage: _imageFile != null
                      ? FileImage(_imageFile!)
                      : (currentAvatarUrl != null && currentAvatarUrl.isNotEmpty
                          ? NetworkImage(currentAvatarUrl)
                          : null) as ImageProvider?,
                  child: (_imageFile == null && (currentAvatarUrl == null || currentAvatarUrl.isEmpty))
                      ? Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          CustomTextField(
            label: 'Họ và tên',
            controller: _nameController,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            label: 'Trường/lớp',
            controller: _schoolController,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            label: 'Khu vực',
            controller: _areaController,
          ),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Lưu thay đổi',
            onPressed: _saveProfile,
          ),
        ],
      ),
    );
  }
}
