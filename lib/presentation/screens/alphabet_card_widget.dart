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

class _AlphabetCardWidgetState extends State<AlphabetCardWidget> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  bool _isPlayingSound = false; // متغير لتتبع حالة التشغيل والإضاءة

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // مراقبة انتهاء الصوت لإيقاف حالة الإضاءة
    widget.audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingSound = (state == PlayerState.playing);
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _getPureLetter(String rawLetter) {
    return rawLetter
        .replaceAll(RegExp(r'[\u064B-\u0652\u0670]'), '')
        .replaceAll('ـ', '')
        .trim();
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

  // دالة التشغيل المتتابع (الملف الأول + فاصل 0.7 ثانية + الملف الثاني)
Future<void> _playCombinedAudio(String firstPath, String secondPath) async {
    debugPrint("🎙️ [AudioFlow] Start playing. First: $firstPath, Second: $secondPath");

    if (firstPath.isEmpty) {
      debugPrint("❌ [AudioFlow] First path is empty!");
      return;
    }
    
    try {
      // 1. إيقاف أي صوت قيد التشغيل حالياً
      await widget.audioPlayer.stop();

      // 2. تفعيل التوهج المضيء
      setState(() {
        _isPlayingSound = true;
      });

      // 3. تشغيل الملف الصوتي الأول
      debugPrint("▶️ [AudioFlow] Playing first audio...");
      await widget.audioPlayer.play(AssetSource(firstPath));

      // 4. الانتظار حتى ينتهي الملف الأول تماماً
      await widget.audioPlayer.onPlayerComplete.first;
      debugPrint("✅ [AudioFlow] First audio finished!");

      // 5. التحقق مما إذا كان الملف الثاني موجوداً
      if (secondPath.isNotEmpty) {
        debugPrint("⏳ [AudioFlow] Waiting 0.7 seconds before second audio...");
        await Future.delayed(const Duration(milliseconds: 700));

        debugPrint("▶️ [AudioFlow] Playing second audio: $secondPath");
        await widget.audioPlayer.play(AssetSource(secondPath));
        
        // الانتظار حتى ينتهي الملف الثاني أيضاً
        await widget.audioPlayer.onPlayerComplete.first;
        debugPrint("✅ [AudioFlow] Second audio finished!");
      } else {
        debugPrint("⚠️ [AudioFlow] Second path is empty, skipped!");
      }
    } catch (e) {
      debugPrint("❌ [AudioFlow Error]: $e");
    } finally {
      debugPrint("🛑 [AudioFlow] Ending sequence, stopping glow.");
      if (mounted) {
        setState(() {
          _isPlayingSound = false;
        });
      }
    }
  }

  // دالة بناء وعرض صورة الحرف
  Widget _buildLetterImage(String rawImageAsset) {
    if (rawImageAsset.isEmpty) {
      return Container(
        color: Colors.white,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 40),
      );
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ShaderMask(
          shaderCallback: (Rect bounds) {
            return const LinearGradient(
              colors: [Colors.white, Colors.white],
            ).createShader(bounds);
          },
          blendMode: BlendMode.dstOver,
          child: Container(
            color: Colors.white,
            child: Image.asset(
              'assets/$rawImageAsset',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('❌ صورة غير موجودة بالحزمة: assets/$rawImageAsset');
                return Container(
                  color: Colors.white,
                  alignment: Alignment.center,
                  child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 40),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLetter(String letterChar, double cardHeight) {
    final pureLetter = _getPureLetter(letterChar);
    final double targetFontSize = cardHeight * 0.24;
    final double containerHeight = cardHeight * 0.28;

    double topPadding = containerHeight * 0.1; 
    final List<String> descendingLetters = ['م','ي', 'ج', 'ح', 'خ', 'ع', 'غ'];
    if (descendingLetters.contains(pureLetter)) {
      topPadding = containerHeight * 0.005; 
    }

    return SizedBox(
      height: containerHeight,
      child: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: ScaleTransition(
          scale: _pulseAnimation,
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
      ),
    );
  }

  Widget _buildHighlightedWordAndLetter(String letterChar, String fullWord, double fontSize) {
    if (fullWord.isEmpty) return const SizedBox.shrink();

    String targetChar = fullWord.isNotEmpty ? fullWord[0] : '';
    String remainingChars = fullWord.length > 1 ? fullWord.substring(1) : '';

    final Color activeWordColor = _isPlayingSound ? const Color(0xFFFFEB3B) : const Color(0xFFB71C1C);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.rtl,
      children: [
        Text(
          letterChar,
          style: TextStyle(
            fontSize: fontSize * 1.1,
            fontWeight: FontWeight.w900,
            color: activeWordColor,
            shadows: [
              Shadow(
                blurRadius: _isPlayingSound ? 6.0 : 1.5,
                color: _isPlayingSound ? Colors.yellow : Colors.black26,
                offset: const Offset(1.0, 1.0),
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
              color: Colors.black,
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
                style: TextStyle(
                  color: activeWordColor,
                  shadows: [
                    Shadow(
                      blurRadius: _isPlayingSound ? 6.0 : 2.0,
                      color: _isPlayingSound ? Colors.yellow : Colors.black26,
                      offset: const Offset(1.0, 1.0),
                    ),
                  ],
                ),
              ),
              TextSpan(
                text: remainingChars,
                style: TextStyle(
                  color: _isPlayingSound ? Colors.white : Colors.white,
                  shadows: const [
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: _isPlayingSound
              ? [Colors.yellow, Colors.orangeAccent, Colors.white, Colors.amber, Colors.yellow]
              : const [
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
            color: _isPlayingSound ? Colors.yellow.withOpacity(0.8) : Colors.black.withOpacity(0.3),
            blurRadius: _isPlayingSound ? 20 : 10,
            spreadRadius: _isPlayingSound ? 4 : 0,
            offset: const Offset(0, 6),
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
                        // 1. الضغط على الحرف الكبير -> تشغيل صوت اسم الحرف
                        GestureDetector(
                          onTap: () => _playSound(widget.letter.audioName),
                          child: Container(
                            color: Colors.transparent,
                            child: _buildAnimatedLetter(widget.letter.letter, cardHeight),
                          ),
                        ),
                        
                        // 2. الصورة مع خلفية بيضاء ونبضة مستمرة وتوهج مضيء
                        SizedBox(
                          height: cardHeight * 0.38,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: cardHeight * 0.05),
                            child: GestureDetector(
                              onTap: () {
                                // تشغيل الملف الأول + فاصل 0.7 ثانية + الملف الثاني (التجريبي حالياً)
                                _playCombinedAudio(
                                  widget.letter.combinedAudio, // الملف الأول
                                  widget.letter.secondAudio,  // الملف الثاني التجريبي
                                );
                              },
                              child: ScaleTransition(
                                scale: _pulseAnimation,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: _isPlayingSound
                                        ? [
                                            const BoxShadow(
                                              color: Colors.yellowAccent,
                                              blurRadius: 15,
                                              spreadRadius: 3,
                                            )
                                          ]
                                        : [],
                                   ),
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
              // 3. زر القلم للتتبع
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
                              'haraka': widget.letter.haraka,
                              'imageAsset': widget.letter.imageAsset,
                              'word2': widget.letter.word2,
                              'imageAsset2': widget.letter.imageAsset2,
                              'word3': widget.letter.word3,
                              'imageAsset3': widget.letter.imageAsset3,
                              'audioLetter': widget.letter.audioName,
                              'audioWord': widget.letter.combinedAudio,
                              'tracingAsset': widget.letter.tracingAsset,
                              'colorHex': widget.letter.colorHex,
                              'svgPath': widget.letter.svgPath,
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