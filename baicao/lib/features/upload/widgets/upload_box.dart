import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class UploadBox extends StatelessWidget {
  const UploadBox({super.key, required this.imagePath, required this.onPicked});

  final String? imagePath;
  final ValueChanged<String?> onPicked;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    onPicked(image?.path);
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null;
    return InkWell(
      onTap: _pickImage,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 170,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF94A3B8), width: 1.5),
        ),
        child: hasImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(File(imagePath!), fit: BoxFit.cover, width: double.infinity),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_upload_outlined, size: 42, color: Color(0xFF0F766E)),
                  SizedBox(height: 8),
                  Text('Bấm để tải ảnh sách hoặc bìa tài liệu'),
                ],
              ),
      ),
    );
  }
}
