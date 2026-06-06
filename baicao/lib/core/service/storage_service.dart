import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  StorageService._();

  static final instance = StorageService._();
  final _supabase = Supabase.instance.client;

  Future<String> uploadFile({
    required String bucket,
    required File file,
    required String fileName,
    String? contentType,
  }) async {
    // Làm sạch tên file (chỉ giữ lại chữ cái không dấu, số, dấu chấm và gạch dưới)
    final extension = fileName.contains('.') ? fileName.split('.').last : '';
    final safeName = '${DateTime.now().millisecondsSinceEpoch}.$extension';
    final path = safeName;
    await _supabase.storage.from(bucket).upload(
          path,
          file,
          fileOptions: FileOptions(
            upsert: false,
            contentType: contentType,
          ),
        );
    return _supabase.storage.from(bucket).getPublicUrl(path);
  }
}
