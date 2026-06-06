import 'package:flutter/material.dart';

import '../../../core/widgets/book_card.dart';
import '../../../data/models/book_model.dart';

class HorizontalBookList extends StatelessWidget {
  const HorizontalBookList({
    super.key,
    required this.title,
    required this.books,
  });

  final String title;
  final List<BookModel> books;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 248,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => BookCard(book: books[index]),
          ),
        ),
      ],
    );
  }
}
