import 'package:flutter/material.dart';
import 'presentation/screens/home_screen.dart';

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
      ),
      home: const HomeScreen(),
    );
  }
}