import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/auth/login_screen.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const LafzApp());
}

class LafzApp extends StatelessWidget {
  const LafzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LafzQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F0E4),
        fontFamily: 'sans-serif',
      ),
      home: const LoginScreen(),
    );
  }
}