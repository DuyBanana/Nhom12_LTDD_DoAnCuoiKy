import 'package:flutter/material.dart';

import '../../../data/models/borrow_model.dart';
import '../../../shared/enums/borrow_status.dart';

class BorrowStatusAction extends StatelessWidget {
  const BorrowStatusAction({
    super.key,
    this.borrow,
    required this.isLender,
    required this.onAction,
  });

  final BorrowModel? borrow;
  final bool isLender;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    String label = 'Yêu cầu mượn';
    bool isEnabled = true;

    if (borrow != null) {
      switch (borrow!.status) {
        case BorrowStatus.pending:
          label = isLender ? 'Chấp nhận cho mượn' : 'Đang chờ duyệt...';
          isEnabled = isLender;
          break;
        case BorrowStatus.approved:
          label = isLender ? 'Mở QR giao sách' : 'Quét QR nhận sách';
          isEnabled = true;
          break;
        case BorrowStatus.borrowing:
          label = isLender ? 'Quét QR nhận lại sách' : 'Mở QR trả sách';
          isEnabled = true;
          break;
        case BorrowStatus.returned:
          label = 'Đã hoàn tất (Đánh giá)';
          isEnabled = true;
          break;
        case BorrowStatus.rejected:
          label = 'Đã từ chối';
          isEnabled = false;
          break;
        case BorrowStatus.overdue:
          label = isLender ? 'Báo cáo chưa trả sách' : 'Đã quá hạn trả';
          isEnabled = isLender;
          break;
      }
    } else {
      label = isLender ? 'Không có giao dịch' : 'Yêu cầu mượn sách';
      isEnabled = !isLender;
    }

    return FilledButton(
      onPressed: isEnabled ? onAction : null,
      child: Text(label),
    );
  }
}
