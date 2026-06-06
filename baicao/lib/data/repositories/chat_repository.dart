import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/book_model.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class ChatRepository extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<ChatModel> chats = [];

  Future<void> fetchChats(String userId) async {
    try {
      final rows = await _fetchChatRows(userId);
      final items = <ChatModel>[];

      for (final row in rows) {
        final json = row as Map<String, dynamic>;
        final bookId = (json['book_id'] ?? '').toString();
        final partnerId = _partnerId(json, userId);
        if (bookId.isEmpty || partnerId.isEmpty) continue;

        final book = await _fetchBook(bookId);
        final partner = await _fetchUser(partnerId);
        if (book == null || partner == null) continue;

        final messages = await _fetchMessages(json['id'].toString(), userId);
        items.add(
          ChatModel(
            id: json['id'].toString(),
            partner: partner,
            book: book,
            messages: messages,
            hasUnread: messages.any((message) => !message.isMe && !message.seen),
          ),
        );
      }

      items.sort((a, b) {
        final aTime = a.messages.isEmpty ? '' : a.messages.last.time;
        final bTime = b.messages.isEmpty ? '' : b.messages.last.time;
        return bTime.compareTo(aTime);
      });

      chats = items;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching chats: $e');
    }
  }

  Future<List<dynamic>> _fetchChatRows(String userId) async {
    try {
      return await _supabase
          .from('chats')
          .select()
          .or('participant_1.eq.$userId,participant_2.eq.$userId')
          .order('created_at', ascending: false);
    } catch (_) {
      return await _supabase
          .from('chats')
          .select()
          .or('borrower_id.eq.$userId,lender_id.eq.$userId')
          .order('created_at', ascending: false);
    }
  }

  String _partnerId(Map<String, dynamic> json, String userId) {
    final participant1 = (json['participant_1'] ?? json['borrower_id'] ?? '').toString();
    final participant2 = (json['participant_2'] ?? json['lender_id'] ?? '').toString();
    return participant1 == userId ? participant2 : participant1;
  }

  Future<UserModel?> _fetchUser(String userId) async {
    final json = await _supabase.from('users').select().eq('id', userId).maybeSingle();
    return json == null ? null : UserModel.fromJson(json);
  }

  Future<BookModel?> _fetchBook(String bookId) async {
    final json = await _supabase
        .from('books')
        .select('*, users(*)')
        .eq('id', bookId)
        .maybeSingle();
    if (json == null) return null;

    final ownerJson = json['users'] as Map<String, dynamic>?;
    final owner = ownerJson == null
        ? const UserModel(
            id: 'unknown',
            name: 'Unknown',
            email: '',
            school: '',
            area: '',
            avatarColor: Colors.grey,
            rating: 0,
            distance: '',
          )
        : UserModel.fromJson(ownerJson);

    return BookModel.fromJson(json, owner);
  }

  Future<List<MessageModel>> _fetchMessages(String chatId, String currentUserId) async {
    late final dynamic rows;
    try {
      rows = await _supabase
          .from('messages')
          .select()
          .eq('chat_id', chatId)
          .order('timestamp', ascending: true);
    } catch (_) {
      rows = await _supabase
          .from('messages')
          .select()
          .eq('chat_id', chatId)
          .order('created_at', ascending: true);
    }

    return _messagesFromRows(rows as List, currentUserId);
  }

  Future<void> refreshChats(String userId) async {
    await fetchChats(userId);
  }

  // Stream realtime messages for a specific chat
  Stream<List<dynamic>> watchMessages(String chatId) {
    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId);
  }

  Stream<List<MessageModel>> watchChatMessages(String chatId, String currentUserId) {
    return watchMessages(chatId).map((rows) => _messagesFromRows(rows, currentUserId));
  }

  List<MessageModel> _messagesFromRows(List<dynamic> rows, String currentUserId) {
    final sorted = List<Map<String, dynamic>>.from(
      rows.map((row) => row as Map<String, dynamic>),
    )..sort((a, b) => _messageDate(a).compareTo(_messageDate(b)));

    return sorted.map((json) {
      final createdAt = _messageDate(json);
      return MessageModel(
        id: json['id']?.toString() ?? '',
        text: (json['text'] ?? '').toString(),
        isMe: json['sender_id'] == currentUserId,
        time: _formatTime(createdAt),
        seen: json['seen'] ?? false,
      );
    }).toList();
  }

  DateTime _messageDate(Map<String, dynamic> json) {
    return DateTime.tryParse(
          (json['timestamp'] ?? json['created_at'] ?? '').toString(),
        )?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final isToday = dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    if (isToday) return '$hour:$minute';
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }

  Future<String> getOrCreateChat({
    required String bookId,
    required String borrowerId,
    required String lenderId,
  }) async {
    final existing = await _findExistingChat(
      bookId: bookId,
      borrowerId: borrowerId,
      lenderId: lenderId,
    );

    if (existing != null) return existing['id'].toString();

    final created = await _createChat(
      bookId: bookId,
      borrowerId: borrowerId,
      lenderId: lenderId,
    );

    return created['id'].toString();
  }

  Future<Map<String, dynamic>?> _findExistingChat({
    required String bookId,
    required String borrowerId,
    required String lenderId,
  }) async {
    try {
      return await _supabase
          .from('chats')
          .select('id')
          .eq('book_id', bookId)
          .eq('participant_1', borrowerId)
          .eq('participant_2', lenderId)
          .maybeSingle();
    } catch (_) {
      return await _supabase
          .from('chats')
          .select('id')
          .eq('book_id', bookId)
          .eq('borrower_id', borrowerId)
          .eq('lender_id', lenderId)
          .maybeSingle();
    }
  }

  Future<Map<String, dynamic>> _createChat({
    required String bookId,
    required String borrowerId,
    required String lenderId,
  }) async {
    try {
      return await _supabase
          .from('chats')
          .insert({
            'book_id': bookId,
            'participant_1': borrowerId,
            'participant_2': lenderId,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select('id')
          .single();
    } catch (_) {
      return await _supabase
          .from('chats')
          .insert({
            'book_id': bookId,
            'borrower_id': borrowerId,
            'lender_id': lenderId,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select('id')
          .single();
    }
  }

  Future<void> sendMessage(String chatId, String senderId, String text) async {
    final now = DateTime.now().toIso8601String();
    try {
      await _supabase.from('messages').insert({
        'chat_id': chatId,
        'sender_id': senderId,
        'text': text,
        'timestamp': now,
        'seen': false,
      });
    } catch (e) {
      try {
        await _supabase.from('messages').insert({
          'chat_id': chatId,
          'sender_id': senderId,
          'text': text,
          'created_at': now,
          'seen': false,
        });
      } catch (fallbackError) {
        debugPrint('Error sending message: $fallbackError');
      }
    }
  }

  ChatModel? getChatById(String chatId) {
    try {
      return chats.firstWhere((chat) => chat.id == chatId);
    } catch (_) {
      return null;
    }
  }
}
