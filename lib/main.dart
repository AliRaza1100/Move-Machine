import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/game_provider.dart';
import 'package:move_machine/providers/settings_provider.dart';
import 'package:move_machine/routes/app_router.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/services/sound_service.dart';
import 'package:move_machine/providers/content_provider.dart';
import 'package:move_machine/providers/language_provider.dart';
import 'package:move_machine/providers/localization_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:move_machine/services/image_cache_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize sound service
  await SoundService().initialize();

  // Initialize image cache service
  await ImageCacheService().initialize();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ContentProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => LocalizationProvider()),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.router;

          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Move Machine',
            theme: AppTheme.gameTheme,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
