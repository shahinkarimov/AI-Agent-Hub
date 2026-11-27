import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/audio/sound_manager.dart';
import 'core/storage/save_manager.dart';
import 'ui/app_theme.dart';
import 'ui/screens/main_menu_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set immersive landscape on mobile and transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize persistent profile & storage
  await SaveManager.instance.init();

  // Preload sound effects
  SoundManager.instance.preload();

  runApp(const ZumaRadiantQuestApp());
}

class ZumaRadiantQuestApp extends StatelessWidget {
  const ZumaRadiantQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zuma Radiant Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MainMenuScreen(),
    );
  }
}
