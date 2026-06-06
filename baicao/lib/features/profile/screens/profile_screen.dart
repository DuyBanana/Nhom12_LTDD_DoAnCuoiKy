import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/route_names.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/book_repository.dart';
import '../../../data/repositories/borrow_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../shared/enums/borrow_status.dart';
import '../../notifications/screens/notification_screen.dart';
import '../widgets/my_library_section.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/profile_stats.dart';
import 'borrow_history_screen.dart';
import 'community_policy_screen.dart';
import 'edit_profile_screen.dart';
import 'manage_area_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _loadedUserId;

  void _loadUserData(String userId) {
    if (userId.isEmpty || _loadedUserId == userId) return;
    _loadedUserId = userId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BookRepository>().fetchBooks();
      context.read<BorrowRepository>().fetchBorrows(userId);
      context.read<ChatRepository>().fetchChats(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().currentUser ??
        const UserModel(
          id: '',
          name: 'Khách',
          email: '',
          school: '',
          area: '',
          avatarColor: Colors.grey,
          rating: 0.0,
          distance: '',
        );
    _loadUserData(user.id);

    final books = context.watch<BookRepository>().books;
    final borrows = context.watch<BorrowRepository>().borrows;
    final myBooks = books.where((book) => book.owner.id == user.id).toList();
    final countedStatuses = {
      BorrowStatus.approved,
      BorrowStatus.borrowing,
      BorrowStatus.returned,
      BorrowStatus.overdue,
    };
    final borrowedCount = borrows
        .where((borrow) => borrow.borrowerId == user.id && countedStatuses.contains(borrow.status))
        .length;
    final sharedCount = borrows
        .where((borrow) => borrow.lenderId == user.id && countedStatuses.contains(borrow.status))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfileHeader(user: user),
          const SizedBox(height: 14),
          ProfileStats(
            postedCount: myBooks.length,
            borrowingCount: borrowedCount,
            sharedCount: sharedCount,
          ),
          const SizedBox(height: 18),
          MyLibrarySection(books: myBooks),
          ProfileMenuItem(
            icon: Icons.history_outlined,
            title: 'Lịch sử giao dịch',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BorrowHistoryScreen()),
            ),
          ),
          ProfileMenuItem(
            icon: Icons.location_on_outlined,
            title: 'Quản lý khu vực',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageAreaScreen()),
            ),
          ),
          ProfileMenuItem(
            icon: Icons.notifications_outlined,
            title: 'Cài đặt thông báo',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            ),
          ),
          ProfileMenuItem(
            icon: Icons.policy_outlined,
            title: 'Chính sách cộng đồng',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CommunityPolicyScreen()),
            ),
          ),
          ProfileMenuItem(
            icon: Icons.logout,
            title: 'Đăng xuất',
            onTap: () {
              context.read<AuthRepository>().logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                RouteNames.login,
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
