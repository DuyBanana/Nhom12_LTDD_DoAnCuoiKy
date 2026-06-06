import 'package:flutter/material.dart';

import '../../../data/models/book_model.dart';
import '../../books/screens/book_details_screen.dart';

class SearchResultList extends StatelessWidget {
  const SearchResultList({super.key, required this.books});

  final List<BookModel> books;

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return const Center(child: Text('Không tìm thấy sách phù hợp'));
    }

    return Column(
      children: [
        for (final book in books)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: CircleAvatar(backgroundColor: book.coverColor),
              title: Text(book.title),
              subtitle: Text('${book.author} • ${book.category}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookDetailsScreen(book: book),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
