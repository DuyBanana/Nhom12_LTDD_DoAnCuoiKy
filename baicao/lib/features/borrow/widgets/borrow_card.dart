import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../data/models/borrow_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../../shared/enums/borrow_status.dart';
import '../../books/widgets/book_hero_image.dart';
import '../../qr_scanner/screens/qr_generator_screen.dart';
import '../../qr_scanner/screens/qr_scanner_screen.dart';
import 'borrow_stepper.dart';

class BorrowCard extends StatelessWidget {
  const BorrowCard({super.key, required this.borrow});

  final BorrowModel borrow;

  @override
  Widget build(BuildContext context) {
    final subtitle = borrow.status == BorrowStatus.borrowing
        ? '${borrow.status.label} • còn ${borrow.daysLeft} ngày'
        : borrow.status.label;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(width: 54, height: 64, child: BookHeroImage(book: borrow.book)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(borrow.book.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (borrow.status == BorrowStatus.pending || borrow.status == BorrowStatus.borrowing) ...[
                IconButton(
                  icon: const Icon(Icons.qr_code),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => QrGeneratorScreen(data: borrow.id)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const QrScannerScreen()),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          BorrowStepper(status: borrow.status),
          if (borrow.status == BorrowStatus.borrowing || borrow.status == BorrowStatus.returned) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _showReviewDialog(context),
                icon: const Icon(Icons.star_border),
                label: const Text('Đánh giá'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showReviewDialog(BuildContext context) async {
    final controller = TextEditingController();
    var rating = 5.0;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Đánh giá giao dịch'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Slider(
                    value: rating,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: rating.toStringAsFixed(0),
                    onChanged: (value) => setState(() => rating = value),
                  ),
                  TextField(
                    controller: controller,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Nhận xét'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: () async {
                    final userId = context.read<AuthRepository>().currentUser?.id;
                    if (userId == null) return;
                    final targetId = userId == borrow.borrowerId ? borrow.lenderId : borrow.borrowerId;
                    await context.read<ReviewRepository>().submitUserReview(
                          reviewerId: userId,
                          targetUserId: targetId,
                          borrowId: borrow.id,
                          rating: rating,
                          comment: controller.text.trim(),
                        );
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    if (context.mounted) showAppMessage(context, 'Đã gửi đánh giá');
                  },
                  child: const Text('Gửi'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
  }
}
