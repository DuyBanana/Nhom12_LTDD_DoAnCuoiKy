import 'package:flutter/material.dart';

import '../../../core/widgets/user_avatar.dart';
import '../../../data/models/chat_model.dart';
import '../screens/chat_screen.dart';

class ChatListItem extends StatelessWidget {
  const ChatListItem({super.key, required this.chat});

  final ChatModel chat;

  @override
  Widget build(BuildContext context) {
    final lastMessage = chat.messages.isEmpty ? null : chat.messages.last;
    final subtitle = lastMessage == null
        ? 'Đang trao đổi: ${chat.book.title}'
        : '${lastMessage.text} • ${lastMessage.time}';

    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: UserAvatar(user: chat.partner),
      title: Text(
        chat.partner.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: chat.hasUnread
          ? const CircleAvatar(radius: 6, backgroundColor: Colors.green)
          : const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(book: chat.book, chat: chat),
        ),
      ),
    );
  }
}
