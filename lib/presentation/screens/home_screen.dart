import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../data/datasources/letter_local_datasource.dart';
import '../../data/models/letter_model.dart';
import 'alphabet_card_widget.dart';
import 'dart:math' as math;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late Future<List<LetterModel>> _lettersFuture;
  final LetterLocalDatasource _datasource = LetterLocalDatasource();
  late final AnimationController _colorWaveController;
  late final AnimationController _rotationController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _lettersFuture = _datasource.loadLetters();
    
    _colorWaveController = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _startIntermittentRotation();
  }

  void _startIntermittentRotation() async {
    while (mounted) {
      for (int i = 0; i < 1; i++) {
        if (!mounted) return;
        await _rotationController.forward(from: 0.0);
      }
      if (!mounted) return;
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  @override
  void dispose() {
    _colorWaveController.dispose();
    _rotationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF9C4),
        appBar: AppBar(
          title: AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              final angle = _rotationController.value * 2 * math.pi * 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(angle),
                child: child,
              );
            },
            child: AnimatedBuilder(
              animation: _colorWaveController,
              builder: (context, child) {
                final t = _colorWaveController.value;
                return ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: const [
                        Color(0xFFFFEE58),
                        Color(0xFF66BB6A),
                        Color(0xFF29B6F6),
                        Color(0xFFAB47BC),
                        Color(0xFFFFEE58),
                      ],
                      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                      begin: Alignment(-2.0 + (4.0 * t), 0.0),
                      end: Alignment(0.0 + (4.0 * t), 0.0),
                      tileMode: TileMode.mirror,
                    ).createShader(bounds);
                  },
                  child: const Text(
                    'حديقة الحروف الناطقة',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                );
              },
            ),
          ),
          centerTitle: true,
          backgroundColor: const Color(0xFF4CAF50),
          elevation: 0,
        ),
        body: FutureBuilder<List<LetterModel>>(
          future: _lettersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'عذراً، لم نتمكن من تحميل الحروف!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              );
            }

            final letters = snapshot.data!;

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.70,
                ),
                itemCount: letters.length,
                itemBuilder: (context, index) {
                  final letter = letters[index];
                  final cardColor = _parseColor(letter.colorHex);

                  // استدعاء المكون المستقل للبطاقة
                  return AlphabetCardWidget(
                    letter: letter,
                    cardColor: cardColor,
                    audioPlayer: _audioPlayer,
                    colorWaveController: _colorWaveController,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}