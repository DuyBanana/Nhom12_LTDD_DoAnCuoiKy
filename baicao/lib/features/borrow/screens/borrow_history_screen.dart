import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../data/repositories/borrow_repository.dart';
import '../../../shared/enums/borrow_status.dart';
import '../widgets/borrow_card.dart';

class BorrowHistoryScreen extends StatelessWidget {
  const BorrowHistoryScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final historyStatuses = {
      BorrowStatus.approved,
      BorrowStatus.borrowing,
      BorrowStatus.returned,
      BorrowStatus.overdue,
    };
    final borrows = context
        .watch<BorrowRepository>()
        .borrows
        .where((borrow) => borrow.borrowerId == userId && historyStatuses.contains(borrow.status))
        .toList();

    if (borrows.isEmpty) {
      return const EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'Chưa mượn sách',
        message: 'Các sách bạn đã mượn hoặc đang mượn sẽ hiển thị tại đây.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<BorrowRepository>().fetchBorrows(userId),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: borrows.length,
        itemBuilder: (context, index) => BorrowCard(borrow: borrows[index]),
      ),
    );
  }
}
