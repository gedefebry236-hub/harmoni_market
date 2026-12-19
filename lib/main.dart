import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/env_config.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'models/conversation_model.dart';
import 'models/listing_model.dart';
import 'models/profile_model.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/draft_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/listing_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/profile_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/verify_email_screen.dart';
import 'screens/chat/chat_room_screen.dart';
import 'screens/chat/notifications_screen.dart';
import 'screens/home/listing_detail_screen.dart';
import 'screens/listing/listing_form_screen.dart';
import 'screens/listing/my_listings_screen.dart';
import 'screens/listing/offline_drafts_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/profile/about_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/seller_profile_screen.dart';
import 'services/notification_service.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EnvConfig.load();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await Supabase.initialize(
    url: EnvConfig.supabaseUrl,
    publishableKey: EnvConfig.supabaseAnonKey,
  );

  await NotificationService.instance.init(navigatorKey: rootNavigatorKey);

  runApp(const HarmoniMarketApp());
}

class HarmoniMarketApp extends StatelessWidget {
  const HarmoniMarketApp({super.key, this.authProvider});

  final AuthProvider? authProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(),
        ),
        ChangeNotifierProvider<ListingProvider>(
          create: (_) => ListingProvider(),
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (_) => FavoriteProvider(),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(),
        ),
        ChangeNotifierProvider<DraftProvider>(
          create: (_) => DraftProvider(),
        ),
      ],
      child: MaterialApp(
        navigatorKey: rootNavigatorKey,
        title: 'Harmoni Market',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/listing-form': (_) => const ListingFormScreen(),
          '/notifications': (_) => const NotificationsScreen(),
          '/my-listings': (_) => const MyListingsScreen(),
          '/offline-drafts': (_) => const OfflineDraftsScreen(),
          '/about': (_) => const AboutScreen(),
        },
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/main':
              final initialIndex = settings.arguments is int
                  ? settings.arguments as int
                  : 0;
              return MaterialPageRoute<void>(
                builder: (_) => MainShellScreen(initialIndex: initialIndex),
                settings: settings,
              );
            case '/verify-email':
              final email = settings.arguments as String? ?? '';
              return MaterialPageRoute<void>(
                builder: (_) => VerifyEmailScreen(email: email),
                settings: settings,
              );
            case '/listing-detail':
              final listing = settings.arguments;
              if (listing is ListingModel) {
                return MaterialPageRoute<void>(
                  builder: (_) => ListingDetailScreen(listing: listing),
                  settings: settings,
                );
              }
              return null;
            case '/seller-profile':
              final sellerId = settings.arguments;
              if (sellerId is String) {
                return MaterialPageRoute<void>(
                  builder: (_) => SellerProfileScreen(sellerId: sellerId),
                  settings: settings,
                );
              }
              return null;
            case '/chat-room':
              final conversation = settings.arguments;
              if (conversation is ConversationModel) {
                return MaterialPageRoute<void>(
                  builder: (_) => ChatRoomScreen(conversation: conversation),
                  settings: settings,
                );
              }
              return null;
            case '/edit-profile':
              final profile = settings.arguments;
              if (profile is ProfileModel) {
                return MaterialPageRoute<void>(
                  builder: (_) => EditProfileScreen(profile: profile),
                  settings: settings,
                );
              }
              return null;
            default:
              return null;
          }
        },
      ),
    );
  }
}
