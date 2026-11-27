import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class GameWebViewScreen extends StatefulWidget {
  const GameWebViewScreen({Key? key}) : super(key: key);

  @override
  State<GameWebViewScreen> createState() => _GameWebViewScreenState();
}

class _GameWebViewScreenState extends State<GameWebViewScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    // إعداد الـ WebViewController لتحميل ملف الـ HTML الخاص باللعبة
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset('assets/game/index.html'); // ضع مسار ملف index.html في مجلد assets لديك
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حديقة التحدي واللعب', style: TextStyle(fontFamily: 'Amiri')),
          backgroundColor: const Color(0xFF4CAF50),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(), // العودة للحديقة عند الانتهاء
          ),
        ),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}