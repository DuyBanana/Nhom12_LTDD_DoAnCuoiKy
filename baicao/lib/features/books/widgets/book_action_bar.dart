import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/helpers.dart';
import '../../../data/models/book_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/database_repository.dart';
import '../../../shared/enums/book_type.dart';
import '../../book_details/screens/pdf_viewer_screen.dart';
import '../../chat/screens/chat_screen.dart';

class BookActionBar extends StatelessWidget {
  const BookActionBar({super.key, required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthRepository>().currentUser?.id;
    final isOwner = currentUserId != null && currentUserId == book.owner.id;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: book.type == BookType.digital
            ? Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (book.fileUrl != null && book.fileUrl!.isNotEmpty) {
                          DatabaseRepository.instance.saveDownloadHistory(
                            bookId: book.id,
                            title: book.title,
                            fileUrl: book.fileUrl!,
                            action: 'read',
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PdfViewerScreen(
                                pdfUrl: book.fileUrl!,
                                title: book.title,
                              ),
                            ),
                          );
                        } else {
                          showAppMessage(context, 'Chưa có file đính kèm');
                        }
                      },
                      icon: const Icon(Icons.chrome_reader_mode_outlined),
                      label: const Text('Đọc online'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        if (book.fileUrl != null && book.fileUrl!.isNotEmpty) {
                          await DatabaseRepository.instance.saveDownloadHistory(
                            bookId: book.id,
                            title: book.title,
                            fileUrl: book.fileUrl!,
                            action: 'download',
                          );
                          final uri = Uri.parse(book.fileUrl!);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          } else {
                            if (context.mounted) {
                              showAppMessage(context, 'Không thể tải xuống');
                            }
                          }
                        } else {
                          showAppMessage(context, 'Chưa có file tải xuống');
                        }
                      },
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Tải xuống'),
                    ),
                  ),
                ],
              )
            : FilledButton.icon(
                onPressed: isOwner
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(book: book),
                          ),
                        ),
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(isOwner ? 'Bài đăng của bạn' : 'Nhắn tin mượn sách'),
              ),
      ),
    );
  }
}
