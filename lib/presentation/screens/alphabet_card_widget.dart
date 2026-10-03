import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'tracing_screen.dart';

class AlphabetCardWidget extends StatefulWidget {
  final dynamic letter;
  final Color cardColor;
  final AudioPlayer audioPlayer;
  final AnimationController colorWaveController;

  const AlphabetCardWidget({
    Key? key,
    required this.letter,
    required this.cardColor,
    required this.audioPlayer,
    required this.colorWaveController,
  }) : super(key: key);

  @override
  State<AlphabetCardWidget> createState() => _AlphabetCardWidgetState();
}

class _AlphabetCardWidgetState extends State<AlphabetCardWidget> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // إعداد أنيميشن النبض (تتكرر باستمرار وتستغرق ثانية واحدة للنبضة الواحدة)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _playSound(String assetPath) async {
    if (assetPath.isEmpty) return;
    try {
      await widget.audioPlayer.stop();
      await widget.audioPlayer.play(AssetSource(assetPath));
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }

  Future<void> _playCombinedAudio(String combinedPath) async {
    if (combinedPath.isEmpty) return;
    try {
      await widget.audioPlayer.stop();
      await widget.audioPlayer.play(AssetSource(combinedPath));
    } catch (e) {
      debugPrint("Error playing combined sound: $e");
    }
  }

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

  Widget _buildAnimatedLetter(String letterChar, double cardHeight) {
    final pureLetter = _getPureLetter(letterChar);
    final double targetFontSize = cardHeight * 0.24;
    final double containerHeight = cardHeight * 0.28;

    double topPadding = containerHeight * 0.1; 
    final List<String> descendingLetters = ['ي', 'ج', 'ح', 'خ', 'ع', 'غ'];
    if (descendingLetters.contains(pureLetter)) {
      topPadding = containerHeight * 0.005; 
    }

    return SizedBox(
      height: containerHeight,
      child: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: AnimatedBuilder(
          animation: widget.colorWaveController,
          builder: (context, child) {
            final t = widget.colorWaveController.value;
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
          child: Text(
            pureLetter,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: targetFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedWordAndLetter(String letterChar, String fullWord, double fontSize) {
    if (fullWord.isEmpty) return const SizedBox.shrink();

    String targetChar = fullWord.isNotEmpty ? fullWord[0] : '';
    String remainingChars = fullWord.length > 1 ? fullWord.substring(1) : '';

    const Color deepRedColor = Color(0xFFB71C1C);
    const Color blackColor = Colors.black;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.rtl,
      children: [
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
                  color: deepRedColor,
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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFD700),
            Color(0xFFFFA500),
            Color(0xFFFFF8DC),
            Color(0xFFB8860B),
            Color(0xFFFFD700),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.4),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Container(
          decoration: BoxDecoration(
            color: widget.cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardHeight = constraints.maxHeight;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // 1. الضغط على الحرف الكبير -> تشغيل صوت اسم الحرف (nameAudio)
                        GestureDetector(
                          onTap: () => _playSound(widget.letter.nameAudio),
                          child: Container(
                            color: Colors.transparent,
                            child: _buildAnimatedLetter(widget.letter.letter, cardHeight),
                          ),
                        ),
                        
                        // 2. الصورة مع تأثير النبض (Pulse) عند الضغط عليها يتم تشغيل الصوت المدمج (combinedAudio)
                        SizedBox(
                          height: cardHeight * 0.38,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: cardHeight * 0.05),
                            child: GestureDetector(
                              onTap: () => _playCombinedAudio(widget.letter.combinedAudio),
                              child: ScaleTransition(
                                scale: _pulseAnimation,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: _buildLetterImage(widget.letter.imageAsset),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          height: cardHeight * 0.16,
                          child: Center(
                            child: _buildHighlightedWordAndLetter(
                              widget.letter.letter, 
                              widget.letter.word, 
                              cardHeight * 0.075
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              // 3. زر القلم السفلي (اليسار) -> الانتقال لشاشة التتبع
              Positioned(
                bottom: 6,
                left: 6,
                child: Material(
                  color: Colors.white.withOpacity(0.3),
                  shape: const CircleBorder(),
                  child: IconButton(
                    icon: const Icon(Icons.edit_rounded, color: Colors.white),
                    iconSize: 22,
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TracingScreen(
                            letterData: {
                              'id': widget.letter.id,
                              'letter': widget.letter.letter,
                              'name': widget.letter.name,
                              'word': widget.letter.word,
                              'imageAsset': widget.letter.imageAsset,
                              'audioLetter': widget.letter.nameAudio,
                              'audioWord': widget.letter.combinedAudio,
                              'colorHex': widget.letter.colorHex,
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}