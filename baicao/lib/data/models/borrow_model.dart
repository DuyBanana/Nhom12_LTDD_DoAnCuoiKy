import '../../shared/enums/borrow_status.dart';
import 'book_model.dart';

class BorrowModel {
  const BorrowModel({
    required this.id,
    required this.book,
    required this.status,
    required this.daysLeft,
    required this.borrowerId,
    required this.lenderId,
    this.qrConfirmed = false,
  });

  final String id;
  final BookModel book;
  final BorrowStatus status;
  final int daysLeft;
  final String borrowerId;
  final String lenderId;
  final bool qrConfirmed;

  factory BorrowModel.fromJson(Map<String, dynamic> json, BookModel book) {
    return BorrowModel(
      id: json['id'] ?? '',
      book: book,
      status: BorrowStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => BorrowStatus.pending,
      ),
      daysLeft: json['days_left'] ?? json['daysLeft'] ?? 0,
      borrowerId: json['borrower_id'] ?? json['borrowerId'] ?? '',
      lenderId: json['lender_id'] ?? json['lenderId'] ?? '',
      qrConfirmed: json['qr_confirmed'] ?? json['qrConfirmed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': book.id,
      'status': status.name,
      'days_left': daysLeft,
      'borrower_id': borrowerId,
      'lender_id': lenderId,
      'qr_confirmed': qrConfirmed,
    };
  }
}
