import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../../reviews/widgets/book_review_dialog.dart';

class BookReviewsSection extends StatefulWidget {
  final String bookId;

  const BookReviewsSection({super.key, required this.bookId});

  @override
  State<BookReviewsSection> createState() => _BookReviewsSectionState();
}

class _BookReviewsSectionState extends State<BookReviewsSection> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _reviews = [];
  double _averageRating = 0.0;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final reviews = await context.read<ReviewRepository>().getBookReviews(widget.bookId);
      double total = 0;
      for (var r in reviews) {
        total += (r['rating'] as num).toDouble();
      }
      
      setState(() {
        _reviews = reviews;
        _averageRating = reviews.isEmpty ? 0 : total / reviews.length;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading book reviews: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showReviewDialog() async {
    final user = context.read<AuthRepository>().currentUser;
    if (user == null) return;

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => BookReviewDialog(
        reviewerId: user.id,
        bookId: widget.bookId,
      ),
    );

    if (result == true) {
      // Reload reviews
      setState(() => _isLoading = true);
      _loadReviews();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final user = context.read<AuthRepository>().currentUser;
    final hasReviewed = user != null && _reviews.any((r) => r['reviewer_id'] == user.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Đánh giá',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (user != null && !hasReviewed)
              TextButton.icon(
                onPressed: _showReviewDialog,
                icon: const Icon(Icons.edit),
                label: const Text('Viết đánh giá'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_reviews.isEmpty)
          const Text(
            'Chưa có đánh giá nào cho sách này.',
            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Text(
                    _averageRating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < _averageRating.round() ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 20,
                          );
                        }),
                      ),
                      Text(
                        '${_reviews.length} đánh giá',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ..._reviews.map((review) => _buildReviewItem(review)).toList(),
            ],
          ),
      ],
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    final user = review['users'] as Map<String, dynamic>?;
    final userName = user?['name'] ?? 'Người dùng';
    final comment = review['comment'] as String? ?? '';
    final rating = (review['rating'] as num).toDouble();
    final date = DateTime.tryParse(review['created_at'].toString()) ?? DateTime.now();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: Text(userName.substring(0, 1).toUpperCase()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '${date.day}/${date.month}/${date.year}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 14,
                    );
                  }),
                ),
                if (comment.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(comment),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}
