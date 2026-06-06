import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/custom_text_field.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../shared/enums/book_type.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/search_result_list.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.query = ''});

  final String query;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController controller = TextEditingController(
    text: widget.query,
  );
  BookType? filter;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = controller.text.toLowerCase();
    final books = context.watch<BookRepository>().books.where((book) {
      final matchText =
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);
      final matchType = filter == null || book.type == filter;
      return matchText && matchType;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CustomTextField(
            label: 'Nhập tên sách, tác giả...',
            controller: controller,
            icon: Icons.search,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SearchFilterBar(
            filter: filter,
            onChanged: (value) => setState(() => filter = value),
          ),
          const SizedBox(height: 16),
          SearchResultList(books: books),
        ],
      ),
    );
  }
}
