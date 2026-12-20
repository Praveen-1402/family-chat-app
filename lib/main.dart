import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:test_app/features/authentication/screens/splash_screen.dart';
import 'package:test_app/service/notification_service.dart';
import 'firebase_options.dart';

// Background notification handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Background message received: ${message.messageId}');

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

  await NotificationService.showNotification(
    title: formattedTitle,
    body: body,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // Initialize notification service
  await NotificationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Family App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F7A6E),
          surface: const Color(0xFFF4FBF8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4FBF8),
      ),
      home: const SplashScreen(),
    );
  }
}
