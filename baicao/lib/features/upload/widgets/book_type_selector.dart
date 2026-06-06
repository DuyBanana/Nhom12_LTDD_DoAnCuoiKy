import 'package:flutter/material.dart';

import '../../../shared/enums/book_type.dart';

class BookTypeSelector extends StatelessWidget {
  const BookTypeSelector({super.key, required this.type, required this.onChanged});

  final BookType type;
  final ValueChanged<BookType> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<BookType>(
      segments: const [
        ButtonSegment(value: BookType.paper, icon: Icon(Icons.local_library_outlined), label: Text('Cho mượn sách giấy')),
        ButtonSegment(value: BookType.digital, icon: Icon(Icons.picture_as_pdf_outlined), label: Text('Chia sẻ file số')),
      ],
      selected: {type},
      onSelectionChanged: (value) => onChanged(value.first),
    );
  }
}
