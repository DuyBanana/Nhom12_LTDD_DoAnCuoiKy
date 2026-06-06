import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/book_model.dart';
import '../models/borrow_model.dart';
import '../models/user_model.dart';
import 'database_repository.dart';

class BorrowRepository extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<BorrowModel> borrows = [];

  Future<void> fetchBorrows(String userId) async {
    final localBorrows = await DatabaseRepository.instance.getLocalBorrows(
      userId,
    );
    if (localBorrows.isNotEmpty) {
      borrows = localBorrows;
      notifyListeners();
    }

    try {
      final data = await _fetchBorrowRows(userId);

      borrows = data.map((json) {
        final bookJson = json['books'] as Map<String, dynamic>;

        final ownerJson = bookJson['users'] as Map<String, dynamic>?;

        final owner = ownerJson != null
            ? UserModel.fromJson(ownerJson)
            : UserModel(
                id: 'unknown',
                name: 'Unknown',
                email: '',
                school: '',
                area: '',
                avatarColor: Colors.grey,
                rating: 0.0,
                distance: '',
              );

        final book = BookModel.fromJson(bookJson, owner);

        return BorrowModel.fromJson(json, book);
      }).toList();

      await DatabaseRepository.instance.saveBorrows(userId, borrows);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching borrows: $e');
    }
  }

  Future<List<dynamic>> _fetchBorrowRows(String userId) async {
    try {
      return await _supabase
          .from('borrows')
          .select('*, books(*, users(*))')
          .or('borrower_id.eq.$userId,lender_id.eq.$userId')
          .order('created_at', ascending: false);
    } catch (_) {
      return await _supabase
          .from('borrows')
          .select('*, books(*, users(*))')
          .or('borrowerId.eq.$userId,lenderId.eq.$userId');
    }
  }

  Future<void> refreshBorrows(String userId) async {
    await fetchBorrows(userId);
  }

  BorrowModel? getBorrowById(String borrowId) {
    try {
      return borrows.firstWhere((borrow) => borrow.id == borrowId);
    } catch (_) {
      return null;
    }
  }

  List<BorrowModel> getPendingBorrows() {
    return borrows.where((borrow) {
      return borrow.status.toString().contains('pending');
    }).toList();
  }

  List<BorrowModel> getApprovedBorrows() {
    return borrows.where((borrow) {
      return borrow.status.toString().contains('approved');
    }).toList();
  }

  Future<void> removeBorrow(String borrowId) async {
    try {
      await _supabase.from('borrows').delete().eq('id', borrowId);

      borrows.removeWhere((borrow) => borrow.id == borrowId);

      notifyListeners();
    } catch (e) {
      debugPrint('Error removing borrow: $e');
    }
  }

  Future<void> updateBorrowStatus(String borrowId, String newStatus) async {
    try {
      await _supabase
          .from('borrows')
          .update({'status': newStatus})
          .eq('id', borrowId);

      final index = borrows.indexWhere((b) => b.id == borrowId);

      if (index != -1) {
        // Update local copy
        debugPrint('Updated borrow $borrowId to status $newStatus');
        final userId = borrows[index].borrowerId.isNotEmpty
            ? borrows[index].borrowerId
            : borrows[index].lenderId;
        await fetchBorrows(userId);
      }
    } catch (e) {
      debugPrint('Error updating borrow status: $e');
    }
  }

  Future<void> approveBorrow(String borrowId) async {
    await updateBorrowStatus(borrowId, 'approved');
  }

  Future<void> rejectBorrow(String borrowId) async {
    await updateBorrowStatus(borrowId, 'rejected');
  }

  Future<void> confirmQRBorrow(String borrowId) async {
    try {
      await _supabase
          .from('borrows')
          .update({'qr_confirmed': true, 'status': 'borrowing'})
          .eq('id', borrowId);

      final index = borrows.indexWhere((b) => b.id == borrowId);

      if (index != -1) {
        debugPrint('QR confirmed for borrow $borrowId');
        final userId = borrows[index].borrowerId.isNotEmpty
            ? borrows[index].borrowerId
            : borrows[index].lenderId;
        await fetchBorrows(userId);
      }
    } catch (e) {
      debugPrint('Error confirming QR: $e');
    }
  }
  Future<BorrowModel?> createBorrowRequest({
    required String bookId,
    required String borrowerId,
    required String lenderId,
  }) async {
    try {
      dynamic response;
      try {
        response = await _supabase.from('borrows').insert({
          'book_id': bookId,
          'borrower_id': borrowerId,
          'lender_id': lenderId,
          'status': 'pending',
          'days_left': 7,
        }).select('*, books(*, users(*))').single();
      } catch (_) {
        // Fallback for camelCase schema
        response = await _supabase.from('borrows').insert({
          'bookId': bookId,
          'borrowerId': borrowerId,
          'lenderId': lenderId,
          'status': 'pending',
          'daysLeft': 7,
        }).select('*, books(*, users(*))').single();
      }
      
      final bookJson = response['books'] as Map<String, dynamic>;
      final ownerJson = bookJson['users'] as Map<String, dynamic>?;
      final owner = ownerJson != null
          ? UserModel.fromJson(ownerJson)
          : UserModel(
              id: 'unknown',
              name: 'Unknown',
              email: '',
              school: '',
              area: '',
              avatarColor: Colors.grey,
              rating: 0.0,
              distance: '',
            );
      final book = BookModel.fromJson(bookJson, owner);
      final newBorrow = BorrowModel.fromJson(response, book);
      
      borrows.insert(0, newBorrow);
      notifyListeners();
      return newBorrow;
    } on PostgrestException catch (e) {
      debugPrint('Supabase Error: ${e.message}');
      throw e.message;
    } catch (e) {
      debugPrint('Error creating borrow request: $e');
      throw e.toString();
    }
  }

  BorrowModel? fetchBorrowForBook({
    required String bookId,
    required String borrowerId,
    required String lenderId,
  }) {
    try {
      return borrows.firstWhere(
        (b) => b.book.id == bookId && 
               ((b.borrowerId == borrowerId && b.lenderId == lenderId) || 
                (b.borrowerId == lenderId && b.lenderId == borrowerId)),
      );
    } catch (_) {
      return null;
    }
  }
}
