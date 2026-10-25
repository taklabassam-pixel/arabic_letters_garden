import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class TracingScreen extends StatefulWidget {
  final Map<String, dynamic> letterData;

  const TracingScreen({Key? key, required this.letterData}) : super(key: key);

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen> {
  static const int kTotalBoxes = 9; 
  static const int kColsPerRow = 3;
  static const int totalColumns = 20;

  bool _isChecking = false;

  final Map<int, List<Offset?>> _boxPoints = {};
  final Map<int, Set<int>> _boxCoveredCells = {};
  
  // خلايا الحرف التجريبية
  final Set<int> _sampleLetterCells = {
    10, 11, 12, 13, 14, 15, 35, 55, 75, 95
  };

  void _clearAll() {
    setState(() {
      _boxPoints.clear();
      _boxCoveredCells.clear();
    });
  }

  void _checkAllBoxes() {
    setState(() {
      _isChecking = true;
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    });
  }

  void _registerTouch(int index, Offset position, double cellSize) {
    int col = (position.dx / cellSize).floor();
    int row = (position.dy / cellSize).floor();

    if (col < 0 || col >= totalColumns || row < 0) return;
    int cellId = row * totalColumns + col;

    if (_sampleLetterCells.contains(cellId)) {
      setState(() {
        _boxCoveredCells.putIfAbsent(index, () => {}).add(cellId);
      });
    }
  }

  Color _colorFromHex(String hexColor) {
    hexColor = hexColor.replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF$hexColor';
    }
    return Color(int.parse(hexColor, radix: 16));
  }

 // دالة الإزاحة المحدثة لتشمل تصحيح الحجم والإزاحة على الهواتف والتابلت
  double _getLetterVerticalOffset(String letterName, double boxWidth, double boxHeight) {
    String cleanName = letterName.replaceAll(RegExp(r'[\u064B-\u0652]'), '').trim();

    const List<String> descendingLetterNames = [
      'جيم', 'حاء', 'خاء', 'راء', 'زاي', 'سين', 'شين', 'صاد', 'ضاد', 
      'عين', 'غين', 'فاء', 'قاف', 'ميم', 'نون', 'هاء', 'واو', 'ياء'
    ];
    
    const List<String> verticalLetterNames = [
      'ألف', 'دال', 'ذال', 'طاء', 'ظاء', 'كاف'
    ];

    double baseFactor = 0.0;
    if (descendingLetterNames.contains(cleanName)) {
      baseFactor = -0.01; 
    } else if (verticalLetterNames.contains(cleanName)) {
      baseFactor = 0.075; 
    }

    // تصحيح إضافي للشاشات الضيقة (الهواتف) لضبط الموقع بدقة
    double screenMultiplier = boxWidth < 400 ? 1.2 : 1.0; 

    return boxHeight * baseFactor * screenMultiplier;
  }

Widget _buildTracingBox({
    required int index,
    required int rowIndex,
    required Color themeColor,
    required String tracingGuideAsset,
  }) {
    final String letterName = widget.letterData['name'] ?? '';

    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
        final double dynamicCellSize = canvasSize.width / totalColumns;
        
        // حساب الإزاحة المتوافقة مع حجم الشاشة
        final double calculatedOffsetY = _getLetterVerticalOffset(letterName, constraints.maxWidth, constraints.maxHeight);

        // جعل الحشوات متكيفة: في الهواتف الضيقة نقلل الحشوة لكي لا تصغّر الصورة كثيراً
        final bool isSmallScreen = constraints.maxWidth < 400;
        final double topPad = constraints.maxHeight * (isSmallScreen ? 0.01 : 0.02);     
        final double bottomPad = constraints.maxHeight * (isSmallScreen ? 0.04 : 0.08);  
        final double horizontalPad = constraints.maxWidth * (isSmallScreen ? 0.02 : 0.05); 

        return GestureDetector(
          onPanUpdate: _isChecking
              ? null
              : (details) {
                  setState(() {
                    _boxPoints.putIfAbsent(index, () => []).add(details.localPosition);
                    _registerTouch(index, details.localPosition, dynamicCellSize);
                  });
                },
          onPanEnd: _isChecking
              ? null
              : (details) {
                  setState(() {
                    _boxPoints.putIfAbsent(index, () => []).add(null);
                  });
                },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: themeColor, width: 2),
            ),
            child: Stack(
              children: [
                // 1. الحرف الإرشادي مع الحشوات والإزاحة المتكيفة تماماً مع الهاتف والتابلت
                Positioned.fill(
                  child: Opacity(
                    opacity: rowIndex == 0 ? 0.7 : (rowIndex == 1 ? 0.35 : 0.12),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(horizontalPad, topPad, horizontalPad, bottomPad), 
                      child: Transform.translate(
                        offset: Offset(0, calculatedOffsetY),
                        child: Image.asset(
                          tracingGuideAsset,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          filterQuality: FilterQuality.high,
                          isAntiAlias: true,
                          errorBuilder: (context, error, stackTrace) => const SizedBox(),
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. الكراسة والخلايا والتتبع
                Positioned.fill(
                  child: CustomPaint(
                    painter: NotebookLetterPainter(
                      points: _boxPoints[index] ?? [],
                      strokeColor: themeColor,
                      letterCells: _sampleLetterCells,
                      coveredCells: _boxCoveredCells[index] ?? {},
                      cellSize: dynamicCellSize,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String name = widget.letterData['name'] ?? '';
    final String primaryWord = widget.letterData['word'] ?? '';
    final String primaryWordImage = widget.letterData['imageAsset'] ?? '';
    final String word2 = widget.letterData['word2'] ?? primaryWord;
    final String image2 = widget.letterData['imageAsset2'] ?? '';
    final String word3 = widget.letterData['word3'] ?? primaryWord;
    final String image3 = widget.letterData['imageAsset3'] ?? '';
    final String tracingGuideAsset = widget.letterData['tracingAsset'] ?? '';
    final Color themeColor = _colorFromHex(widget.letterData['colorHex'] ?? '#FF5722');

    final List<Map<String, String>> rowExamples = [
      {'word': primaryWord, 'image': primaryWordImage.isNotEmpty ? primaryWordImage : ''},
      {'word': word2, 'image': image2.isNotEmpty ? image2 : ''},
      {'word': word3, 'image': image3.isNotEmpty ? image3 : ''},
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  for (int row = 0; row < 3; row++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3.0),
                        child: Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Container(
                              width: 85,
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: themeColor.withOpacity(0.5), width: 2),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Image.asset(
                                      rowExamples[row]['image']!,
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.high,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.image, size: 24, color: Colors.grey),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    rowExamples[row]['word']!,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            for (int col = 0; col < kColsPerRow; col++)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                                  child: _buildTracingBox(
                                    index: row * kColsPerRow + col,
                                    rowIndex: row,
                                    themeColor: themeColor,
                                    tracingGuideAsset: tracingGuideAsset,
                                  ),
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
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isChecking ? null : _clearAll,
                  icon: const Icon(Icons.refresh),
                  label: const Text('مسح', style: TextStyle(fontSize: 14)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey, foregroundColor: Colors.white),
                ),
                ElevatedButton.icon(
                  onPressed: _isChecking ? null : _checkAllBoxes,
                  icon: const Icon(Icons.check),
                  label: Text(_isChecking ? 'جاري التحقق...' : 'تحقق من الرسم', style: const TextStyle(fontSize: 14)),
                  style: ElevatedButton.styleFrom(backgroundColor: themeColor, foregroundColor: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// الرسام الأساسي للخلايا وتتبع الإصبع (بدون خطوط الكراسة)
class NotebookLetterPainter extends CustomPainter {
  final List<Offset?> points;
  final Color strokeColor;
  final Set<int> letterCells;
  final Set<int> coveredCells;
  final double cellSize;

  NotebookLetterPainter({
    required this.points,
    required this.strokeColor,
    required this.letterCells,
    required this.coveredCells,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // تم حذف كود رسم الخطوط (الزرقاء والمقطعة البرتقالية) بالكامل بناءً على طلبك

    // 2. رسم خلايا الحرف المغطاة فقط عند تتبع الإصبع
    Paint coveredCellPaint = Paint()
      ..color = Colors.green.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    int columns = (size.width / cellSize).floor();

    for (int cellId in letterCells) {
      if (coveredCells.contains(cellId)) {
        int col = cellId % columns;
        int row = cellId ~/ columns;
        Rect cellRect = Rect.fromLTWH(
          col * cellSize,
          row * cellSize,
          cellSize,
          cellSize,
        );
        canvas.drawRect(cellRect, coveredCellPaint);
      }
    }

    // 3. رسم مسار تتبع إصبع الطفل بسلاسة
    Paint userPaint = Paint()
      ..color = strokeColor
      ..isAntiAlias = true
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, userPaint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawPoints(ui.PointMode.points, [points[i]!], userPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant NotebookLetterPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.coveredCells != coveredCells ||
        oldDelegate.letterCells != letterCells;
  }
}