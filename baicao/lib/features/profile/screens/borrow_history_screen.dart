import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/borrow_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/borrow_repository.dart';
import '../../../shared/enums/borrow_status.dart';
import '../../books/widgets/book_hero_image.dart';

class BorrowHistoryScreen extends StatelessWidget {
  const BorrowHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthRepository>().currentUser?.id;
    final borrows = context.watch<BorrowRepository>().borrows;

    final borrowedList = currentUserId != null
        ? borrows.where((b) => b.borrowerId == currentUserId).toList()
        : <BorrowModel>[];

    final sharedList = currentUserId != null
        ? borrows.where((b) => b.lenderId == currentUserId).toList()
        : <BorrowModel>[];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lịch sử giao dịch'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Sách đã mượn'),
              Tab(text: 'Sách cho mượn'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(borrowedList),
            _buildList(sharedList),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<BorrowModel> items) {
    if (items.isEmpty) {
      return const Center(child: Text('Chưa có giao dịch nào.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  height: 80,
                  child: BookHeroImage(book: item.book),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.book.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Tác giả: ${item.book.author}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 8),
                      _buildStatusBadge(item.status),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(BorrowStatus status) {
    Color color;
    String text;

    switch (status) {
      case BorrowStatus.pending:
        color = Colors.orange;
        text = 'Chờ duyệt';
        break;
      case BorrowStatus.approved:
        color = Colors.blue;
        text = 'Đã duyệt';
        break;
      case BorrowStatus.borrowing:
        color = Colors.purple;
        text = 'Đang mượn';
        break;
      case BorrowStatus.returned:
        color = Colors.green;
        text = 'Đã trả';
        break;
      case BorrowStatus.rejected:
        color = Colors.red;
        text = 'Đã từ chối';
        break;
      case BorrowStatus.overdue:
        color = Colors.deepOrange;
        text = 'Quá hạn';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
