import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'FCM Demo', home: const NotificationPage());
  }
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  String _token = 'Loading...';

  @override
  void initState() {
    super.initState();
    initFCM();
  }

  Future<void> initFCM() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Lấy token để test gửi từ Firebase Console
    String? token = await messaging.getToken();
    setState(() {
      _token = token ?? 'No token';
    });
    log('✅ FCM Token: $_token');

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log('📬 Foreground message: ${message.notification?.title}');
      final snackBar = SnackBar(
        content: Text(
          '🔔 ${message.notification?.title ?? ''}: ${message.notification?.body ?? ''}',
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log('📲 Notification clicked: ${message.notification?.title}');
    });

    RemoteMessage? initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      print(
        '🪦 App launched via notification: ${initialMessage.notification?.title}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FCM Demo')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SelectableText('🔑 FCM Token:\n$_token'),
      ),
    );
  }
}
