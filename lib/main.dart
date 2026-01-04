import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'core/themes/theme.dart';
import 'core/services/notification_service.dart';
import 'core/providers/location_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/navigation/main_nav_screen.dart';
import 'features/chat/screens/chat_conversation_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize notification service (simplified for web)
  try {
    NotificationService().initialize(
      onMessageOpenedApp: (RemoteMessage message) {
        // Navigate to chat conversation if chatId is provided
        final chatId = message.data['chatId'];
        if (chatId != null && navigatorKey.currentContext != null) {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (context) => ChatConversationScreen(
                chatId: chatId,
                participantName: message.data['participantName'] ?? 'User',
                participantAvatar: message.data['participantAvatar'],
                isVerifiedMentor: message.data['isVerifiedMentor'] == 'true'
                    ? true
                    : false,
              ),
            ),
          );
        }
      },
    );
  } catch (e) {
    debugPrint('Error initializing notifications: $e');
  }

  runApp(const SejulinkApp());
}

class SejulinkApp extends StatelessWidget {
  const SejulinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LocationProvider(),
      child: MaterialApp(
        title: 'SEJULINK',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        // Start with LoginScreen for live MVP
        home: const LoginScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/main': (context) => const MainNavScreen(),
        },
      ),
    );
  }
}
