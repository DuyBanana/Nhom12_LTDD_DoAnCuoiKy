import 'package:flutter/material.dart';

import '../../../shared/enums/borrow_status.dart';

class BorrowStepper extends StatelessWidget {
  const BorrowStepper({super.key, required this.status});

  final BorrowStatus status;

  @override
  Widget build(BuildContext context) {
    final active = switch (status) {
      BorrowStatus.pending => 0,
      BorrowStatus.approved || BorrowStatus.borrowing || BorrowStatus.overdue => 1,
      BorrowStatus.returned => 2,
      BorrowStatus.rejected => 0,
    };
    final steps = ['Chờ duyệt', 'Đang mượn', 'Đã trả'];
    return Row(
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: i <= active ? Theme.of(context).colorScheme.primary : const Color(0xFFE2E8F0),
                  child: Icon(Icons.check, size: 14, color: i <= active ? Colors.white : Colors.transparent),
                ),
                const SizedBox(height: 6),
                Text(steps[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
          if (i < steps.length - 1)
            Expanded(
              child: Container(height: 2, color: i < active ? Theme.of(context).colorScheme.primary : const Color(0xFFE2E8F0)),
            ),
        ],
      ],
    );
  }
}
