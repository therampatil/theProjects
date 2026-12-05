import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'core/services/fcm_service.dart';
import 'firebase_options.dart';
import 'routes/app_router.dart';
import 'shared/services/api_client.dart';

import 'core/theme/theme_provider.dart';
import 'core/services/home_widget_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Initialize Firebase Cloud Messaging
  await FCMService.initialize();

  // Initialize Home Screen Widget service
  await NezHomeWidgetService.initialize();

  // Fire-and-forget warm-up ping so the Render free-tier server starts
  // waking up during app startup, hiding cold-start latency from the user.
  ApiClient().warmUp();

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(ProviderScope(child: NezApp()));
}

class NezApp extends ConsumerWidget {
  const NezApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    
    return MaterialApp.router(
      title: 'Nez',
      debugShowCheckedModeBanner: false,
      theme: nezLightTheme,
      darkTheme: nezDarkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

