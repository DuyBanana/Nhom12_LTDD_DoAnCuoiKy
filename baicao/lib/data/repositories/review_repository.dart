import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewRepository extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  Future<void> submitUserReview({
    required String reviewerId,
    required String targetUserId,
    required String borrowId,
    required double rating,
    required String comment,
  }) async {
    await _supabase.from('reviews').insert({
      'reviewerId': reviewerId,
      'targetId': targetUserId,
      'rating': rating,
      'comment': comment,
    });

    notifyListeners();
  }

  Future<void> submitBookReview({
    required String reviewerId,
    required String bookId,
    required double rating,
    required String comment,
  }) async {
    await _supabase.from('reviews').insert({
      'reviewerId': reviewerId,
      'targetId': bookId,
      'rating': rating,
      'comment': comment,
    });

    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> getBookReviews(String bookId) async {
    final response = await _supabase
        .from('reviews')
        .select('*, users(*)')
        .eq('targetId', bookId);
    
    return List<Map<String, dynamic>>.from(response);
  }
}
