import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart'; // 🎵 مكتبة الصوتيات المستقلة لكل بطاقة
import 'package:confetti/confetti.dart';  
import '../../letter_paths/arabic_letter_paths.dart';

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

/// 📐 محرك تقييم التتبع الهندسي الدقيق والمضبوط
class TracingEvaluationEngine {
  static List<Offset> extractWaypoints(ui.Path path, {int sampleCount = 35}) {
    List<Offset> waypoints = [];
    for (ui.PathMetric metric in path.computeMetrics()) {
      double totalLength = metric.length;
      for (int i = 0; i <= sampleCount; i++) {
        double distance = (totalLength / sampleCount) * i;
        ui.Tangent? tangent = metric.getTangentForOffset(distance);
        if (tangent != null) {
          waypoints.add(tangent.position);
        }
      }
    }
    return waypoints;
  }

static bool validateStrokePath({
    required List<Offset?> userPoints,
    required List<Offset> waypoints,
    required double maxAllowedDeviation,
  }) {
    List<Offset> activePoints = userPoints.whereType<Offset>().toList();

    if (activePoints.length < 12 || waypoints.isEmpty) {
      debugPrint(
        '⚠️ [TracingEval] محاولة غير مكتملة: activePoints=${activePoints.length}, waypoints=${waypoints.length}',
      );
      return false;
    }

    final Set<int> visitedWaypointIndices = <int>{};
    int maxWaypointIndex = 0;
    int outOfBoundsPoints = 0;
    int? previousMatchedIndex;

    for (Offset userPoint in activePoints) {
      double bestDistance = double.infinity;
      int bestIndex = -1;

      for (int i = 0; i < waypoints.length; i++) {
        double distance = (userPoint - waypoints[i]).distance;
        if (distance < bestDistance) {
          bestDistance = distance;
          bestIndex = i;
        }
      }

      if (bestIndex != -1 && bestDistance <= maxAllowedDeviation) {
        visitedWaypointIndices.add(bestIndex);

        // وصل الفهارس المتقاربة في نفس المقطع عند التحرك السريع
        if (previousMatchedIndex != null &&
            (bestIndex - previousMatchedIndex).abs() <= 12) {
          final int start = previousMatchedIndex < bestIndex
              ? previousMatchedIndex
              : bestIndex;
          final int end = previousMatchedIndex > bestIndex
              ? previousMatchedIndex
              : bestIndex;
          for (int idx = start; idx <= end; idx++) {
            visitedWaypointIndices.add(idx);
          }
        }

        previousMatchedIndex = bestIndex;
        if (bestIndex > maxWaypointIndex) {
          maxWaypointIndex = bestIndex;
        }
      } else {
        previousMatchedIndex = null;
        outOfBoundsPoints++;
      }
    }

    double coverageRatio = visitedWaypointIndices.length / waypoints.length;
    double requiredCoverageRatio = 0.25;
    double deviationRatio = outOfBoundsPoints / activePoints.length;
    double maxAllowedDeviationRatio = 0.30;

    bool hasCompletedPath = coverageRatio >= requiredCoverageRatio;
    bool hasValidDeviation = deviationRatio <= maxAllowedDeviationRatio;
    bool isValid = hasCompletedPath && hasValidDeviation;

    debugPrint(
      '📊 [TracingEval] النتيجة=${isValid ? "✅ ناجح" : "❌ فاشل"} | '
      'التغطية=${(coverageRatio * 100).toStringAsFixed(1)}% '
      '(مطلوب ≥ ${(requiredCoverageRatio * 100).toStringAsFixed(0)}%, '
      'visited=${visitedWaypointIndices.length}/${waypoints.length}, '
      'maxIdx=$maxWaypointIndex) | '
      'الانحراف=${(deviationRatio * 100).toStringAsFixed(1)}% '
      '(حد ≤ ${(maxAllowedDeviationRatio * 100).toStringAsFixed(0)}%, '
      'out=$outOfBoundsPoints/${activePoints.length}, '
      'tol=${maxAllowedDeviation.toStringAsFixed(1)})',
    );

    return isValid;
  }
}

class TracingScreen extends StatefulWidget {
  final Map<String, dynamic> letterData;
  final VoidCallback? onSuccessAudioPlayed; // 👈 1. استقبال دالة إحصاء نجاح التتبع من HomeScreen

  const TracingScreen({
    Key? key, 
    required this.letterData,
    this.onSuccessAudioPlayed, // تمريرها هنا
  }) : super(key: key);

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen> {
  late final List<LevelData> _levels = [
    LevelData(
      word: widget.letterData['word'] ?? '',
      highlightedLetter: widget.letterData['letter'] ?? '',
      imagePath: widget.letterData['imageAsset'] ?? '',
      opacity: 0.70, 
    ),
    LevelData(
      word: widget.letterData['word2'] ?? '',
      highlightedLetter: widget.letterData['letter'] ?? '',
      imagePath: widget.letterData['imageAsset2'] ?? '',
      opacity: 0.35, 
    ),
    LevelData(
      word: widget.letterData['word3'] ?? '',
      highlightedLetter: widget.letterData['letter'] ?? '',
      imagePath: widget.letterData['imageAsset3'] ?? '',
      opacity: 0.12, 
    ),
  ];

  int _currentLevelIndex = 0;

  // الخرائط لتخزين بيانات كل مستوى وكل بطاقة بشكل مستقل تماماً
  final Map<int, Map<int, List<Offset?>>> _levelsPoints = {
    0: {0: [], 1: [], 2: []},
    1: {0: [], 1: [], 2: []},
    2: {0: [], 1: [], 2: []},
  };

  final Map<int, Map<int, int>> _levelsStatus = {
    0: {0: 0, 1: 0, 2: 0},
    1: {0: 0, 1: 0, 2: 0},
    2: {0: 0, 1: 0, 2: 0},
  };

  final Map<int, Map<int, bool>> _levelsChecking = {
    0: {0: false, 1: false, 2: false},
    1: {0: false, 1: false, 2: false},
    2: {0: false, 1: false, 2: false},
  };

  final Map<int, Map<int, Size>> _levelsActualSizes = {
    0: {},
    1: {},
    2: {},
  };

  // 🎵 مشغل الصوتيات ومتحكم الاحتفال للبطاقات
  late final AudioPlayer _audioPlayer;
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _confettiController = ConfettiController(duration: const Duration(milliseconds: 1500));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _clearBox(int levelIndex, int boxIndex) {
    setState(() {
      _levelsPoints[levelIndex]?[boxIndex] = [];
      _levelsStatus[levelIndex]?[boxIndex] = 0;
    });
  }

  void _goToNextLevel() {
    if (_currentLevelIndex < _levels.length - 1) {
      setState(() {
        _currentLevelIndex++;
      });
    }
  }

  void _goToPreviousLevel() {
    if (_currentLevelIndex > 0) {
      setState(() {
        _currentLevelIndex--;
      });
    }
  }

  /// 🔬 تحقق مستقل تماماً لكل بطاقة مع تفعيل الصوت والاحتفال عند النجاح
  void _checkSpecificBox(int levelIndex, int boxIndex) async {
    setState(() {
      _levelsChecking[levelIndex]?[boxIndex] = true;
    });

    final List<Offset?> userPoints = _levelsPoints[levelIndex]?[boxIndex] ?? [];
    final Size actualBoxSize = _levelsActualSizes[levelIndex]?[boxIndex] ?? const Size(200, 300);

    final String currentLetterKey = widget.letterData['letter'] ?? 'أ';
    final ui.Path referenceLetterPath = ArabicLetterPaths.getPathForLetter(currentLetterKey, actualBoxSize);

    final List<Offset> waypoints = TracingEvaluationEngine.extractWaypoints(referenceLetterPath, sampleCount: 40);

    bool isSuccess = TracingEvaluationEngine.validateStrokePath(
      userPoints: userPoints,
      waypoints: waypoints,
      maxAllowedDeviation: 80.0, 
    );

    Future.delayed(const Duration(milliseconds: 400), () async {
      if (mounted) {
        setState(() {
          _levelsChecking[levelIndex]?[boxIndex] = false;
          _levelsStatus[levelIndex]?[boxIndex] = isSuccess ? 1 : 2;
        });

       if (isSuccess) {
  try {
    await _audioPlayer.play(AssetSource('audio/success.mp3'));
    
    // 🔍 حقن تتبع للكونسول
    debugPrint("🎵 [TracingScreen] تم تشغيل صوت النجاح success.mp3 بنجاح!");

    // إبلاغ الـ HomeScreen
    if (widget.onSuccessAudioPlayed != null) {
      debugPrint("📤 [TracingScreen] يتم الآن إرسال إشارة 'correct' إلى HomeScreen...");
      widget.onSuccessAudioPlayed!();
    } else {
      debugPrint("⚠️ [TracingScreen] تنبيه: onSuccessAudioPlayed غير معرف (null)!");
    }

  } catch (e) {
    debugPrint("❌ [TracingScreen] خطأ في تشغيل صوت النجاح: $e");
  }
  _confettiController.play();
} else {
          try {
            await _audioPlayer.play(AssetSource('audio/wrong.mp3'));
          } catch (e) {
            debugPrint("Error playing fail sound: $e");
          }
        }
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
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
        ),
        centerTitle: true,
        backgroundColor: themeColor,
        elevation: 2,
      ),
      body: SafeArea(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Expanded(
                    child: isLandscape
                        ? _buildLandscapeLayout(currentLevel, themeColor)
                        : _buildPortraitLayout(currentLevel, themeColor),
                  ),
                  const SizedBox(height: 12),
                  _buildMainControlBar(themeColor),
                ],
              ),
            ),
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ],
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
          Text(
            level.word,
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
            child: _buildSingleTracingCardWithItsOwnButtons(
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

  Widget _buildSingleTracingCardWithItsOwnButtons({
    required int boxIndex,
    required double opacity,
    required Color themeColor,
  }) {
    int levelIdx = _currentLevelIndex;
    int status = _levelsStatus[levelIdx]?[boxIndex] ?? 0;
    bool isCheckingBox = _levelsChecking[levelIdx]?[boxIndex] ?? false;

    Color frameBorderColor = themeColor;
    if (status == 1) frameBorderColor = Colors.green;
    if (status == 2) frameBorderColor = Colors.red;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: frameBorderColor, width: status != 0 ? 3.5 : 2.5),
        boxShadow: [
          BoxShadow(
            color: frameBorderColor.withOpacity(0.12),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _levelsActualSizes[levelIdx]?[boxIndex] = Size(constraints.maxWidth, constraints.maxHeight);
                    final double targetHeight = constraints.maxHeight * 0.85;

                    return Stack(
                      children: [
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
                                    painter: AlifGuideFallbackPainter(strokeWidth: 9.0),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanStart: isCheckingBox
                              ? null
                              : (details) {
                                  setState(() {
                                    _levelsPoints[levelIdx]?[boxIndex] ??= [];
                                    _levelsPoints[levelIdx]?[boxIndex]!.add(details.localPosition);
                                    _levelsStatus[levelIdx]?[boxIndex] = 0;
                                  });
                                },
                          onPanUpdate: isCheckingBox
                              ? null
                              : (details) {
                                  setState(() {
                                    _levelsPoints[levelIdx]?[boxIndex] ??= [];
                                    _levelsPoints[levelIdx]?[boxIndex]!.add(details.localPosition);
                                  });
                                },
                          onPanEnd: isCheckingBox
                              ? null
                              : (details) {
                                  setState(() {
                                    _levelsPoints[levelIdx]?[boxIndex] ??= [];
                                    _levelsPoints[levelIdx]?[boxIndex]!.add(null);
                                  });
                                },
                          child: CustomPaint(
                            painter: TracingPainter(
                              points: _levelsPoints[levelIdx]?[boxIndex] ?? [],
                              strokeColor: status == 1 ? Colors.green.shade700 : (status == 2 ? Colors.red.shade700 : const Color(0xFFD84315)),
                              strokeWidth: 12.0,
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                        if (status != 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                              decoration: BoxDecoration(
                                color: status == 1 ? Colors.green.withOpacity(0.9) : Colors.red.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status == 1 ? 'ممتاز!' : 'حاول مجدداً',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isCheckingBox ? null : () => _checkSpecificBox(levelIdx, boxIndex),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      minimumSize: const Size(0, 32),
                    ),
                    child: Text(
                      isCheckingBox ? '...' : 'تحقق',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isCheckingBox ? null : () => _clearBox(levelIdx, boxIndex),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade800,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'مسح',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainControlBar(Color themeColor) {
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton.icon(
            onPressed: _currentLevelIndex > 0 ? _goToPreviousLevel : null,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('المستوى السابق', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade700,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Text(
            'المستوى ${_currentLevelIndex + 1} من ${_levels.length}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Cairo'),
          ),
          ElevatedButton.icon(
            onPressed: _currentLevelIndex < _levels.length - 1 ? _goToNextLevel : null,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('المستوى التالي', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade700,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
  bool shouldRepaint(covariant AlifGuideFallbackPainter oldDelegate) => false;
}