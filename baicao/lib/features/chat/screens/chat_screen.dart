import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/helpers.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../data/models/book_model.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/borrow_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/borrow_repository.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../shared/enums/borrow_status.dart';
import '../../qr_scanner/screens/qr_generator_screen.dart';
import '../../qr_scanner/screens/qr_scanner_screen.dart';
import '../../books/widgets/book_hero_image.dart';
import '../../reviews/widgets/review_dialog.dart';
import '../widgets/borrow_status_action.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.book, this.chat});

  final BookModel book;
  final ChatModel? chat;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  late final List<MessageModel> fallbackMessages = List.of(
    widget.chat?.messages ?? const [],
  );
  final List<MessageModel> pendingMessages = [];
  String? chatId;

  @override
  void initState() {
    super.initState();
    chatId = widget.chat?.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureChat();
      final currentUserId = context.read<AuthRepository>().currentUser?.id;
      if (currentUserId != null) {
        context.read<BorrowRepository>().fetchBorrows(currentUserId);
      }
    });
  }

  Future<void> _ensureChat() async {
    if (chatId != null) return;
    final currentUserId = context.read<AuthRepository>().currentUser?.id;
    if (currentUserId == null || currentUserId == widget.book.owner.id) return;

    final id = await context.read<ChatRepository>().getOrCreateChat(
          bookId: widget.book.id,
          borrowerId: currentUserId,
          lenderId: widget.book.owner.id,
        );

    if (mounted) setState(() => chatId = id);
  }

  Future<String?> _ensureChatIdForSend(
    ChatRepository chatRepository,
    String currentUserId,
  ) async {
    if (chatId != null) return chatId;

    if (currentUserId == widget.book.owner.id) {
      showAppMessage(context, 'Bạn không thể nhắn mượn bài đăng của chính mình');
      return null;
    }

    final id = await chatRepository.getOrCreateChat(
          bookId: widget.book.id,
          borrowerId: currentUserId,
          lenderId: widget.book.owner.id,
        );
    if (mounted) setState(() => chatId = id);
    return id;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final owner = widget.book.owner;
    final borrowRepo = context.watch<BorrowRepository>();
    final currentUserId = context.watch<AuthRepository>().currentUser?.id;
    final isLender = currentUserId == owner.id;
    
    final partner = widget.chat?.partner ?? owner;
    
    BorrowModel? activeBorrow;
    if (currentUserId != null) {
      final borrowerId = isLender ? (widget.chat?.partner.id ?? '') : currentUserId;
      if (borrowerId.isNotEmpty) {
        activeBorrow = borrowRepo.fetchBorrowForBook(
          bookId: widget.book.id,
          borrowerId: borrowerId,
          lenderId: owner.id,
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            UserAvatar(user: partner),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(partner.name, style: const TextStyle(fontSize: 16)),
                  Text(
                    widget.book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                SizedBox(width: 54, height: 64, child: BookHeroImage(book: widget.book)),
                const SizedBox(width: 10),
                Expanded(child: Text(widget.book.title, style: const TextStyle(fontWeight: FontWeight.w800))),
              ],
            ),
          ),
          Expanded(child: _buildMessages()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                IconButton.filledTonal(
                  onPressed: _sendLocation,
                  icon: const Icon(Icons.location_on_outlined),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _sendImage,
                  icon: const Icon(Icons.camera_alt_outlined),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BorrowStatusAction(
                    borrow: activeBorrow,
                    isLender: isLender,
                    onAction: () => _handleBorrowAction(activeBorrow, isLender, currentUserId),
                  ),
                ),
              ],
            ),
          ),
          ChatInputBar(
            controller: controller,
            onSend: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              final currentUserId = context.read<AuthRepository>().currentUser?.id;
              if (currentUserId == null) return;

              final chatRepository = context.read<ChatRepository>();
              final ensuredChatId = await _ensureChatIdForSend(
                chatRepository,
                currentUserId,
              );
              if (!mounted || ensuredChatId == null) return;

              final now = DateTime.now();
              final pendingMessage = MessageModel(
                id: 'pending-${now.microsecondsSinceEpoch}',
                text: text,
                isMe: true,
                time: _formatTime(now),
              );
              setState(() {
                pendingMessages.add(pendingMessage);
                controller.clear();
              });

              await chatRepository.sendMessage(ensuredChatId, currentUserId, text);
              if (mounted) {
                chatRepository.fetchChats(currentUserId);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    final currentUserId = context.read<AuthRepository>().currentUser?.id;
    if (chatId == null || currentUserId == null) {
      return _messageList([...fallbackMessages, ...pendingMessages]);
    }

    return StreamBuilder<List<MessageModel>>(
      stream: context.read<ChatRepository>().watchChatMessages(chatId!, currentUserId),
      builder: (context, snapshot) {
        final items = snapshot.data;
        final liveMessages = items == null || items.isEmpty ? fallbackMessages : items;
        final visiblePending = pendingMessages.where(
          (pending) => !liveMessages.any(
            (message) => message.isMe && message.text == pending.text && message.time == pending.time,
          ),
        );
        return _messageList([...liveMessages, ...visiblePending]);
      },
    );
  }

  Widget _messageList(List<MessageModel> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) => MessageBubble(message: items[index]),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _handleBorrowAction(BorrowModel? borrow, bool isLender, String? currentUserId) async {
    if (currentUserId == null) return;
    final repo = context.read<BorrowRepository>();

    if (borrow == null) {
      if (!isLender) {
        try {
          final newBorrow = await repo.createBorrowRequest(
            bookId: widget.book.id,
            borrowerId: currentUserId,
            lenderId: widget.book.owner.id,
          );
          if (mounted) {
            showAppMessage(context, 'Đã gửi yêu cầu mượn sách');
            context.read<NotificationRepository>().createNotification(
              userId: widget.book.owner.id,
              title: 'Yêu cầu mượn sách mới',
              body: 'Có người muốn mượn sách "${widget.book.title}" của bạn.',
              type: 'borrow',
              relatedId: widget.book.id,
            );
            // Refetch to sync local state immediately
            repo.fetchBorrows(currentUserId);
          }
        } catch (e) {
          if (mounted) {
            showAppMessage(context, 'Lỗi: $e');
          }
        }
      }
      return;
    }

    switch (borrow.status) {
      case BorrowStatus.pending:
        if (isLender) {
          await repo.approveBorrow(borrow.id);
          if (mounted) {
            showAppMessage(context, 'Đã chấp nhận yêu cầu mượn');
            context.read<NotificationRepository>().createNotification(
              userId: borrow.borrowerId,
              title: 'Yêu cầu mượn được duyệt',
              body: 'Chủ sách đã đồng ý cho bạn mượn cuốn "${widget.book.title}".',
              type: 'borrow',
              relatedId: widget.book.id,
            );
          }
        }
        break;
      case BorrowStatus.approved:
        if (isLender) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => QrGeneratorScreen(data: borrow.id)));
        } else {
          final code = await Navigator.push(context, MaterialPageRoute(builder: (_) => const QrScannerScreen()));
          if (code == borrow.id) {
            try {
              await repo.confirmQRBorrow(borrow.id);
              if (mounted) {
                showAppMessage(context, 'Đã xác nhận nhận sách!');
                context.read<NotificationRepository>().createNotification(
                  userId: borrow.lenderId,
                  title: 'Sách đã được giao',
                  body: 'Người mượn đã xác nhận lấy cuốn "${widget.book.title}".',
                  type: 'borrow',
                  relatedId: widget.book.id,
                );
              }
            } catch (e) {
              if (mounted) showAppMessage(context, 'Lỗi xác nhận QR: $e');
            }
          } else if (code != null) {
            if (mounted) showAppMessage(context, 'Mã QR không hợp lệ!');
          }
        }
        break;
      case BorrowStatus.borrowing:
        if (!isLender) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => QrGeneratorScreen(data: borrow.id)));
        } else {
          final code = await Navigator.push(context, MaterialPageRoute(builder: (_) => const QrScannerScreen()));
          if (code == borrow.id) {
            try {
              await repo.updateBorrowStatus(borrow.id, 'returned');
              if (mounted) {
                showAppMessage(context, 'Đã xác nhận nhận lại sách!');
                context.read<NotificationRepository>().createNotification(
                  userId: borrow.borrowerId,
                  title: 'Trả sách thành công',
                  body: 'Chủ sách đã xác nhận nhận lại cuốn "${widget.book.title}".',
                  type: 'borrow',
                  relatedId: widget.book.id,
                );
                showDialog(
                  context: context,
                  builder: (_) => ReviewDialog(
                    reviewerId: currentUserId,
                    targetUserId: borrow.borrowerId,
                    borrowId: borrow.id,
                  ),
                );
              }
            } catch (e) {
              if (mounted) showAppMessage(context, 'Lỗi xác nhận QR: $e');
            }
          } else if (code != null) {
            if (mounted) showAppMessage(context, 'Mã QR không hợp lệ!');
          }
        }
        break;
      case BorrowStatus.returned:
        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => ReviewDialog(
              reviewerId: currentUserId,
              targetUserId: isLender ? borrow.borrowerId : borrow.lenderId,
              borrowId: borrow.id,
            ),
          );
        }
        break;
      default:
        break;
    }
  }

  Future<void> _sendLocation() async {
    final permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      if (mounted) showAppMessage(context, 'Cần cấp quyền vị trí');
      return;
    }
    final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    final currentUserId = context.read<AuthRepository>().currentUser?.id;
    if (currentUserId == null) return;
    
    final chatRepo = context.read<ChatRepository>();
    final ensuredChatId = await _ensureChatIdForSend(chatRepo, currentUserId);
    if (!mounted || ensuredChatId == null) return;

    await chatRepo.sendMessage(ensuredChatId, currentUserId, '[LOCATION]:${position.latitude},${position.longitude}');
    if (mounted) showAppMessage(context, 'Đã gửi vị trí');
  }

  Future<void> _sendImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;
    
    final currentUserId = context.read<AuthRepository>().currentUser?.id;
    if (currentUserId == null) return;
    
    final chatRepo = context.read<ChatRepository>();
    final ensuredChatId = await _ensureChatIdForSend(chatRepo, currentUserId);
    if (!mounted || ensuredChatId == null) return;
    
    if (mounted) showAppMessage(context, 'Đang tải ảnh lên...');
    
    try {
      final ext = pickedFile.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
      final storage = Supabase.instance.client.storage.from('chat_images');
      
      await storage.upload(
        fileName,
        File(pickedFile.path),
        fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
      );
      final imageUrl = storage.getPublicUrl(fileName);
      
      await chatRepo.sendMessage(ensuredChatId, currentUserId, '[IMAGE]:$imageUrl');
    } catch (e) {
      if (mounted) showAppMessage(context, 'Lỗi gửi ảnh: $e');
    }
  }
}
