import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/notification_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/notification_repository.dart';
import '../widgets/notification_item.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthRepository>().currentUser?.id;
      if (userId != null) {
        context.read<NotificationRepository>().fetchNotifications(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthRepository>().currentUser?.id;
    final repository = context.watch<NotificationRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text('Thông báo')),
      body: userId == null
          ? const Center(child: Text('Vui lòng đăng nhập'))
          : StreamBuilder<List<dynamic>>(
              stream: context.read<NotificationRepository>().watchNotifications(
                userId,
              ),
              builder: (context, snapshot) {
                final items = snapshot.hasData
                    ? snapshot.data!
                          .map(
                            (json) => NotificationModel.fromJson(
                              json as Map<String, dynamic>,
                            ),
                          )
                          .toList()
                    : repository.notifications;

                if (items.isEmpty) {
                  return const Center(child: Text('Chưa có thông báo'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      NotificationItem(notification: items[index]),
                );
              },
            ),
    );
  }
}
