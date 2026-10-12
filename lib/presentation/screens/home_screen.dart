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
  final PageController _pageController = PageController(viewportFraction: 0.85);
  
  int _currentIndex = 0;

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
    _pageController.dispose();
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
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: AppBar(
            toolbarHeight: 80.0,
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
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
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

            return Column(
              children: [
                // 1. عرض بطاقات الحروف (PageView)
                Expanded(
                  child: Center(
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.68,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: letters.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          final letter = letters[index];
                          final cardColor = _parseColor(letter.colorHex);

                          return AnimatedBuilder(
                            animation: _pageController,
                            builder: (context, child) {
                              double value = 1.0;
                              if (_pageController.position.haveDimensions) {
                                value = _pageController.page! - index;
                                value = (1 - (value.abs() * 0.15)).clamp(0.85, 1.0);
                              }
                              return Center(
                                child: SizedBox(
                                  height: Curves.easeOut.transform(value) * MediaQuery.of(context).size.height * 0.63,
                                  child: child,
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: AlphabetCardWidget(
                                letter: letter,
                                cardColor: cardColor,
                                audioPlayer: _audioPlayer,
                                colorWaveController: _colorWaveController,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // 2. 🎛️ أزرار التنقل (السابق / التالي) والعداد في الأسفل
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // زر السابق
                      ElevatedButton.icon(
                        onPressed: _currentIndex > 0
                            ? () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward_ios, size: 16),
                        label: const Text("السابق", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[400],
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),

                      // مؤشر رقم البطاقة (مثلاً 1 / 28)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Text(
                          "${_currentIndex + 1} / ${letters.length}",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ),

                      // زر التالي
                      ElevatedButton.icon(
                        onPressed: _currentIndex < letters.length - 1
                            ? () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.arrow_back_ios, size: 16),
                        label: const Text("التالي", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[400],
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}