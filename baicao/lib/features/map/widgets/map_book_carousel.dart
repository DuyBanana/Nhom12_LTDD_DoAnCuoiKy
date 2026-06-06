import 'package:flutter/material.dart';

import '../../../data/models/book_model.dart';
import '../../books/screens/book_details_screen.dart';
import '../../books/widgets/book_hero_image.dart';

class MapBookCarousel extends StatelessWidget {
  const MapBookCarousel({super.key, required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x22000000), blurRadius: 18),
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: 76, height: 92, child: BookHeroImage(book: book)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${book.owner.name} • ${book.owner.distance}',
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailsScreen(book: book),
                      ),
                    ),
                    child: const Text('Xem chi tiết'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
