import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sheti_vaidya/screens/welcome_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: AppColors.border,
    ),
  );

  runApp(ShetiVaidyaApp(repository: MockShetiVaidyaRepository()));
}

/// Root widget for the ShetiVaidya mobile application.
class ShetiVaidyaApp extends StatelessWidget {
  const ShetiVaidyaApp({
    super.key,
    required this.repository,
  });

  final ShetiVaidyaRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShetiVaidya • शेतीवैद्य',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final clampedScaler = media.textScaler.clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.25,
        );

        return MediaQuery(
          data: media.copyWith(textScaler: clampedScaler),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: WelcomeScreen(repository: repository),
    );
  }
}
