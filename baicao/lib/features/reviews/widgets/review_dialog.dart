import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/helpers.dart';
import '../../../data/repositories/review_repository.dart';

class ReviewDialog extends StatefulWidget {
  final String reviewerId;
  final String targetUserId;
  final String borrowId;

  const ReviewDialog({
    super.key,
    required this.reviewerId,
    required this.targetUserId,
    required this.borrowId,
  });

  @override
  State<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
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
      await context.read<ReviewRepository>().submitUserReview(
        reviewerId: widget.reviewerId,
        targetUserId: widget.targetUserId,
        borrowId: widget.borrowId,
        rating: _rating,
        comment: _commentController.text.trim(),
      );
      
      if (mounted) {
        Navigator.pop(context);
        showAppMessage(context, 'Cảm ơn bạn đã đánh giá!');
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
      title: const Text('Đánh giá giao dịch', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Trải nghiệm mượn/cho mượn sách của bạn như thế nào?'),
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
              hintText: 'Nhận xét (không bắt buộc)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Để sau'),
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
