import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'splashscreen.dart';
import 'screens/voicebot_screen.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const ProviderScope(child: SaarthiApp()));
}

class SaarthiApp extends StatelessWidget {
  const SaarthiApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saarthi',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2196F3),
          secondary: Color(0xFF4CAF50),
          surface: Color(0xFF1E1E1E),
          background: Color(0xFF0F0F0F),
          primaryContainer: Color(0xFF1E3A5F),
          secondaryContainer: Color(0xFF1B5E20),
          onPrimaryContainer: Color(0xFFFFFFFF),
          onSecondaryContainer: Color(0xFFFFFFFF),
        ),
      ),
      themeMode: ThemeMode.dark, // Use dark theme for voicebot
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        '/voicebot': (context) => const VoicebotScreen(),
      },
    );
  }
}
