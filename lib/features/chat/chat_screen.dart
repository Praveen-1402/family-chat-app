// import 'package:flutter/material.dart';
// import 'package:test_app/features/models/user_model.dart';
//
// class ChatScreen extends StatefulWidget {
//   const ChatScreen({
//     super.key,
//     required this.receiverUser,
//   });
//
//   final AppUser receiverUser;
//
//   @override
//   State<ChatScreen> createState() => _ChatScreenState();
// }
//
// class _ChatScreenState extends State<ChatScreen> {
//   static const Color _bgColor = Color(0xFFF4FBF8);
//   static const Color _primaryTeal = Color(0xFF1F7A6E);
//   static const Color _darkTeal = Color(0xFF13463F);
//   static const Color _mutedTeal = Color(0xFF567D77);
//   static const Color _borderColor = Color(0xFFD5E7E1);
//
//   final TextEditingController _messageController = TextEditingController();
//
//   @override
//   void dispose() {
//     _messageController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final user = widget.receiverUser;
//     final String initial = user.fullName.trim().isNotEmpty
//         ? user.fullName.trim()[0].toUpperCase()
//         : '?';
//
//     return Scaffold(
//       backgroundColor: _bgColor,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0.5,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: _darkTeal),
//           onPressed: () => Navigator.pop(context),
//         ),
//         titleSpacing: 0,
//         title: Row(
//           children: [
//             CircleAvatar(
//               radius: 20,
//               backgroundColor: const Color(0xFFD5E7E1),
//               backgroundImage:
//                   user.hasValidPhotoUrl ? NetworkImage(user.photoUrl) : null,
//               child: !user.hasValidPhotoUrl
//                   ? Text(
//                       initial,
//                       style: const TextStyle(
//                         color: _primaryTeal,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     )
//                   : null,
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     user.fullName.isEmpty ? 'Family Member' : user.fullName,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       color: _darkTeal,
//                       fontSize: 17,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                   if (user.email.isNotEmpty)
//                     Text(
//                       user.email,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: _mutedTeal,
//                         fontSize: 12,
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(24),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(22),
//                       decoration: const BoxDecoration(
//                         color: Color(0xFFE6F4EF),
//                         shape: BoxShape.circle,
//                       ),
//                       child: const Icon(
//                         Icons.chat_bubble_outline_rounded,
//                         size: 48,
//                         color: _primaryTeal,
//                       ),
//                     ),
//                     const SizedBox(height: 18),
//                     Text(
//                       'Start chatting with ${user.fullName}',
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(
//                         fontSize: 19,
//                         fontWeight: FontWeight.bold,
//                         color: _darkTeal,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       'Real-time messaging will be connected in Phase 7.',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: _mutedTeal,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           SafeArea(
//             top: false,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 border: Border(
//                   top: BorderSide(color: _borderColor),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: _messageController,
//                       decoration: InputDecoration(
//                         hintText: 'Type a message...',
//                         hintStyle: const TextStyle(color: _mutedTeal),
//                         filled: true,
//                         fillColor: _bgColor,
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 12,
//                         ),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(24),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   CircleAvatar(
//                     radius: 23,
//                     backgroundColor: _primaryTeal,
//                     child: IconButton(
//                       icon: const Icon(
//                         Icons.send_rounded,
//                         color: Colors.white,
//                         size: 20,
//                       ),
//                       onPressed: () {
//                         if (_messageController.text.trim().isEmpty) return;
//                         _messageController.clear();
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text('One-to-one chat sending is coming in Phase 7!'),
//                             behavior: SnackBarBehavior.floating,
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:test_app/features/models/user_model.dart';
import 'package:test_app/features/chat/services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.receiverUser,
  });

  final AppUser receiverUser;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const Color _bgColor = Color(0xFFF4FBF8);
  static const Color _primaryTeal = Color(0xFF1F7A6E);
  static const Color _darkTeal = Color(0xFF13463F);
  static const Color _mutedTeal = Color(0xFF567D77);
  static const Color _borderColor = Color(0xFFD5E7E1);

  final TextEditingController _messageController =
  TextEditingController();

  final ChatService _chatService = ChatService();

  bool _isSending = false;

  String get _currentUserId =>
      FirebaseAuth.instance.currentUser?.uid ?? '';

  String get _conversationId => _chatService.getConversationId(
    _currentUserId,
    widget.receiverUser.uid,
  );

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty || _isSending) return;

    if (_currentUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to send messages.'),
        ),
      );
      return;
    }

    if (widget.receiverUser.uid.isEmpty ||
        widget.receiverUser.uid == _currentUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid chat user.'),
        ),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    _messageController.clear();

    try {
      await _chatService.sendMessage(
        senderId: _currentUserId,
        receiverId: widget.receiverUser.uid,
        text: message,
      );
    } catch (e) {
      if (!mounted) return;

      _messageController.text = message;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send message: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  String _formatTime(Timestamp? timestamp) {
    if (timestamp == null) return 'Sending...';

    final date = timestamp.toDate();
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  Widget _buildMessageBubble(
      Map<String, dynamic> data,
      String currentUserId,
      ) {
    final senderId = (data['senderId'] ?? '').toString();
    final message = (data['text'] ?? '').toString();

    final isMe = senderId == currentUserId;

    final timestamp = data['timestamp'] is Timestamp
        ? data['timestamp'] as Timestamp
        : null;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 5,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isMe ? _primaryTeal : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: isMe
              ? null
              : Border.all(color: _borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message,
              style: TextStyle(
                color: isMe ? Colors.white : _darkTeal,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(timestamp),
              style: TextStyle(
                color: isMe
                    ? Colors.white70
                    : _mutedTeal,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _chatService.getMessages(_conversationId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Unable to load messages.',
              style: TextStyle(color: _mutedTeal),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: _primaryTeal,
            ),
          );
        }

        final messages = snapshot.data?.docs ?? [];

        if (messages.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE6F4EF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 48,
                      color: _primaryTeal,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Start chatting with ${widget.receiverUser.fullName}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: _darkTeal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Send your first message!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: _mutedTeal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final data = messages[index].data();

            return _buildMessageBubble(
              data,
              _currentUserId,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.receiverUser;

    final String initial = user.fullName.trim().isNotEmpty
        ? user.fullName.trim()[0].toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: _darkTeal,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: _borderColor,
              backgroundImage: user.hasValidPhotoUrl
                  ? NetworkImage(user.photoUrl)
                  : null,
              child: !user.hasValidPhotoUrl
                  ? Text(
                initial,
                style: const TextStyle(
                  color: _primaryTeal,
                  fontWeight: FontWeight.bold,
                ),
              )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName.isEmpty
                        ? 'Family Member'
                        : user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _darkTeal,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (user.email.isNotEmpty)
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _mutedTeal,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _currentUserId.isEmpty
                ? const Center(
              child: Text('Please log in to view messages.'),
            )
                : _buildMessages(),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: _borderColor),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textCapitalization:
                      TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(
                          color: _mutedTeal,
                        ),
                        filled: true,
                        fillColor: _bgColor,
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: _primaryTeal,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: _primaryTeal,
                    child: IconButton(
                      icon: _isSending
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: _isSending ? null : _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
