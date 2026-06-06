import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/book_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../shared/enums/book_type.dart';
import '../widgets/book_action_bar.dart';
import '../widgets/book_hero_image.dart';
import '../widgets/book_reviews_section.dart';
import '../widgets/owner_card.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key, required this.book});

  final BookModel book;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  bool saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthRepository>().currentUser?.id;
      context.read<BookRepository>().recordBookView(widget.book, userId: userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sách'),
        actions: [
          IconButton(
            onPressed: () => setState(() => saved = !saved),
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          SizedBox(height: 260, child: BookHeroImage(book: book)),
          const SizedBox(height: 18),
          Text(book.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text('Tác giả: ${book.author}', style: const TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [Chip(label: Text(book.category)), Chip(label: Text(book.type.label))]),
          const SizedBox(height: 14),
          Text(book.description, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 18),
          OwnerCard(owner: book.owner),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          BookReviewsSection(bookId: book.id),
        ],
      ),
      bottomNavigationBar: BookActionBar(book: book),
    );
  }
}
