import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase with actual credentials
  await Supabase.initialize(
    url: 'https://biukpraumsrzelqhpdux.supabase.co',
    anonKey: 'sb_publishable_0v_320pM50o98BPkxaoTww_xSQtoTTe',
  );
  
  runApp(const MinNaLProcApp());
}

class MinNaLProcApp extends StatelessWidget {
  const MinNaLProcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MinNa LProc: Voices of Mindanao',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B4513), // Earthy brown for cultural feel
          primary: const Color(0xFF8B4513),
          secondary: const Color(0xFFDAA520), // Golden rod for high contrast
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
          bodyLarge: TextStyle(fontSize: 18, color: Colors.black87),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
