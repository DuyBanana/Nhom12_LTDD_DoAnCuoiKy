enum BookType { paper, digital }

extension BookTypeLabel on BookType {
  String get label => this == BookType.paper ? 'Sách giấy' : 'Tài liệu số';
}
