import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/borrow_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../borrow/screens/borrow_history_screen.dart';
import '../widgets/chat_list_item.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  String? _loadedUserId;

  void _loadUserData(String userId) {
    if (userId.isEmpty || _loadedUserId == userId) return;
    _loadedUserId = userId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ChatRepository>().fetchChats(userId);
      context.read<BorrowRepository>().fetchBorrows(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthRepository>().currentUser?.id ?? '';
    _loadUserData(userId);
    final chats = context.watch<ChatRepository>().chats;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tin nhắn & mượn sách'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tin nhắn'),
              Tab(text: 'Lịch sử mượn'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            if (chats.isEmpty)
              const EmptyState(
                icon: Icons.chat_bubble_outline,
                title: 'Chưa có tin nhắn',
                message: 'Các cuộc trao đổi về sách sẽ xuất hiện tại đây.',
              )
            else
              RefreshIndicator(
                onRefresh: () => context.read<ChatRepository>().fetchChats(userId),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: chats.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => ChatListItem(chat: chats[index]),
                ),
              ),
            BorrowHistoryScreen(userId: userId),
          ],
        ),
      ),
    );
  }
}
