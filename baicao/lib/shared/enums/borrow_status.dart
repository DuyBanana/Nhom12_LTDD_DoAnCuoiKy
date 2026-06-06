enum BorrowStatus { pending, approved, borrowing, returned, overdue, rejected }

extension BorrowStatusLabel on BorrowStatus {
  String get label {
    return switch (this) {
      BorrowStatus.pending => 'Chờ duyệt',
      BorrowStatus.approved => 'Đã duyệt',
      BorrowStatus.borrowing => 'Đang mượn',
      BorrowStatus.returned => 'Đã trả',
      BorrowStatus.overdue => 'Quá hạn',
      BorrowStatus.rejected => 'Từ chối',
    };
  }
}
