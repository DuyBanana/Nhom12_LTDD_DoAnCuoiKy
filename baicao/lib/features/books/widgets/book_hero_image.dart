import 'dart:io';

import 'package:flutter/material.dart';

import '../../../data/models/book_model.dart';
import '../../../shared/enums/book_type.dart';

class BookHeroImage extends StatelessWidget {
  const BookHeroImage({super.key, required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    if (book.localImagePath != null && book.localImagePath!.isNotEmpty) {
      if (book.localImagePath!.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(book.localImagePath!, fit: BoxFit.cover, width: double.infinity),
        );
      } else if (File(book.localImagePath!).existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(File(book.localImagePath!), fit: BoxFit.cover, width: double.infinity),
        );
      }
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: book.coverColor, borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            book.type == BookType.paper ? Icons.menu_book_rounded : Icons.description_rounded,
            color: Colors.white,
            size: 38,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              book.category,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
