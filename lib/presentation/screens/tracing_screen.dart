import 'package:flutter/material.dart';
import 'dart:ui' as ui;

/// نموذج بيانات مستويات الصعوبة لحرف الألف
class LevelData {
  final String word;
  final String highlightedLetter;
  final String remainingWord;
  final String imagePath;
  final double opacity;

  const LevelData({
    required this.word,
    required this.highlightedLetter,
    required this.remainingWord,
    required this.imagePath,
    required this.opacity,
  });
}

class TracingScreen extends StatefulWidget {
  final Map<String, dynamic> letterData;

  const TracingScreen({Key? key, required this.letterData}) : super(key: key);

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen> {
  // مستويات الصعوبة الثلاثة المعتمدة لحرف الألف
  final List<LevelData> _levels = const [
    LevelData(
      word: 'أَسَدٌ',
      highlightedLetter: 'أَ',
      remainingWord: 'سَدٌ',
      imagePath: 'assets/images/lion.png',
      opacity: 0.70, // المستوى الأول: شفافية إرشادية 70%
    ),
    LevelData(
      word: 'أُرْنُبٌ',
      highlightedLetter: 'أُ',
      remainingWord: 'رْنُبٌ',
      imagePath: 'assets/images/rabbit.png',
      opacity: 0.35, // المستوى الثاني: شفافية متوسطة 35%
    ),
    LevelData(
      word: 'إِبْرِيقٌ',
      highlightedLetter: 'إِ',
      remainingWord: 'بْرِيقٌ',
      imagePath: 'assets/images/teapot.png',
      opacity: 0.12, // المستوى الثالث: شفافية خفيفة 12%
    ),
  ];

  int _currentLevelIndex = 0;
  bool _isChecking = false;

  // تخزين نقاط الرسم للإطارات الثلاثة المتجاورة (0, 1, 2)
  final Map<int, List<Offset?>> _boxPoints = {0: [], 1: [], 2: []};

  void _clearCurrentCanvas() {
    setState(() {
      _boxPoints[0] = [];
      _boxPoints[1] = [];
      _boxPoints[2] = [];
    });
  }

  void _goToNextLevel() {
    if (_currentLevelIndex < _levels.length - 1) {
      setState(() {
        _currentLevelIndex++;
        _clearCurrentCanvas();
      });
    }
  }

  void _goToPreviousLevel() {
    if (_currentLevelIndex > 0) {
      setState(() {
        _currentLevelIndex--;
        _clearCurrentCanvas();
      });
    }
  }

  void _checkProgress() {
    setState(() {
      _isChecking = true;
    });

    int drawnBoxes = 0;
    _boxPoints.forEach((key, points) {
      if (points.any((element) => element != null)) {
        drawnBoxes++;
      }
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });

        final String message = drawnBoxes == 0
            ? 'الرجاء تتبع الحرف داخل الإطارات أولاً!'
            : 'أحسنت يا بطل! أكملت الرسم في $drawnBoxes إطار بنجاح 🎉';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            backgroundColor: drawnBoxes == 0 ? Colors.orange.shade800 : Colors.green.shade700,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    });
  }

  Color _colorFromHex(String hexColor) {
    hexColor = hexColor.replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor';
    }
    return Color(int.parse(hexColor, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final currentLevel = _levels[_currentLevelIndex];
    final Color themeColor = _colorFromHex(widget.letterData['colorHex'] ?? '#FF9800');
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: Text(
          'تتبع حرف الألف - المستوى (${_currentLevelIndex + 1} من ${_levels.length})',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: themeColor,
        elevation: 2,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // تخطيط الشاشة المتجاوب حسب الوضع (Landscape أو Portrait)
              Expanded(
                child: isLandscape
                    ? _buildLandscapeLayout(currentLevel, themeColor)
                    : _buildPortraitLayout(currentLevel, themeColor),
              ),
              const SizedBox(height: 12),
              // شريط الأزرار السفلي الثابت بارتفاع 52px
              _buildControlBar(themeColor),
            ],
          ),
        ),
      ),
    );
  }

  /// تخطيط الوضع الأفقي (Landscape)
  Widget _buildLandscapeLayout(LevelData level, Color themeColor) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        // بطاقة الكلمة والصورة (28% من العرض)
        Expanded(
          flex: 28,
          child: _buildWordAndImageCard(level, themeColor),
        ),
        const SizedBox(width: 12),
        // الإطارات الثلاثة المتجاورة أفقياً (72% من العرض)
        Expanded(
          flex: 72,
          child: _buildTracingFramesRow(level, themeColor),
        ),
      ],
    );
  }

  /// تخطيط الوضع العمودي (Portrait)
  Widget _buildPortraitLayout(LevelData level, Color themeColor) {
    return Column(
      children: [
        // بطاقة الكلمة والصورة في الأعلى
        Expanded(
          flex: 35,
          child: _buildWordAndImageCard(level, themeColor),
        ),
        const SizedBox(height: 12),
        // الإطارات الثلاثة المتجاورة في الأسفل
        Expanded(
          flex: 65,
          child: _buildTracingFramesRow(level, themeColor),
        ),
      ],
    );
  }

  /// بطاقة عرض الكلمة والصورة الإرشادية مع تمييز الحرف والحركة
  Widget _buildWordAndImageCard(LevelData level, Color themeColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: themeColor.withOpacity(0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Image.asset(
              level.imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.image,
                size: 80,
                color: themeColor.withOpacity(0.5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // اسم الكلمة مع تمييز الحرف والحركة باللون الأحمر البارز
          RichText(
            textDirection: TextDirection.rtl,
            text: TextSpan(
              children: [
                TextSpan(
                  text: level.highlightedLetter,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE53935), // أحمر بارز للحرف والحركة
                    fontFamily: 'Cairo',
                  ),
                ),
                TextSpan(
                  text: level.remainingWord,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// صف الإطارات الثلاثة المتجاورة أفقياً بنفس مستوى الشفافية
  Widget _buildTracingFramesRow(LevelData level, Color themeColor) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        for (int i = 0; i < 3; i++) ...[
          Expanded(
            child: _buildSingleTracingFrame(
              boxIndex: i,
              opacity: level.opacity,
              themeColor: themeColor,
            ),
          ),
          if (i < 2) const SizedBox(width: 8),
        ],
      ],
    );
  }

  /// بناء الإطار الطولي الواحد بحجم حرف الألف المعتمد (152px ارتفاع، 26px سُمْك)
  Widget _buildSingleTracingFrame({
    required int boxIndex,
    required double opacity,
    required Color themeColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          children: [
            // خلفية حرف الألف الموجه الإرشادي بارتفاع 152px
            Center(
              child: Opacity(
                opacity: opacity,
                child: SizedBox(
                  height: 400, // 👈 الارتفاع الصافي المعتمد لحرف الألف
                  child: Image.asset(
                    widget.letterData['tracingAsset'] ?? 'assets/images/alif_guide.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return CustomPaint(
                        size: const Size(60, 400),
                        painter: AlifGuideFallbackPainter(strokeWidth: 26),
                      );
                    },
                  ),
                ),
              ),
            ),
            // لوحة الرسم والتتبع فوق الحرف
            GestureDetector(
              onPanUpdate: _isChecking
                  ? null
                  : (details) {
                      RenderBox renderBox = context.findRenderObject() as RenderBox;
                      Offset localPosition = renderBox.globalToLocal(details.globalPosition);
                      setState(() {
                        _boxPoints[boxIndex]!.add(localPosition);
                      });
                    },
              onPanEnd: _isChecking
                  ? null
                  : (details) {
                      setState(() {
                        _boxPoints[boxIndex]!.add(null);
                      });
                    },
              child: CustomPaint(
                painter: TracingPainter(
                  points: _boxPoints[boxIndex] ?? [],
                  strokeColor: const Color(0xFFD84315),
                  strokeWidth: 26.0, // 👈 سُمك الخط الثابت 26px
                ),
                child: Container(color: Colors.transparent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// شريط التحكم السفلي الثابت بارتفاع 52px
  Widget _buildControlBar(Color themeColor) {
    return SizedBox(
      height: 52,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // زر السابق
          ElevatedButton.icon(
            onPressed: _currentLevelIndex > 0 ? _goToPreviousLevel : null,
            icon: const Icon(Icons.arrow_forward, size: 20),
            label: const Text('السابق', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade700,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          // زر مسح
          ElevatedButton.icon(
            onPressed: _isChecking ? null : _clearCurrentCanvas,
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('مسح', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          // زر تحقق
          ElevatedButton.icon(
            onPressed: _isChecking ? null : _checkProgress,
            icon: const Icon(Icons.check_circle, size: 20),
            label: Text(
              _isChecking ? 'جاري...' : 'تحقق',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: themeColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          // زر التالي
          ElevatedButton.icon(
            onPressed: _currentLevelIndex < _levels.length - 1 ? _goToNextLevel : null,
            icon: const Icon(Icons.arrow_back, size: 20),
            label: const Text('التالي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade700,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}

/// رسام خطوط التتبع لأصبع الطفل
class TracingPainter extends CustomPainter {
  final List<Offset?> points;
  final Color strokeColor;
  final double strokeWidth;

  TracingPainter({
    required this.points,
    required this.strokeColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawPoints(ui.PointMode.points, [points[i]!], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant TracingPainter oldDelegate) => true;
}

/// رسام احتياطي لتجسيد حرف الألف في حال لم تتوفر الأصول الخارجية
class AlifGuideFallbackPainter extends CustomPainter {
  final double strokeWidth;
  AlifGuideFallbackPainter({required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.8)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width / 2, 40),
      Offset(size.width / 2, size.height - 10),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}