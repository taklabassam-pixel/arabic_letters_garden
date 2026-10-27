import 'package:flutter/material.dart';
import 'dart:ui' as ui;

/// نموذج بيانات مستويات الصعوبة لكل حرف مع صوره وكلماته المستقلة
class LevelData {
  final String word;
  final String highlightedLetter;
  final String imagePath;
  final double opacity;

  const LevelData({
    required this.word,
    required this.highlightedLetter,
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
  // تعريف المستويات الثلاثة بحيث يستقل كل مستوى بصورته وكلمته وحرفه من ملف البيانات
  late final List<LevelData> _levels = [
    LevelData(
      word: widget.letterData['word'] ?? '',
      highlightedLetter: widget.letterData['letter'] ?? '',
      imagePath: widget.letterData['imageAsset'] ?? '', // المستوى الأول وصورته الخاصة
      opacity: 0.70, 
    ),
    LevelData(
      word: widget.letterData['word2'] ?? '',
      highlightedLetter: widget.letterData['letter'] ?? '',
      imagePath: widget.letterData['imageAsset2'] ?? '', // المستوى الثاني وصورته الخاصة
      opacity: 0.35, 
    ),
    LevelData(
      word: widget.letterData['word3'] ?? '',
      highlightedLetter: widget.letterData['letter'] ?? '',
      imagePath: widget.letterData['imageAsset3'] ?? '', // المستوى الثالث وصورته الخاصة
      opacity: 0.12, 
    ),
  ];

  int _currentLevelIndex = 0;
  bool _isChecking = false;

  // تخزين نقاط الرسم للإطارات الثلاثة المتجاورة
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
    final String letterName = widget.letterData['letterName'] ?? 'الحرف';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: Text(
          'تتبع $letterName - المستوى (${_currentLevelIndex + 1} من ${_levels.length})',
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
              Expanded(
                child: isLandscape
                    ? _buildLandscapeLayout(currentLevel, themeColor)
                    : _buildPortraitLayout(currentLevel, themeColor),
              ),
              const SizedBox(height: 12),
              _buildControlBar(themeColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(LevelData level, Color themeColor) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Expanded(
          flex: 28,
          child: _buildWordAndImageCard(level, themeColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 72,
          child: _buildTracingFramesRow(level, themeColor),
        ),
      ],
    );
  }

  Widget _buildPortraitLayout(LevelData level, Color themeColor) {
    return Column(
      children: [
        Expanded(
          flex: 35,
          child: _buildWordAndImageCard(level, themeColor),
        ),
        const SizedBox(height: 12),
        Expanded(
          flex: 65,
          child: _buildTracingFramesRow(level, themeColor),
        ),
      ],
    );
  }

  /// بطاقة عرض الكلمة والصورة الخاصة بالمستوى الحالي مع مطابقة تامة لملف البيانات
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
              level.imagePath, // 👈 عرض صورة المستوى المحددة بدقة من JSON
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.image,
                size: 80,
                color: themeColor.withOpacity(0.5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            level.word, // 👈 عرض الكلمة الخاصة بهذا المستوى بدقة تامة
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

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

  /// إطار التتبع مع مسار التوجيه المرتبط بملف البيانات وملء الإطار بنسبة 85%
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double targetHeight = constraints.maxHeight * 0.85;

            return Stack(
              children: [
                // خلفية الحرف الموجه الإرشادي المستمَد من tracingAsset في ملف البيانات
                Center(
                  child: Opacity(
                    opacity: opacity,
                    child: SizedBox(
                      height: targetHeight,
                      child: Image.asset(
                        widget.letterData['tracingAsset'] ?? '',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return CustomPaint(
                            size: Size(targetHeight * 0.4, targetHeight),
                            painter: AlifGuideFallbackPainter(strokeWidth: 26),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                // لوحة الرسم والتتبع مع دعم السحب المستمر
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: _isChecking
                      ? null
                      : (details) {
                          setState(() {
                            _boxPoints[boxIndex] ??= [];
                            _boxPoints[boxIndex]!.add(details.localPosition);
                          });
                        },
                  onPanUpdate: _isChecking
                      ? null
                      : (details) {
                          setState(() {
                            _boxPoints[boxIndex] ??= [];
                            _boxPoints[boxIndex]!.add(details.localPosition);
                          });
                        },
                  onPanEnd: _isChecking
                      ? null
                      : (details) {
                          setState(() {
                            _boxPoints[boxIndex] ??= [];
                            _boxPoints[boxIndex]!.add(null);
                          });
                        },
                  child: CustomPaint(
                    painter: TracingPainter(
                      points: _boxPoints[boxIndex] ?? [],
                      strokeColor: const Color(0xFFD84315),
                      strokeWidth: 26.0,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildControlBar(Color themeColor) {
    return SizedBox(
      height: 52,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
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