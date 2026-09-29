import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../data/datasources/letter_local_datasource.dart';
import '../../data/models/letter_model.dart';
import 'package:arabic_letters_game/presentation/screens/tracing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late Future<List<LetterModel>> _lettersFuture;
  final LetterLocalDatasource _datasource = LetterLocalDatasource();
  late final AnimationController _colorWaveController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _lettersFuture = _datasource.loadLetters();
    _colorWaveController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _colorWaveController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playLetterSound(String audioPath) async {
    if (audioPath.isEmpty) return;
    try {
      await _audioPlayer.play(AssetSource(audioPath));
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.blue;
    }
  }

  // 🧹 دالة مساعدة لإزالة الحركات من الحرف في الأعلى ليظهر حرفاً كاملاً بدون حركة
  String _getPureLetter(String rawLetter) {
    return rawLetter
        .replaceAll(RegExp(r'[\u064B-\u0652\u0670]'), '')
        .replaceAll('ـ', '')
        .trim();
  }

  Widget _buildLetterImage(String rawImageAsset) {
    if (rawImageAsset.isEmpty) {
      return Container(
        color: Colors.white.withOpacity(0.15),
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined, color: Colors.white70, size: 40),
      );
    }
    return Image.asset(
      'assets/$rawImageAsset',
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('❌ صورة غير موجودة بالحزمة: assets/$rawImageAsset');
        return Container(
          color: Colors.white.withOpacity(0.15),
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image_outlined, color: Colors.white70, size: 40),
        );
      },
    );
  }

  // 🌈 الحرف في الأعلى: مع التحقق من الحروف العالية ورفعها لتجنب الالتصاق بالصورة
  Widget _buildAnimatedLetter(String letterChar, double cardHeight) {
    final pureLetter = _getPureLetter(letterChar);
    
    // التحقق مما إذا كان الحرف ضمن الحروف التي لها امتداد ويلتصق بالصورة
    final bool isTallOrDescenderLetter = ['ج', 'ح', 'خ', 'ع', 'غ'].contains(pureLetter);

    return AnimatedBuilder(
      animation: _colorWaveController,
      builder: (context, child) {
        final t = _colorWaveController.value;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [
                Colors.white,
                Color(0xFFFFF59D),
                Colors.white,
                Color(0xFFFFCCBC),
                Colors.white,
              ],
              stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
              begin: Alignment(-1 + 4 * t, 0),
              end: Alignment(1 + 4 * t, 0),
              tileMode: TileMode.mirror,
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Padding(
        // رفع الحروف المستهدفة للأعلى قليلاً عبر تقليل الهامش السفلي أو إضافة هامش علوي سالب
        padding: EdgeInsets.only(
          top: isTallOrDescenderLetter ? 0.0 : cardHeight * 0.02,
          bottom: isTallOrDescenderLetter ? cardHeight * 0.02 : 0.0,
        ),
        child: Transform.translate(
          offset: Offset(0, isTallOrDescenderLetter ? -8.0 : 0.0), // رفع إضافي دقيق للحروف المذكورة
          child: Text(
            pureLetter,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: cardHeight * (isTallOrDescenderLetter ? 0.28 : 0.32), // تصغير طفيف يحمي من الالتصاق
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }

  // 🎨 تنسيق النص السفلي: الحرفين بالأحمر القاني والشرطة بالأسود
  Widget _buildHighlightedWordAndLetter(String letterChar, String fullWord, double fontSize) {
    if (fullWord.isEmpty) return const SizedBox.shrink();

    String targetChar = fullWord.isNotEmpty ? fullWord[0] : '';
    String remainingChars = fullWord.length > 1 ? fullWord.substring(1) : '';

    // الألوان المطلوبة بدقة
    const Color deepRedColor = Color(0xFFB71C1C); // أحمر قاني بارز
    const Color blackColor = Colors.black;       // أسود للشرطة

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.rtl,
      children: [
        // 1. الحرف المشكول باللون الأحمر القاني
        Text(
          letterChar,
          style: TextStyle(
            fontSize: fontSize * 1.1,
            fontWeight: FontWeight.w900,
            color: deepRedColor,
            shadows: const [
              Shadow(
                blurRadius: 1.5,
                color: Colors.black26,
                offset: Offset(1.0, 1.0),
              ),
            ],
          ),
        ),
        // 2. الشرطة الفاصلة باللون الأسود
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0),
          child: Text(
            '-',
            style: TextStyle(
              fontSize: fontSize * 0.95,
              fontWeight: FontWeight.w900,
              color: blackColor,
            ),
          ),
        ),
        // 3. الكلمة مع تلوين الحرف الأول بالأحمر القاني وباقي الكلمة بالأبيض
        RichText(
          textDirection: TextDirection.rtl,
          text: TextSpan(
            style: TextStyle(
              fontSize: fontSize * 1.1,
              fontWeight: FontWeight.w900,
            ),
            children: [
              TextSpan(
                text: targetChar,
                style: const TextStyle(
                  color: deepRedColor, // الحرف الأول في الكلمة أحمر قاني
                  shadows: [
                    Shadow(
                      blurRadius: 2.0,
                      color: Colors.black26,
                      offset: Offset(1.0, 1.0),
                    ),
                  ],
                ),
              ),
              TextSpan(
                text: remainingChars,
                style: const TextStyle(
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 1.0,
                      color: Colors.black12,
                      offset: Offset(0.5, 0.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF9C4),
        appBar: AppBar(
          title: const Text(
            'حديقة الحروف الناطقة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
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

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TracingScreen(
                            letterData: {
                              'id': letter.id,
                              'letter': letter.letter,
                              'name': letter.name,
                              'word': letter.word,
                              'imageAsset': letter.imageAsset,
                              'audioLetter': letter.audioLetter,
                              'audioWord': letter.audioWord,
                              'colorHex': letter.colorHex,
                            },
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cardHeight = constraints.maxHeight;
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: cardHeight * 0.03, horizontal: 8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // 1. الحرف الكامل في الأعلى مع الرفع الذكي للحروف (ج، ح، خ، ع، غ)
                                    _buildAnimatedLetter(letter.letter, cardHeight),
                                    
                                    SizedBox(height: cardHeight * 0.015),

                                    // 2. صورة الكلمة
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: cardHeight * 0.08),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(14),
                                          child: _buildLetterImage(letter.imageAsset),
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: cardHeight * 0.02),

                                    // 3. النص السفلي: الحرفين بالأحمر القاني والشرطة بالأسود
                                    _buildHighlightedWordAndLetter(
                                      letter.letter, 
                                      letter.word, 
                                      cardHeight * 0.075
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: Material(
                              color: Colors.white.withOpacity(0.25),
                              shape: const CircleBorder(),
                              child: IconButton(
                                icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
                                iconSize: 22,
                                padding: const EdgeInsets.all(6),
                                constraints: const BoxConstraints(),
                                onPressed: () => _playLetterSound(letter.audioLetter),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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