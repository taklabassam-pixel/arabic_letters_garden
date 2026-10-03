import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:ui' as ui;

// حجم ونمط الحرف الشفاف الموحّد — نفس القيم مستخدمة بالرسم وبحساب قناع المطابقة
// حتى يتطابق الاثنان تماماً بنفس الإحداثيات
const double kGuideFontSize = 90; // مصغّر عن السابق (كان 160) لأنه صار عنا 9 مربعات بدل مربع واحد كبير
const double kCellSize = 14.0; // حجم كل خلية بشبكة المطابقة الوهمية (بالبكسل)
const int kMatchAlphaThreshold = 50; // أقل شفافية تُعتبر معها البكسل جزءاً من الحرف
const double kGuideStrokeWidth = 1.0; // سماكة خط حدود الحرف المعروض للطفل (مجوّف لا مصمت)
const double kTrueLetterStrokeWidth = 6.0; // سماكة "المسار الحقيقي" الدقيق المستخدم بحساب قناع الحرف
const int kTouchToleranceRadius = 0; // عدد الخلايا المجاورة حوالين كل لمسة إصبع تُحتسب كتغطية إضافية (0 = فقط الخلية الفعلية، بلا أي بونص مجاني)
const double kMatchThresholdPercent = 80.0; // نسبة النجاح المطلوبة لكل مربع
const Duration kCheckStepDelay = Duration(milliseconds: 700); // فاصل بين كل مربع والتالي أثناء التحقق بالترتيب

// 🐞 وضع تشخيص مؤقت: يرسم شبكة ملوّنة توضّح خلايا الحرف الملموسة وغير الملموسة. اتركه false بالنشر النهائي.
const bool kShowMatchDebugOverlay = false;

// 📏 خط الأساس (baseline) الموحّد لكل الحروف — نسبة من ارتفاع الصندوق، يطابق الخط السفلي
// من خطوط الدفتر. أي حرف عربي، بغض النظر عن شكله، لازم "يقعد" على هالخط بالضبط،
// تماماً متل الكتابة الصحيحة على سطر — مش يتمركز بمنتصف الصندوق عشوائياً.
const double kBaselineFraction = 2 / 3;
const double kDashOpacityFaint = 0.15; // شفافية الشرطة بالسطرين الأول والثاني (تفصيل خفيف إضافي)
const double kDashOpacityClear = 0.5; // شفافية الشرطة بالسطر الثالث (الدليل الوحيد المتاح هناك)

// يحسب نقطة الرسم الصحيحة لأي TextPainter بحيث يقع خط أساسه الحقيقي
// بالضبط على خط الأساس الموحّد لهذا الصندوق — نفس الدالة تُستخدم للرسم المرئي
// ولحساب قناع المطابقة الخفي، لضمان تطابقهما تماماً دائماً
Offset computeBaselineOffset(TextPainter painter, Size size) {
  final baselineY = size.height * kBaselineFraction;
  final distanceToBaseline = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  final dy = baselineY - distanceToBaseline;
  final dx = (size.width - painter.width) / 2;
  return Offset(dx, dy);
}

// 🖋️ نرسم الحرف بخط محيطي (outline) فقط بدل تعبئته بالكامل، تماماً متل أوراق تتبع الحروف الحقيقية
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

class _TracingScreenState extends State<TracingScreen> {
  static const int kTotalBoxes = 9; // 3 صفوف × 3 حروف بكل صف

  // 📦 نخزّن حالة كل مربع من التسعة لحاله: نقاط الرسم، الخلايا الملموسة، ونتيجة التحقق
  final List<List<Offset?>> _boxPoints = List.generate(kTotalBoxes, (_) => []);
  final List<Set<int>> _boxCoveredCells = List.generate(kTotalBoxes, (_) => <int>{});
  final List<bool?> _boxResults = List.generate(kTotalBoxes, (_) => null); // null = لسا ما انفحص

  final AudioPlayer _audioPlayer = AudioPlayer();

  // 🎯 قناع الحرف الحقيقي (نفس القناع يُستخدم كهدف تقييم للتسعة مربعات، بغض النظر عن مستوى وضوح الدليل البصري)
  Set<int> _letterCells = {};
  Size? _maskedSize;
  bool _isComputingMask = false;
  bool _isChecking = false; // true أثناء تشغيل التحقق بالترتيب (لتعطيل الأزرار)

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  int _cellKey(int row, int col) => row * 100000 + col;

  // 🧮 حساب "قناع" الحرف الحقيقي مرة وحدة بس (كل التسعة مربعات نفس الحجم، فنحسبه مرة ونعيد استخدامه)
  Future<void> _computeLetterMask(Size size, String letter) async {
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
    final width = image.width; // ⚠️ لازم نقرأ الأبعاد قبل تحرير الصورة من الذاكرة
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
      _letterCells = cells;
      _maskedSize = size;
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

  // ✅ دالة تشغيل الصوتيات بشكل آمن
  Future<void> _playSound(String soundType) async {
    try {
      String fileName = soundType == 'success' ? 'audio/success.mp3' : 'audio/wrong.mp3';
      await _audioPlayer.play(AssetSource(fileName));
    } catch (e) {
      debugPrint("Audio error: $e");
    }
  }

  double _percentageFor(int boxIndex) {
    if (_letterCells.isEmpty) return 0;
    final matched = _boxCoveredCells[boxIndex].intersection(_letterCells).length;
    return (matched / _letterCells.length) * 100;
  }

  // 🔍 التحقق من التسعة مربعات بالترتيب (0 → 8): نحسب النسبة، نشغّل الصوت المناسب،
  // ونظهر علامة صح/خطأ جنب كل مربع تباعاً — مو كلهم دفعة وحدة
  Future<void> _checkAllBoxes() async {
    if (_letterCells.isEmpty || _isChecking) return;
    setState(() => _isChecking = true);

    for (int i = 0; i < kTotalBoxes; i++) {
      final percentage = _percentageFor(i);
      final passed = percentage >= kMatchThresholdPercent;

      if (!mounted) return;
      setState(() {
        _boxResults[i] = passed;
      });

      // 🔊 الصوت يبقى شغّال أثناء التحقق: نشغّل نتيجة كل مربع أول بأول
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
    final String word = widget.letterData['word'] ?? '';
    final String rawImageAsset = widget.letterData['imageAsset'] ?? '';

    final String imageAsset = rawImageAsset.isNotEmpty ? 'assets/$rawImageAsset' : '';

    final String colorHex = widget.letterData['colorHex'] ?? '#FF5722';
    final Color themeColor = _colorFromHex(colorHex);

    return Scaffold(
      appBar: AppBar(
        title: Text('تتبع الحرف: $name', style: const TextStyle(fontFamily: 'Cairo-Bold', fontSize: 24)),
        backgroundColor: themeColor,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // رأس الصفحة: صورة الكلمة ومعلومات الحرف
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (imageAsset.isNotEmpty)
                  Image.asset(
                    imageAsset,
                    width: 44,
                    height: 44,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, size: 36),
                  ),
                const SizedBox(width: 12),
                Text(
                  'ارسم الحرف: $letter ($word)',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),

          // 🔠 شبكة التمرين: 3 صفوف × 3 حروف، مستوى الدليل البصري يقلّ كل ما نزلنا صفاً
          // الصف 0: الحرف الشفاف كامل — الصف 1: أول 50% منه فقط — الصف 2: شرطة صغيرة بمكانه
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(
                children: [
                  for (int row = 0; row < 3; row++)
                    Expanded(
                      child: Row(
                        children: [
                          for (int col = 0; col < 3; col++)
                            _buildTracingBox(
                              index: row * 3 + col,
                              guideLevel: row,
                              letter: letter,
                              themeColor: themeColor,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // أزرار التحكم والتقييم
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
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: themeColor, width: 2),
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.25), blurRadius: 4, spreadRadius: 1),
          ],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);

                  // قناع الحرف الحقيقي مشترك للتسعة مربعات (نفس الحجم)، فنحسبه مرة وحدة بس
                  if (_maskedSize != canvasSize && !_isComputingMask) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _computeLetterMask(canvasSize, letter);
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
                        letterCells: _letterCells,
                        coveredCells: _boxCoveredCells[index],
                      ),
                      size: canvasSize,
                    ),
                  );
                },
              ),
            ),
            // ✅ / ❌ علامة نتيجة التحقق (تظهر جنب الرسم بعد الفحص، وتبقى ظاهرة حتى "مسح الكل")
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
                    size: 22,
                  ),
                ),
              ),
          ],
        ),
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

// راسم مخصص يدمج تسطير الدفتر، الحرف الخلفي (بمستوى وضوح متغيّر)، وخطوط الطفل
class NotebookLetterPainter extends CustomPainter {
  final List<Offset?> points;
  final Color strokeColor;
  final String guideLetter;
  final int guideLevel; // 0 = الحرف كامل، 1 = أول 50% منه، 2 = شرطة صغيرة فقط
  final Set<int> letterCells;
  final Set<int> coveredCells;

  NotebookLetterPainter({
    required this.points,
    required this.strokeColor,
    required this.guideLetter,
    this.guideLevel = 0,
    this.letterCells = const {},
    this.coveredCells = const {},
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. رسم تخطيط الدفتر (خطوط أفقية زرقاء خفيفة)
    Paint linePaint = Paint()
      ..color = Colors.blue.withOpacity(0.2)
      ..strokeWidth = 1;

    double spacing = size.height / 3;
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // 2. رسم الدليل البصري حسب مستوى الصعوبة
    switch (guideLevel) {
      case 0:
        _paintBaselineDash(canvas, size, kDashOpacityFaint);
        _paintFullGuide(canvas, size);
        break;
      case 1:
        _paintBaselineDash(canvas, size, kDashOpacityFaint);
        _paintHalfGuide(canvas, size);
        break;
      default:
        _paintBaselineDash(canvas, size, kDashOpacityClear);
    }

    // 2.5 🐞 شبكة تشخيص اختيارية
    if (kShowMatchDebugOverlay && letterCells.isNotEmpty) {
      final missedPaint = Paint()..color = Colors.red.withOpacity(0.35);
      final matchedPaint = Paint()..color = Colors.green.withOpacity(0.35);
      for (final key in letterCells) {
        final row = key ~/ 100000;
        final col = key % 100000;
        final rect = Rect.fromLTWH(col * kCellSize, row * kCellSize, kCellSize, kCellSize);
        canvas.drawRect(rect, coveredCells.contains(key) ? matchedPaint : missedPaint);
      }
    }

    // 3. رسم خطوط الطفل أثناء التتبع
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

  // 🔤 المستوى 0: الحرف الشفاف كاملاً (أسهل مستوى — تتبّع كامل)
  void _paintFullGuide(Canvas canvas, Size size) {
    final textPainter = buildGuideTextPainter(guideLetter, color: Colors.grey.withOpacity(0.4));
    final offset = computeBaselineOffset(textPainter, size);
    textPainter.paint(canvas, offset);
  }

  // 🔤 المستوى 1: نظهر بس أول 50% من الحرف (الجهة اليمنى، بداية الكتابة بالعربي) ونخفي الباقي
  // النصف السفلي فقط من الحرف — مناسب لمجموعة حروف زي (ج ح خ ع غ) يلي جسمها المميز بالأسفل
  void _paintHalfGuide(Canvas canvas, Size size) {
    final textPainter = buildGuideTextPainter(guideLetter, color: Colors.grey.withOpacity(0.4));
    final offset = computeBaselineOffset(textPainter, size);

    final visibleRect = Rect.fromLTWH(
      0,
      offset.dy + textPainter.height / 2, // بداية النصف السفلي من صندوق الحرف
      size.width,
      textPainter.height / 2,
    );

    canvas.save();
    canvas.clipRect(visibleRect);
    textPainter.paint(canvas, offset);
    canvas.restore();
  }

  // 🔤 المستوى 2: شرطة صغيرة بس بمكان الحرف (أصعب مستوى — الطفل يكتب من الذاكرة)
  // 📍 شرطة خط الأساس — تُرسم بكل المستويات الثلاثة، بس بشفافية مختلفة:
  // باهتة بالسطرين الأول والثاني (تفصيل إضافي خفيف بجانب الحرف الرئيسي)،
  // وواضحة بالسطر الثالث (لأنها الدليل الوحيد المتاح هناك)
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
