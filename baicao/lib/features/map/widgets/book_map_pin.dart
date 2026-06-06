import 'package:flutter/material.dart';

import '../../../data/models/book_model.dart';
import '../../books/widgets/book_hero_image.dart';

class BookMapPin extends StatelessWidget {
  const BookMapPin({super.key, required this.book, required this.onTap});

  final BookModel book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          // Cái đuôi chỉ xuống (Marker tail)
          Positioned(
            bottom: -8,
            child: Icon(
              Icons.location_on,
              size: 32,
              color: Theme.of(context).colorScheme.primary,
              shadows: const [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
            ),
          ),
          // Ảnh bìa sách hình tròn
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
            ),
            child: ClipOval(
              child: BookHeroImage(book: book),
            ),
          ),
        ],
      ),
    );
  }
}
