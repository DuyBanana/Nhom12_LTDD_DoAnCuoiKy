import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/book_model.dart';
import '../models/user_model.dart';
import 'database_repository.dart';

class BookRepository extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<BookModel> books = [];
  final List<String> _viewedBookIds = [];

  BookRepository() {
    fetchBooks();
  }

  Future<void> fetchBooks() async {
    final localBooks = await DatabaseRepository.instance.getLocalBooks();
    if (localBooks.isNotEmpty) {
      books = localBooks;
      notifyListeners();
    }

    try {
      final data = await _supabase
          .from('books')
          .select('*, users(*)')
          .order('created_at', ascending: false);

      books = (data as List).map((json) {
        final ownerJson = json['users'] as Map<String, dynamic>?;
        final owner = ownerJson != null
            ? UserModel.fromJson(ownerJson)
            : const UserModel(
                id: 'unknown',
                name: 'Unknown',
                email: '',
                school: '',
                area: '',
                avatarColor: Colors.grey,
                rating: 0,
                distance: '',
              );
        return BookModel.fromJson(json as Map<String, dynamic>, owner);
      }).toList();

      await DatabaseRepository.instance.saveBooks(books);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching books: $e');
    }
  }

  Future<void> addBook(BookModel book) async {
    books = [book, ...books.where((item) => item.id != book.id)];
    await DatabaseRepository.instance.saveUploadedBook(book);
    notifyListeners();
  }

  void recordBookView(BookModel book, {String? userId}) {
    if (book.id.isEmpty) return;

    _viewedBookIds.remove(book.id);
    _viewedBookIds.insert(0, book.id);
    if (_viewedBookIds.length > 30) {
      _viewedBookIds.removeRange(30, _viewedBookIds.length);
    }
    notifyListeners();

    if (userId != null && userId.isNotEmpty) {
      _supabase
          .from('book_view_history')
          .insert({
            'user_id': userId,
            'book_id': book.id,
            'category': book.category,
            'viewed_at': DateTime.now().toIso8601String(),
          })
          .then(
            (_) {},
            onError: (Object e) {
              debugPrint('Error saving view history: $e');
            },
          );
    }
  }

  List<BookModel> getRecommendedBooks({int limit = 10}) {
    if (books.isEmpty) return [];

    final viewed = books
        .where((book) => _viewedBookIds.contains(book.id))
        .toList();
    final categories = viewed.map((book) => book.category).toSet();
    final recommendations = books
        .where(
          (book) =>
              categories.contains(book.category) &&
              !_viewedBookIds.contains(book.id),
        )
        .toList();

    if (recommendations.isEmpty) {
      return books.take(limit).toList();
    }

    return recommendations.take(limit).toList();
  }

  List<BookModel> booksNear(LatLng location, {double radiusKm = 10}) {
    const distance = Distance();
    return books.where((book) {
      if (book.location == null) return false;
      final km = distance.as(LengthUnit.Kilometer, location, book.location!);
      return km <= radiusKm;
    }).toList();
  }
}
