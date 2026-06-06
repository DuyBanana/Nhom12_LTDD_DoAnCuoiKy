import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/chat_model.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../chat/screens/chat_screen.dart';

class NotificationItem extends StatelessWidget {
  const NotificationItem({super.key, required this.notification});

  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    return ListTile(
      onTap: () {
        if (isUnread) {
          context.read<NotificationRepository>().markAsRead(notification.id);
        }
        
        final relatedId = notification.relatedId;
        if (relatedId != null && relatedId.isNotEmpty) {
          try {
            final book = context.read<BookRepository>().books.firstWhere((b) => b.id == relatedId);
            
            // Tìm kiếm cuộc trò chuyện có liên quan đến cuốn sách này
            final chats = context.read<ChatRepository>().chats;
            ChatModel? targetChat;
            try {
              targetChat = chats.firstWhere((c) => c.book.id == relatedId);
            } catch (_) {
              targetChat = null;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  book: book,
                  chat: targetChat,
                ),
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Không tìm thấy thông tin sách này!')),
            );
          }
        }
      },
      tileColor: isUnread ? const Color(0xFFF0F9FF) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isUnread ? const BorderSide(color: Colors.blue, width: 1) : BorderSide.none,
      ),
      leading: Stack(
        children: [
          CircleAvatar(
            backgroundColor: isUnread ? Colors.blue.withOpacity(0.2) : Colors.grey[100],
            child: Icon(
              isUnread ? Icons.notifications_active : Icons.notifications_none,
              color: isUnread ? Colors.blue : Colors.grey,
            ),
          ),
          if (isUnread)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        '${notification.body}\n${_formatTime(notification.time)}',
        style: TextStyle(
          color: isUnread ? Colors.black87 : Colors.black54,
          height: 1.4,
        ),
      ),
    );
  }

  String _formatTime(String isoTime) {
    try {
      final date = DateTime.parse(isoTime);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inDays > 0) return '${diff.inDays} ngày trước';
      if (diff.inHours > 0) return '${diff.inHours} giờ trước';
      if (diff.inMinutes > 0) return '${diff.inMinutes} phút trước';
      return 'Vừa xong';
    } catch (_) {
      return isoTime;
    }
  }
}
