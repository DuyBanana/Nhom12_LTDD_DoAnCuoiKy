import 'book_model.dart';
import 'message_model.dart';
import 'user_model.dart';

class ChatModel {
  const ChatModel({
    required this.id,
    required this.partner,
    required this.book,
    required this.messages,
    this.hasUnread = false,
  });

  final String id;
  final UserModel partner;
  final BookModel book;
  final List<MessageModel> messages;
  final bool hasUnread;
}
