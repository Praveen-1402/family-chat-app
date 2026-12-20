import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test_app/features/models/user_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generate the same conversation ID for both users.
  String getConversationId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // Get real-time messages from a conversation.
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(
      String conversationId,
      ) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Get all conversations for the logged-in user.
  Stream<QuerySnapshot<Map<String, dynamic>>> getUserConversations(
      String userId,
      ) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

// Get another user's profile.
  Future<AppUser?> getUserById(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();

    if (!doc.exists) return null;

    return AppUser.fromDocument(doc);
  }


  // Send and save a message.
  Future<void> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final messageText = text.trim();

    if (messageText.isEmpty) return;

    final conversationId = getConversationId(senderId, receiverId);

    final conversationRef =
    _firestore.collection('conversations').doc(conversationId);

    final messageRef = conversationRef.collection('messages').doc();

    final batch = _firestore.batch();

    // Retrieve sender details for notification display
    String senderName = 'Family Member';
    try {
      final senderDoc = await _firestore.collection('users').doc(senderId).get();
      if (senderDoc.exists) {
        final name = (senderDoc.data()?['fullName'] ?? '').toString().trim();
        if (name.isNotEmpty) {
          senderName = name;
        }
      }
    } catch (_) {}

    // Update conversation information.
    batch.set(
      conversationRef,
      {
        'participants': [senderId, receiverId]..sort(),
        'lastMessage': messageText,
        'lastMessageSenderId': senderId,
        'lastMessageSenderName': senderName,
        'lastMessageReceiverId': receiverId,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    // Save the actual message.
    batch.set(
      messageRef,
      {
        'senderId': senderId,
        'receiverId': receiverId,
        'text': messageText,
        'messageType': 'text',
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
      },
    );

    await batch.commit();
  }
}
