import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'routers.dart';

class ParQApp extends StatelessWidget {
  const ParQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ParQ Driver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
