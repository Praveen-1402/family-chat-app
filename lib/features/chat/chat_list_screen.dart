
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:test_app/features/models/user_model.dart';
import 'package:test_app/features/chat/services/chat_service.dart';
import 'package:test_app/features/chat/chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  static const Color bgColor = Color(0xFFF4FBF8);
  static const Color primaryTeal = Color(0xFF1F7A6E);
  static const Color darkTeal = Color(0xFF13463F);
  static const Color mutedTeal = Color(0xFF567D77);
  static const Color borderColor = Color(0xFFD5E7E1);

  static final ChatService chatService = ChatService();

  String formatTime(Timestamp? timestamp) {
    if (timestamp == null) return '';

    final date = timestamp.toDate();
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    if (date.year == now.year) {
      return '${date.day}/${date.month}';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget buildChatTile(
      BuildContext context,
      Map<String, dynamic> data,
      String currentUserId,
      ) {
    final participants = List<String>.from(
      data['participants'] ?? [],
    );

    final otherUserId = participants.firstWhere(
          (id) => id != currentUserId,
      orElse: () => '',
    );
    print("Otheruserid===============: ${otherUserId}");

    if (otherUserId.isEmpty) {
      return const SizedBox.shrink();
    }

    final lastMessage = (data['lastMessage'] ?? '').toString();
    final senderId = (data['lastMessageSenderId'] ?? '').toString();

    final timestamp = data['updatedAt'] is Timestamp
        ? data['updatedAt'] as Timestamp
        : null;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('publicProfiles')
          .doc(otherUserId)
          .snapshots(),
      builder: (context, userSnapshot) {
        if (userSnapshot.hasError) {
          return const ListTile(
            title: Text('Unable to load user profile'),
          );
        }

        if (!userSnapshot.hasData) {
          return const SizedBox(
            height: 75,
            child: Center(
              child: CircularProgressIndicator(
                color: primaryTeal,
                strokeWidth: 2,
              ),
            ),
          );
        }

        if (!userSnapshot.data!.exists) {
          return const SizedBox.shrink();
        }

        final user = AppUser.fromDocument(userSnapshot.data!);

        final initial = user.fullName.trim().isNotEmpty
            ? user.fullName.trim()[0].toUpperCase()
            : '?';

        final preview = senderId == currentUserId
            ? 'You: $lastMessage'
            : lastMessage;

        return Container(
          margin: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: borderColor,
              backgroundImage: user.hasValidPhotoUrl
                  ? NetworkImage(user.photoUrl)
                  : null,
              child: !user.hasValidPhotoUrl
                  ? Text(
                initial,
                style: const TextStyle(
                  color: primaryTeal,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              )
                  : null,
            ),
            title: Text(
              user.fullName.isEmpty
                  ? 'Family Member'
                  : user.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: darkTeal,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                preview,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: mutedTeal,
                  fontSize: 13,
                ),
              ),
            ),
            trailing: Text(
              formatTime(timestamp),
              style: const TextStyle(
                color: mutedTeal,
                fontSize: 11,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    receiverUser: user,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Chats',
          style: TextStyle(
            color: darkTeal,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: currentUserId.isEmpty
          ? const Center(
        child: Text('Please log in to view chats.'),
      )
          : StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>
      >(
        stream: chatService.getUserConversations(
          currentUserId,
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load conversations: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedTeal),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryTeal,
              ),
            );
          }

          final conversations = snapshot.data?.docs ?? [];

          if (conversations.isEmpty) {
            return const Center(
              child: Text(
                'No conversations yet',
                style: TextStyle(
                  color: darkTeal,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final doc = conversations[index];

              return buildChatTile(
                context,
                doc.data(),
                currentUserId,
              );
            },
          );
        },
      ),
    );
  }
}
