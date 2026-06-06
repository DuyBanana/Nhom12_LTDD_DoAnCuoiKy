import 'package:flutter/material.dart';

import '../../search/screens/search_screen.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Sách giấy',
      'Tài liệu số',
      'Giáo trình',
      'Tiểu thuyết',
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => ActionChip(
          label: Text(categories[index]),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SearchScreen(query: categories[index]),
            ),
          ),
        ),
      ),
    );
  }
}
