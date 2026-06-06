import 'package:flutter/material.dart';

import '../../../data/models/book_model.dart';
import '../../../shared/enums/book_type.dart';

class MyLibrarySection extends StatelessWidget {
  const MyLibrarySection({super.key, required this.books});

  final List<BookModel> books;

  @override
  Widget build(BuildContext context) {
    final paperBooks = books.where((book) => book.type == BookType.paper).toList();
    final digitalFiles = books.where((book) => book.type == BookType.digital).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thư viện của tôi',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Chỉ hiển thị sách và tài liệu do tài khoản này đăng.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
        ),
        const SizedBox(height: 10),
        if (books.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Bạn chưa đăng sách hoặc tài liệu nào.',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          )
        else ...[
          _LibraryGroup(
            title: 'Sách giấy',
            books: paperBooks,
            emptyText: 'Chưa đăng sách giấy.',
          ),
          const SizedBox(height: 10),
          _LibraryGroup(
            title: 'Tài liệu/file',
            books: digitalFiles,
            emptyText: 'Chưa tải tài liệu/file.',
          ),
        ],
      ],
    );
  }
}

class _LibraryGroup extends StatelessWidget {
  const _LibraryGroup({
    required this.title,
    required this.books,
    required this.emptyText,
  });

  final String title;
  final List<BookModel> books;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title (${books.length})',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (books.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              emptyText,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          )
        else
          for (final book in books)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _LibraryBookTile(book: book),
            ),
      ],
    );
  }
}

class _LibraryBookTile extends StatelessWidget {
  const _LibraryBookTile({required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    final isPaper = book.type == BookType.paper;

    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: CircleAvatar(
        backgroundColor: book.coverColor,
        child: Icon(
          isPaper ? Icons.menu_book_outlined : Icons.description_outlined,
          color: Colors.white,
        ),
      ),
      title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        isPaper
            ? 'Sách giấy • ${_statusLabel(book.status)}'
            : 'Tài liệu/file đã tải lên',
      ),
      trailing: const Icon(Icons.more_horiz),
    );
  }

  String _statusLabel(String status) {
    return switch (status) {
      'available' => 'Đang có sẵn',
      'borrowed' => 'Đã được mượn',
      _ => status.isEmpty ? 'Chưa rõ trạng thái' : status,
    };
  }
}
