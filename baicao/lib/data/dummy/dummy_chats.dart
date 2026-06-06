import 'package:flutter/material.dart';
import '../../shared/enums/book_type.dart';
import '../models/book_model.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

final _u = UserModel(id: 'u1', name: 'John Doe', email: '', school: '', area: '', avatarColor: Colors.blue, rating: 5.0, distance: '1km');
final _b1 = BookModel(id: 'b1', title: 'Book 1', author: 'Author 1', category: 'Cat 1', type: BookType.paper, owner: _u, coverColor: Colors.blue, description: '');
final _b2 = BookModel(id: 'b2', title: 'Book 2', author: 'Author 2', category: 'Cat 2', type: BookType.digital, owner: _u, coverColor: Colors.red, description: '');

final dummyChats = [
  ChatModel(
    id: 'c1',
    partner: _u,
    book: _b1,
    hasUnread: true,
    messages: const [
      MessageModel(id: 'm1', text: 'Sách này còn cho mượn không?', isMe: true, time: '09:00'),
      MessageModel(id: 'm2', text: 'Còn nhé, bạn muốn mượn mấy ngày?', isMe: false, time: '09:02'),
    ],
  ),
  ChatModel(
    id: 'c2',
    partner: _u,
    book: _b2,
    messages: const [
      MessageModel(id: 'm3', text: 'Mình có thể hẹn nhận ở thư viện không?', isMe: true, time: '10:15'),
    ],
  ),
];

