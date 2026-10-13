import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:ui' as ui;

const double kGuideFontSize = 75; 
const double kCellSize = 14.0;
const int kMatchAlphaThreshold = 50;
const double kGuideStrokeWidth = 1.0;
const double kTrueLetterStrokeWidth = 6.0;
const int kTouchToleranceRadius = 0;
const double kMatchThresholdPercent = 80.0;
const Duration kCheckStepDelay = Duration(milliseconds: 700);

const double kBaselineFraction = 2 / 3;

Offset computeBaselineOffset(TextPainter painter, Size size) {
  final baselineY = size.height * kBaselineFraction;
  final distanceToBaseline = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  final dy = baselineY - distanceToBaseline;
  final dx = (size.width - painter.width) / 2;
  return Offset(dx, dy);
}

TextPainter buildGuideTextPainter(String letter, {Color color = Colors.black, double strokeWidth = kGuideStrokeWidth}) {
  final outlinePaint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..strokeJoin = StrokeJoin.round;

  final painter = TextPainter(
    text: TextSpan(
      text: letter,
      style: TextStyle(
        fontSize: kGuideFontSize,
        fontWeight: FontWeight.bold,
        foreground: outlinePaint,
      ),
    ),
    textDirection: TextDirection.rtl,
  );
  painter.layout();
  return painter;
}

class TracingScreen extends StatefulWidget {
  final Map<String, dynamic> letterData;

  const TracingScreen({super.key, required this.letterData});

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen> with SingleTickerProviderStateMixin {
  static const int kRows = 3;
  static const int kColsPerRow = 3;
  static const int kTotalBoxes = kRows * kColsPerRow;

  final List<List<Offset?>> _boxPoints = List.generate(kTotalBoxes, (_) => []);
  final List<Set<int>> _boxCoveredCells = List.generate(kTotalBoxes, (_) => <int>{});
  final List<bool?> _boxResults = List.generate(kTotalBoxes, (_) => null);

  final AudioPlayer _audioPlayer = AudioPlayer();
  late AnimationController _arrowController;

  final Map<int, Set<int>> _letterCellsMap = {};
  final Map<int, Size?> _maskedSizeMap = {};
  bool _isComputingMask = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    // متحكم حركة السهم الديناميكي
    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _arrowController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  int _cellKey(int row, int col) => row * 100000 + col;

  Future<void> _computeLetterMask(Size size, String letter, int boxIndex) async {
    if (size.width <= 0 || size.height <= 0 || _isComputingMask) return;
    _isComputingMask = true;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final textPainter = buildGuideTextPainter(letter, strokeWidth: kTrueLetterStrokeWidth);
    final offset = computeBaselineOffset(textPainter, size);
    textPainter.paint(canvas, offset);

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.ceil(), size.height.ceil());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    final height = image.height;
    image.dispose();

    if (byteData == null || !mounted) {
      _isComputingMask = false;
      return;
    }

    final pixels = byteData.buffer.asUint8List();
    final Set<int> cells = {};

    for (int y = 0; y < height; y += 2) {
      for (int x = 0; x < width; x += 2) {
        final index = (y * width + x) * 4;
        final alpha = pixels[index + 3];
        if (alpha > kMatchAlphaThreshold) {
          final row = (y / kCellSize).floor();
          final col = (x / kCellSize).floor();
          cells.add(_cellKey(row, col));
        }
      }
    }

    if (!mounted) {
      _isComputingMask = false;
      return;
    }
    setState(() {
      _letterCellsMap[boxIndex] = cells;
      _maskedSizeMap[boxIndex] = size;
      _isComputingMask = false;
    });
  }

  void _registerTouch(int boxIndex, Offset point) {
    final centerRow = (point.dy / kCellSize).floor();
    final centerCol = (point.dx / kCellSize).floor();
    for (int dr = -kTouchToleranceRadius; dr <= kTouchToleranceRadius; dr++) {
      for (int dc = -kTouchToleranceRadius; dc <= kTouchToleranceRadius; dc++) {
        _boxCoveredCells[boxIndex].add(_cellKey(centerRow + dr, centerCol + dc));
      }
    }
  }

  Future<void> _playSound(String soundType) async {
    try {
      String fileName = soundType == 'success' ? 'audio/success.mp3' : 'audio/wrong.mp3';
      await _audioPlayer.play(AssetSource(fileName));
    } catch (e) {
      debugPrint("Audio error: $e");
    }
  }

  double _percentageFor(int boxIndex) {
    final letterCells = _letterCellsMap[boxIndex] ?? {};
    if (letterCells.isEmpty) return 0;
    final matched = _boxCoveredCells[boxIndex].intersection(letterCells).length;
    return (matched / letterCells.length) * 100;
  }

  Future<void> _checkAllBoxes() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    for (int i = 0; i < kTotalBoxes; i++) {
      final percentage = _percentageFor(i);
      final passed = percentage >= kMatchThresholdPercent;

      if (!mounted) return;
      setState(() {
        _boxResults[i] = passed;
      });

      await _playSound(passed ? 'success' : 'wrong');
      await Future.delayed(kCheckStepDelay);
    }

    if (!mounted) return;
    setState(() => _isChecking = false);

    final passedCount = _boxResults.where((r) => r == true).length;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'انتهى التحقق: $passedCount من $kTotalBoxes صحيحة ✅',
          textDirection: TextDirection.rtl,
        ),
        backgroundColor: Colors.blueGrey,
      ),
    );
  }

  void _clearAll() {
    setState(() {
      for (int i = 0; i < kTotalBoxes; i++) {
        _boxPoints[i].clear();
        _boxCoveredCells[i].clear();
        _boxResults[i] = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final String letter = widget.letterData['letter'] ?? '';
    final String name = widget.letterData['name'] ?? '';
    final String primaryWord = widget.letterData['word'] ?? '';
    final String rawImageAsset = widget.letterData['imageAsset'] ?? '';
    final String colorHex = widget.letterData['colorHex'] ?? '#FF5722';
    final Color themeColor = _colorFromHex(colorHex);

    final List<Map<String, String>> rowExamples = [
      {
        'word': primaryWord,
        'image': rawImageAsset.isNotEmpty ? 'assets/$rawImageAsset' : '',
      },
      {
        'word': widget.letterData['word2'] ?? primaryWord,
        'image': widget.letterData['imageAsset2'] != null ? 'assets/${widget.letterData['imageAsset2']}' : (rawImageAsset.isNotEmpty ? 'assets/$rawImageAsset' : ''),
      },
      {
        'word': widget.letterData['word3'] ?? primaryWord,
        'image': widget.letterData['imageAsset3'] != null ? 'assets/${widget.letterData['imageAsset3']}' : (rawImageAsset.isNotEmpty ? 'assets/$rawImageAsset' : ''),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('تتبع الحرف: $name', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (int row = 0; row < kRows; row++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Container(
                              width: 95,
                              margin: const EdgeInsets.only(left: 12),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: themeColor.withOpacity(0.5), width: 2),
                                boxShadow: [
                                  BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 3, spreadRadius: 1),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: rowExamples[row]['image']!.isNotEmpty
                                        ? Image.asset(
                                            rowExamples[row]['image']!,
                                            fit: BoxFit.contain,
                                            errorBuilder: (context, error, stackTrace) =>
                                                const Icon(Icons.image, size: 30, color: Colors.grey),
                                          )
                                        : const Icon(Icons.image, size: 30, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    rowExamples[row]['word']!,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            for (int col = 0; col < kColsPerRow; col++)
                              Expanded(
                                child: _buildTracingBox(
                                  index: row * kColsPerRow + col,
                                  guideLevel: row,
                                  letter: letter,
                                  themeColor: themeColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isChecking ? null : _clearAll,
                  icon: const Icon(Icons.refresh),
                  label: const Text('مسح الكل', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isChecking ? null : _checkAllBoxes,
                  icon: _isChecking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle),
                  label: Text(_isChecking ? 'جاري التحقق...' : 'تحقق من الرسم', style: const TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTracingBox({
    required int index,
    required int guideLevel,
    required String letter,
    required Color themeColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeColor, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 4, spreadRadius: 1),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);

                if (_maskedSizeMap[index] != canvasSize && !_isComputingMask) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _computeLetterMask(canvasSize, letter, index);
                  });
                }

                return GestureDetector(
                  onPanUpdate: _isChecking
                      ? null
                      : (details) {
                          setState(() {
                            _boxPoints[index].add(details.localPosition);
                          });
                          _registerTouch(index, details.localPosition);
                        },
                  onPanEnd: _isChecking
                      ? null
                      : (details) {
                          setState(() {
                            _boxPoints[index].add(null);
                          });
                        },
                  child: CustomPaint(
                    painter: NotebookLetterPainter(
                      points: _boxPoints[index],
                      strokeColor: themeColor,
                      guideLetter: letter,
                      guideLevel: guideLevel,
                      letterCells: _letterCellsMap[index] ?? {},
                      coveredCells: _boxCoveredCells[index],
                      animationValue: _arrowController.value,
                      repaint: _arrowController,
                    ),
                    size: canvasSize,
                  ),
                );
              },
            ),
          ),
          if (_boxResults[index] != null)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 2)],
                ),
                child: Icon(
                  _boxResults[index]! ? Icons.check_circle : Icons.cancel,
                  color: _boxResults[index]! ? Colors.green : Colors.red,
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _colorFromHex(String hexColor) {
    hexColor = hexColor.replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor';
    }
    return Color(int.parse(hexColor, radix: 16));
  }
}

class NotebookLetterPainter extends CustomPainter {
  final List<Offset?> points;
  final Color strokeColor;
  final String guideLetter;
  final int guideLevel; 
  final Set<int> letterCells;
  final Set<int> coveredCells;
  final double animationValue;

  NotebookLetterPainter({
    required this.points,
    required this.strokeColor,
    required this.guideLetter,
    required this.guideLevel,
    required this.letterCells,
    required this.coveredCells,
    required this.animationValue,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    Paint linePaint = Paint()
      ..color = Colors.blue.withOpacity(0.2)
      ..strokeWidth = 1;

    double spacing = size.height / 3;
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    switch (guideLevel) {
      case 0:
        _paintBaselineDash(canvas, size, kDashOpacityFaint);
        _paintFullGuide(canvas, size);
        _paintAnimatedArrow(canvas, size); // رسم السهم المتحرك في المستوى السهل
        break;
      case 1:
        _paintBaselineDash(canvas, size, kDashOpacityFaint);
        _paintHalfGuide(canvas, size);
        break;
      default:
        _paintBaselineDash(canvas, size, kDashOpacityClear);
    }

    Paint userPaint = Paint()
      ..color = strokeColor
      ..isAntiAlias = true
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, userPaint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawPoints(ui.PointMode.points, [points[i]!], userPaint);
      }
    }
  }

  void _paintFullGuide(Canvas canvas, Size size) {
    final textPainter = buildGuideTextPainter(guideLetter, color: Colors.grey.withOpacity(0.4));
    final offset = computeBaselineOffset(textPainter, size);
    textPainter.paint(canvas, offset);
  }

  void _paintHalfGuide(Canvas canvas, Size size) {
    final textPainter = buildGuideTextPainter(guideLetter, color: Colors.grey.withOpacity(0.4));
    final offset = computeBaselineOffset(textPainter, size);

    final visibleRect = Rect.fromLTWH(
      0,
      offset.dy + textPainter.height / 2,
      size.width,
      textPainter.height / 2,
    );

    canvas.save();
    canvas.clipRect(visibleRect);
    textPainter.paint(canvas, offset);
    canvas.restore();
  }

  // رسم السهم المتحرك بلون داكن لإرشاد الطفل عبر مسار الحرف
  void _paintAnimatedArrow(Canvas canvas, Size size) {
    final textPainter = buildGuideTextPainter(guideLetter);
    final offset = computeBaselineOffset(textPainter, size);

    // حساب نقطة البداية والنهاية التقريبية لمرور السهم داخل الحرف
    final startY = offset.dy + (textPainter.height * 0.2);
    final endY = offset.dy + (textPainter.height * 0.8);
    final currentX = offset.dx + (textPainter.width / 2);
    
    // تحريك إحداثيات Y بناءً على قيمة الـ animation (0.0 إلى 1.0)
    final currentY = startY + (endY - startY) * animationValue;

    final arrowPaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(currentX, currentY + 7);
    path.lineTo(currentX - 6, currentY - 4);
    path.lineTo(currentX + 6, currentY - 4);
    path.close();

    canvas.drawPath(path, arrowPaint);
  }

  void _paintBaselineDash(Canvas canvas, Size size, double opacity) {
    final dashPaint = Paint()
      ..color = Colors.grey.withOpacity(opacity)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final baselineY = size.height * kBaselineFraction;
    final centerX = size.width / 2;
    canvas.drawLine(
      Offset(centerX - 14, baselineY),
      Offset(centerX + 14, baselineY),
      dashPaint,
    );
  }

  @override
  bool shouldRepaint(covariant NotebookLetterPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.points != points ||
        oldDelegate.guideLevel != guideLevel;
  }
}

const double kDashOpacityFaint = 0.15;
const double kDashOpacityClear = 0.5;