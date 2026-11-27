import 'package:flutter/material.dart';
import 'presentation/screens/welcome_owl_screen.dart'; // 👈 استيراد شاشة البومة الترحيبية

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ArabicLettersGameApp());
}

class ArabicLettersGameApp extends StatelessWidget {
  const ArabicLettersGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حديقة الحروف الناطقة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
        fontFamily: 'Cairo', // تثبيت خط كايرو لجميع النصوص
      ),
      home: const OwlWelcomeScreen(), // 👈 جعل شاشة البومة هي نقطة البداية لتطبيقك
    );
  }
}