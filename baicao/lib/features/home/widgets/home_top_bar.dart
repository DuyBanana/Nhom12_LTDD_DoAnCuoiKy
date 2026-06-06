import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/user_avatar.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../notifications/screens/notification_screen.dart';
import '../../search/screens/search_screen.dart';

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().currentUser ??
        const UserModel(
          id: '',
          name: '?',
          email: '',
          school: '',
          area: '',
          avatarColor: Colors.teal,
          rating: 0,
          distance: '',
        );

    return Row(
      children: [
        UserAvatar(user: user),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Color(0xFF64748B)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tìm sách, tác giả, tài liệu...',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        StreamBuilder<List<dynamic>>(
          stream: context.read<NotificationRepository>().watchNotifications(user.id),
          builder: (context, snapshot) {
            int unreadCount = 0;
            if (snapshot.hasData) {
               unreadCount = snapshot.data!.where((n) => n['is_read'] == false).length;
            }
            return IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              ),
              icon: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text(unreadCount > 99 ? '99+' : unreadCount.toString()),
                child: const Icon(Icons.notifications_none_rounded),
              ),
            );
          }
        ),
      ],
    );
  }
}
