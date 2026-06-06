import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/book_repository.dart';
import '../widgets/banner_slider.dart';
import '../widgets/category_chips.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/horizontal_book_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<BookRepository>();
    final books = repository.books;
    final recommendedBooks = repository.getRecommendedBooks();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const HomeTopBar(),
            const SizedBox(height: 18),
            const BannerSlider(),
            const SizedBox(height: 18),
            const CategoryChips(),
            const SizedBox(height: 22),
            HorizontalBookList(title: 'Sách quanh đây', books: books),
            const SizedBox(height: 22),
            HorizontalBookList(title: 'Gợi ý cho bạn', books: recommendedBooks),
            const SizedBox(height: 22),
            HorizontalBookList(
              title: 'Tài liệu mới đăng',
              books: books.reversed.toList(),
            ),
          ],
        ),
      ),
    );
  }
}
