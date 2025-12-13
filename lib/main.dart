import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'main_page.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'home_page.dart';
import 'mood_page.dart';
import 'insights_page.dart';
import 'journal_page.dart';
import 'reminders_page.dart';
import 'resources_page.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'notifi_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';



final NotificationService _notificationService = NotificationService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize local notifications
  await _notificationService.initNotification();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MentalZenApp());
}


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background message: ${message.messageId}");
}

class MentalZenApp extends StatelessWidget {
  const MentalZenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mental Zen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),

      // Start at MainPage
      initialRoute: '/',
      routes: {
        '/': (_) => const MainPage(),

        // Authentification
        '/login': (_) => const LoginPage(),
        '/signup': (_) => const SignupPage(),

        // Home and other pages
        '/home': (_) => const HomePage(),
        '/mood': (_) => const MoodPage(),
        '/insights': (_) => const InsightsPage(),
        '/journal': (_) => const JournalPage(),
        '/reminders': (_) => const RemindersPage(),
        '/resources': (_) => const ResourcesPage(),
      },
    );
  }
}
