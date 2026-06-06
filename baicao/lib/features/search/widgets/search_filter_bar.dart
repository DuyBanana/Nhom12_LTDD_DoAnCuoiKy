import 'package:flutter/material.dart';

import '../../../shared/enums/book_type.dart';

class SearchFilterBar extends StatelessWidget {
  const SearchFilterBar({super.key, required this.filter, required this.onChanged});

  final BookType? filter;
  final ValueChanged<BookType?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(label: const Text('Tất cả'), selected: filter == null, onSelected: (_) => onChanged(null)),
        ChoiceChip(label: const Text('Sách giấy'), selected: filter == BookType.paper, onSelected: (_) => onChanged(BookType.paper)),
        ChoiceChip(label: const Text('PDF'), selected: filter == BookType.digital, onSelected: (_) => onChanged(BookType.digital)),
      ],
    );
  }
}
