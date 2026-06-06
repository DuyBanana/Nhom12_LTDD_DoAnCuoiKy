import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../data/repositories/review_repository.dart';

class BookReviewDialog extends StatefulWidget {
  final String reviewerId;
  final String bookId;

  const BookReviewDialog({
    super.key,
    required this.reviewerId,
    required this.bookId,
  });

  @override
  State<BookReviewDialog> createState() => _BookReviewDialogState();
}

class _BookReviewDialogState extends State<BookReviewDialog> {
  double _rating = 5.0;
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      showAppMessage(context, 'Vui lòng chọn số sao');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await context.read<ReviewRepository>().submitBookReview(
        reviewerId: widget.reviewerId,
        bookId: widget.bookId,
        rating: _rating,
        comment: _commentController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context, true); // Return true to indicate success
        showAppMessage(context, 'Cảm ơn bạn đã đánh giá sách!');
      }
    } catch (e) {
      if (mounted) {
        showAppMessage(context, 'Lỗi gửi đánh giá: $e');
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Đánh giá sách', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Bạn thấy cuốn sách này thế nào?'),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () => setState(() => _rating = index + 1.0),
                icon: Icon(
                  index < _rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 32,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Nhận xét của bạn (không bắt buộc)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Gửi đánh giá'),
        ),
      ],
    );
  }
}
