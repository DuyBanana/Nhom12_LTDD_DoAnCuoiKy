import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../shared/enums/book_type.dart';
import '../models/book_model.dart';
import '../models/borrow_model.dart';
import '../models/user_model.dart';

class DatabaseRepository {
  DatabaseRepository._();

  static final instance = DatabaseRepository._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'book_share.db');
    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createTables(db);
      },
    );
    return _database!;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS uploaded_books(
        id TEXT PRIMARY KEY,
        title TEXT,
        author TEXT,
        type TEXT,
        local_image_path TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS download_history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id TEXT,
        title TEXT,
        file_url TEXT,
        action TEXT,
        created_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS local_books(
        id TEXT PRIMARY KEY,
        title TEXT,
        author TEXT,
        category TEXT,
        type TEXT,
        description TEXT,
        local_image_path TEXT,
        file_url TEXT,
        latitude REAL,
        longitude REAL,
        rating REAL,
        status TEXT,
        owner_id TEXT,
        owner_name TEXT,
        owner_email TEXT,
        owner_school TEXT,
        owner_area TEXT,
        owner_avatar_color INTEGER,
        owner_rating REAL,
        owner_distance TEXT,
        owner_points INTEGER,
        updated_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS local_borrows(
        id TEXT PRIMARY KEY,
        book_id TEXT,
        status TEXT,
        days_left INTEGER,
        borrower_id TEXT,
        lender_id TEXT,
        qr_confirmed INTEGER,
        user_scope_id TEXT,
        updated_at TEXT
      )
    ''');
  }

  Future<void> saveBooks(List<BookModel> books) async {
    final db = await database;
    final batch = db.batch();

    for (final book in books) {
      batch.insert(
        'local_books',
        _bookToLocalRow(book),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> saveBook(BookModel book) async {
    final db = await database;
    await db.insert(
      'local_books',
      _bookToLocalRow(book),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<BookModel>> getLocalBooks() async {
    final db = await database;
    final rows = await db.query('local_books', orderBy: 'updated_at DESC');
    return rows.map(_bookFromLocalRow).toList();
  }

  Future<void> saveBorrows(String userId, List<BorrowModel> borrows) async {
    final db = await database;
    final batch = db.batch();

    batch.delete(
      'local_borrows',
      where: 'user_scope_id = ?',
      whereArgs: [userId],
    );
    for (final borrow in borrows) {
      batch.insert('local_borrows', {
        'id': borrow.id,
        'book_id': borrow.book.id,
        'status': borrow.status.name,
        'days_left': borrow.daysLeft,
        'borrower_id': borrow.borrowerId,
        'lender_id': borrow.lenderId,
        'qr_confirmed': borrow.qrConfirmed ? 1 : 0,
        'user_scope_id': userId,
        'updated_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      batch.insert(
        'local_books',
        _bookToLocalRow(borrow.book),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<BorrowModel>> getLocalBorrows(String userId) async {
    final db = await database;
    final rows = await db.query(
      'local_borrows',
      where: 'user_scope_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC',
    );

    final items = <BorrowModel>[];
    for (final row in rows) {
      final bookId = (row['book_id'] ?? '').toString();
      final bookRows = await db.query(
        'local_books',
        where: 'id = ?',
        whereArgs: [bookId],
        limit: 1,
      );
      if (bookRows.isEmpty) continue;
      items.add(
        BorrowModel.fromJson({
          ...row,
          'qr_confirmed': row['qr_confirmed'] == 1,
        }, _bookFromLocalRow(bookRows.first)),
      );
    }
    return items;
  }

  Future<void> saveUploadedBook(BookModel book) async {
    final db = await database;
    await db.insert('uploaded_books', {
      'id': book.id,
      'title': book.title,
      'author': book.author,
      'type': book.type.name,
      'local_image_path': book.localImagePath,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await saveBook(book);
  }

  Future<void> saveDownloadHistory({
    required String bookId,
    required String title,
    required String fileUrl,
    required String action,
  }) async {
    final db = await database;
    await db.insert('download_history', {
      'book_id': bookId,
      'title': title,
      'file_url': fileUrl,
      'action': action,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getDownloadHistory() async {
    final db = await database;
    return db.query('download_history', orderBy: 'created_at DESC');
  }

  Map<String, dynamic> _bookToLocalRow(BookModel book) {
    return {
      'id': book.id,
      'title': book.title,
      'author': book.author,
      'category': book.category,
      'type': book.type.name,
      'description': book.description,
      'local_image_path': book.localImagePath,
      'file_url': book.fileUrl,
      'latitude': book.location?.latitude,
      'longitude': book.location?.longitude,
      'rating': book.rating,
      'status': book.status,
      'owner_id': book.owner.id,
      'owner_name': book.owner.name,
      'owner_email': book.owner.email,
      'owner_school': book.owner.school,
      'owner_area': book.owner.area,
      'owner_avatar_color': book.owner.avatarColor.toARGB32(),
      'owner_rating': book.owner.rating,
      'owner_distance': book.owner.distance,
      'owner_points': book.owner.communityPoints,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  BookModel _bookFromLocalRow(Map<String, dynamic> row) {
    final owner = UserModel(
      id: (row['owner_id'] ?? 'unknown').toString(),
      name: (row['owner_name'] ?? 'Unknown').toString(),
      email: (row['owner_email'] ?? '').toString(),
      school: (row['owner_school'] ?? '').toString(),
      area: (row['owner_area'] ?? '').toString(),
      avatarColor: Color(
        (row['owner_avatar_color'] as int?) ?? Colors.grey.toARGB32(),
      ),
      rating: ((row['owner_rating'] as num?) ?? 0).toDouble(),
      distance: (row['owner_distance'] ?? '').toString(),
      communityPoints: ((row['owner_points'] as num?) ?? 0).toInt(),
    );

    return BookModel.fromJson({
      'id': row['id'],
      'title': row['title'],
      'author': row['author'],
      'category': row['category'],
      'type': row['type'] ?? BookType.paper.name,
      'description': row['description'],
      'localImagePath': row['local_image_path'],
      'file_url': row['file_url'],
      'latitude': row['latitude'],
      'longitude': row['longitude'],
      'rating': row['rating'],
      'status': row['status'],
    }, owner);
  }
}
