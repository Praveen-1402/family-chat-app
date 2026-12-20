import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'family_chat_channel',
    'Family Chat Notifications',
    description: 'Notifications for family messages',
    importance: Importance.max,
    playSound: true,
  );

  static bool _isInitialized = false;
  static StreamSubscription<QuerySnapshot>? _conversationSubscription;
  static final Map<String, DateTime> _lastNotifiedTimestamps = {};

  // Lightweight initialization helper for background isolate
  static Future<void> initializeForBackground() async {
    if (_isInitialized) return;

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _notifications.initialize(settings: settings);

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(_channel);

    _isInitialized = true;
  }

  static Future<void> initialize() async {
    if (_isInitialized) return;

    // 1. Android & Darwin (iOS) Local Notification Settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint('Notification tapped with payload: ${details.payload}');
      },
    );

    // 2. Create Android Notification Channel
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(_channel);

    // 3. Request Android Local Notification Permission (Android 13+)
    await androidPlugin?.requestNotificationsPermission();

    // 4. Request FCM Notification Permission & Foreground Presentation
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    _isInitialized = true;

    // 5. Get and Save FCM Token
    try {
      final token = await FirebaseMessaging.instance.getToken();
      debugPrint('FCM DEVICE TOKEN: $token');
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }

    // 6. Listen for auth changes to save token & start listening for incoming messages
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null) {
        await saveFcmToken();
        startListeningForIncomingMessages(user.uid);
      } else {
        stopListeningForIncomingMessages();
      }
    });

    // 7. Handle token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      debugPrint('NEW FCM TOKEN: $newToken');
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        await _saveToken(user, newToken);
      }
    });

    // 8. Foreground Messaging Listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground FCM message received: ${message.data}');

      final rawSender = message.data['senderName'] ??
          message.notification?.title ??
          message.data['title'] ??
          'Family Member';

      final formattedTitle = rawSender.toString().contains('Family App')
          ? rawSender.toString()
          : '${rawSender.toString()} • Family App';

      final body = message.notification?.body ??
          message.data['body'] ??
          'You received a new message';

      showNotification(
        title: formattedTitle,
        body: body,
      );
    });

    // 9. Handle notification tapped when app opened from background state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM message opened app: ${message.data}');
    });
  }

  // Save token to Firestore
  static Future<void> saveFcmToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        debugPrint('No logged-in user. FCM token not saved.');
        return;
      }

      final token = await FirebaseMessaging.instance.getToken();

      if (token == null) {
        debugPrint('FCM token is null');
        return;
      }

      await _saveToken(user, token);
    } catch (e) {
      debugPrint('Error saving FCM token: $e');
    }
  }

  static Future<void> _saveToken(User user, String token) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('FCM TOKEN SAVED SUCCESSFULLY FOR USER UID: ${user.uid}');
    } catch (e) {
      debugPrint('FCM TOKEN SAVE ERROR: $e');
    }
  }

  // Remove current device token on logout
  static Future<void> removeFcmToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final token = await FirebaseMessaging.instance.getToken();

      if (token == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'fcmTokens': FieldValue.arrayRemove([token]),
      });

      debugPrint('FCM TOKEN REMOVED FOR LOGOUT');
    } catch (e) {
      debugPrint('FCM TOKEN REMOVE ERROR: $e');
    }
  }

  // Real-time listener for incoming messages across conversations
  static void startListeningForIncomingMessages(String currentUserId) {
    stopListeningForIncomingMessages();

    _conversationSubscription = FirebaseFirestore.instance
        .collection('conversations')
        .where('participants', arrayContains: currentUserId)
        .snapshots()
        .listen((snapshot) async {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added ||
            change.type == DocumentChangeType.modified) {
          final data = change.doc.data();
          if (data == null) continue;

          final lastMessageSenderId =
              (data['lastMessageSenderId'] ?? '').toString();
          final lastMessage = (data['lastMessage'] ?? '').toString();
          final updatedAt = data['updatedAt'] is Timestamp
              ? (data['updatedAt'] as Timestamp).toDate()
              : DateTime.now();

          // Only notify if message was sent by ANOTHER user
          if (lastMessageSenderId.isNotEmpty &&
              lastMessageSenderId != currentUserId &&
              lastMessage.isNotEmpty) {
            final conversationId = change.doc.id;
            final lastNotified = _lastNotifiedTimestamps[conversationId];

            // Avoid repeating notifications within 2 seconds
            if (lastNotified == null ||
                updatedAt.difference(lastNotified).inSeconds > 2) {
              _lastNotifiedTimestamps[conversationId] = updatedAt;

              String senderName =
                  (data['lastMessageSenderName'] ?? '').toString().trim();

              if (senderName.isEmpty) {
                try {
                  final senderDoc = await FirebaseFirestore.instance
                      .collection('users')
                      .doc(lastMessageSenderId)
                      .get();
                  if (senderDoc.exists) {
                    final name = (senderDoc.data()?['fullName'] ?? '')
                        .toString()
                        .trim();
                    if (name.isNotEmpty) {
                      senderName = name;
                    }
                  }
                } catch (_) {}
              }

              if (senderName.isEmpty) {
                senderName = 'Family Member';
              }

              // Display notification with Sender Name along with Family App name
              await showNotification(
                title: '$senderName • Family App',
                body: lastMessage,
              );
            }
          }
        }
      }
    });
  }

  static void stopListeningForIncomingMessages() {
    _conversationSubscription?.cancel();
    _conversationSubscription = null;
  }

  // Show local push notification
  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (!_isInitialized) {
      await initializeForBackground();
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'family_chat_channel',
      'Family Chat Notifications',
      channelDescription: 'Notifications for family messages',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      playSound: true,
      enableVibration: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  // Test notification
  static Future<void> showTestNotification() async {
    await showNotification(
      title: 'Test User • Family App',
      body: 'Test notification is working!',
    );
  }
}
