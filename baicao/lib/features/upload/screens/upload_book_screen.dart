import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/service/storage_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/models/book_model.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../shared/enums/book_type.dart';
import '../widgets/book_type_selector.dart';
import '../widgets/upload_box.dart';

class UploadBookScreen extends StatefulWidget {
  const UploadBookScreen({super.key});

  @override
  State<UploadBookScreen> createState() => _UploadBookScreenState();
}

class _UploadBookScreenState extends State<UploadBookScreen> {
  final titleController = TextEditingController();
  final authorController = TextEditingController();
  final descriptionController = TextEditingController();
  final externalLinkController = TextEditingController();
  BookType type = BookType.paper;
  String? imagePath;
  fp.PlatformFile? bookFile;
  bool isLoading = false;

  String selectedCategory = 'Tiểu thuyết';
  final List<String> categories = ['Tiểu thuyết', 'Kỹ năng sống', 'Công nghệ thông tin', 'Ngoại ngữ', 'Kinh tế', 'Khác'];
  bool useExternalLink = false;

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    descriptionController.dispose();
    externalLinkController.dispose();
    super.dispose();
  }

  Future<void> _pickBookFile() async {
    fp.FilePickerResult? result = await fp.FilePicker.pickFiles(
      type: fp.FileType.custom,
      allowedExtensions: ['pdf', 'epub'],
    );
    if (result != null) {
      setState(() => bookFile = result.files.first);
    }
  }

  Future<void> _submit() async {
    final title = titleController.text.trim();
    final author = authorController.text.trim();
    final desc = descriptionController.text.trim();
    final link = externalLinkController.text.trim();

    if (imagePath == null) {
      showAppMessage(context, 'Vui lòng chọn ảnh bìa sách');
      return;
    }
    if (title.isEmpty) {
      showAppMessage(context, 'Vui lòng nhập tên sách');
      return;
    }
    if (author.isEmpty) {
      showAppMessage(context, 'Vui lòng nhập tên tác giả');
      return;
    }
    if (desc.isEmpty) {
      showAppMessage(context, 'Vui lòng nhập mô tả sách');
      return;
    }

    if (type == BookType.digital) {
      if (!useExternalLink && bookFile == null) {
        showAppMessage(context, 'Vui lòng tải lên file sách');
        return;
      }
      if (useExternalLink && link.isEmpty) {
        showAppMessage(context, 'Vui lòng nhập đường dẫn file');
        return;
      }
    }

    final currentUser = context.read<AuthRepository>().currentUser;
    if (currentUser == null) {
      showAppMessage(context, 'Vui lòng đăng nhập');
      return;
    }

    setState(() => isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      String? coverUrl;
      String? fileUrl;

      // Upload cover image
      if (imagePath != null) {
        coverUrl = await StorageService.instance.uploadFile(
          bucket: 'covers',
          file: File(imagePath!),
          fileName: 'cover.jpg',
          contentType: 'image/jpeg',
        );
      }

      // Upload digital file
      if (type == BookType.digital) {
        if (!useExternalLink && bookFile != null && bookFile!.path != null) {
          fileUrl = await StorageService.instance.uploadFile(
            bucket: 'books_files',
            file: File(bookFile!.path!),
            fileName: bookFile!.name,
            contentType: bookFile!.extension == 'pdf'
                ? 'application/pdf'
                : 'application/epub+zip',
          );
        } else if (useExternalLink) {
          fileUrl = link;
        }
      }

      // Get GPS
      double? lat, lng;
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );
        lat = position.latitude;
        lng = position.longitude;
      } catch (e) {
        debugPrint('Cannot get GPS: $e');
      }

      final bookData = {
        'title': title,
        'author': author,
        'category': selectedCategory,
        'type': type.name,
        'owner_id': currentUser.id,
        'description': desc,
        'localImagePath': coverUrl,
        'file_url': fileUrl,
        'latitude': lat,
        'longitude': lng,
        'status': 'available',
      };

      final response = await supabase
          .from('books')
          .insert(bookData)
          .select()
          .single();

      if (!mounted) return;

      // Add to local state
      final newBook = BookModel.fromJson(response, currentUser);
      final bookRepository = context.read<BookRepository>();
      await bookRepository.addBook(newBook);
      if (!mounted) return;

      showAppMessage(context, 'Đã đăng thành công!');
      titleController.clear();
      authorController.clear();
      descriptionController.clear();
      externalLinkController.clear();
      setState(() {
        imagePath = null;
        bookFile = null;
        useExternalLink = false;
        selectedCategory = categories.first;
        type = BookType.paper;
      });
    } catch (e) {
      if (mounted) showAppMessage(context, 'Lỗi đăng sách: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng sách/tài liệu')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              UploadBox(
                imagePath: imagePath,
                onPicked: (path) => setState(() => imagePath = path),
              ),
              const SizedBox(height: 16),
              BookTypeSelector(
                type: type,
                onChanged: (value) => setState(() => type = value),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Thể loại sách',
                  border: OutlineInputBorder(),
                ),
                items: categories.map((cat) {
                  return DropdownMenuItem(value: cat, child: Text(cat));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => selectedCategory = val);
                },
              ),
              if (type == BookType.digital) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Tải file', style: TextStyle(fontSize: 14)),
                        value: false,
                        groupValue: useExternalLink,
                        onChanged: (val) => setState(() => useExternalLink = val!),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Dán link', style: TextStyle(fontSize: 14)),
                        value: true,
                        groupValue: useExternalLink,
                        onChanged: (val) => setState(() => useExternalLink = val!),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                if (!useExternalLink)
                  OutlinedButton.icon(
                    onPressed: _pickBookFile,
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      bookFile != null
                          ? 'Đã chọn: ${bookFile!.name}'
                          : 'Tải lên file sách (PDF, EPUB)',
                    ),
                  )
                else
                  CustomTextField(
                    label: 'Đường dẫn tải sách (Google Drive, v.v.)',
                    controller: externalLinkController,
                  ),
              ],
              const SizedBox(height: 16),
              CustomTextField(label: 'Tên sách', controller: titleController),
              const SizedBox(height: 12),
              CustomTextField(label: 'Tác giả', controller: authorController),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Mô tả',
                controller: descriptionController,
                maxLines: 4,
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: isLoading ? 'Đang tải lên...' : 'Đăng ngay',
                icon: Icons.publish_rounded,
                onPressed: isLoading ? null : () => _submit(),
              ),
            ],
          ),
          if (isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
