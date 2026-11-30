import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/audio/sound_manager.dart';
import 'core/storage/save_manager.dart';
import 'ui/app_theme.dart';
import 'ui/screens/main_menu_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fullscreen and landscape/portrait setup
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Initialize persistent save manager
  await SaveManager.instance.init();

  // Preload sound effects
  SoundManager.instance.preload();

  runApp(const KatanaSlashApp());
}

class KatanaSlashApp extends StatelessWidget {
  const KatanaSlashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katana Slash: Samurai',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MainMenuScreen(),
    );
  }
}
