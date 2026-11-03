import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class PathRecorderScreen extends StatefulWidget {
  final String letterName;
  const PathRecorderScreen({super.key, required this.letterName});

  @override
  State<PathRecorderScreen> createState() => _PathRecorderScreenState();
}

class _PathRecorderScreenState extends State<PathRecorderScreen> {
  final List<Offset?> _points = [];
  Size _canvasSize = const Size(200, 300);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تسجيل مسار الحرف: ${widget.letterName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              setState(() {
                _points.clear();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.code),
            onPressed: _generateAndPrintCode,
          ),
        ],
      ),
      body: Center(
        child: Container(
          width: 300,
          height: 400,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blue, width: 2),
            color: Colors.white,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
              return GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    RenderBox renderBox = context.findRenderObject() as RenderBox;
                    Offset localPosition = renderBox.globalToLocal(details.globalPosition);
                    _points.add(localPosition);
                  });
                },
                onPanEnd: (details) {
                  setState(() {
                    _points.add(null); // لقطع الاتصال بين السكتات إذا لزم الأمر
                  });
                },
                child: CustomPaint(
                  painter: PathPainter(points: _points),
                  size: Size.infinite,
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.adaptive(
          onPressed: _generateAndPrintCode,
          child: const Text('طباعة الكود في الـ Console', style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  void _generateAndPrintCode() {
    if (_points.isEmpty) return;

    StringBuffer code = StringBuffer();
    code.writeln('\n--- كود مسار حرف (${widget.letterName}) ---');
    code.writeln('static ui.Path get${widget.letterName}Path(Size size) {');
    code.writeln('  return ui.Path()');

    bool isFirst = true;
    for (int i = 0; i < _points.length; i++) {
      Offset? p = _points[i];
      if (p == null) continue;

      // تحويل الإحداثيات إلى نسب مئوية (مضروبة في الحجم لتعمل على أي شاشة)
      double rx = (p.dx / _canvasSize.width).clamp(0.0, 1.0);
      double ry = (p.dy / _canvasSize.height).clamp(0.0, 1.0);

      String formattedRx = rx.toStringAsFixed(3);
      String formattedRy = ry.toStringAsFixed(3);

      if (isFirst) {
        code.writeln('    ..moveTo(size.width * $formattedRx, size.height * $formattedRy)');
        isFirst = false;
      } else {
        // إذا كانت النقطة السابقة ملغاة (null)، نبدأ moveTo جديد
        if (i > 0 && _points[i - 1] == null) {
          code.writeln('    ..moveTo(size.width * $formattedRx, size.height * $formattedRy)');
        } else {
          code.writeln('    ..lineTo(size.width * $formattedRx, size.height * $formattedRy)');
        }
      }
    }
    code.writeln(';');
    code.writeln('}');

    debugPrint(code.toString());
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم طباعة الكود في الـ Console بنجاح! راجع الـ Debug Console.')),
    );
  }
}

class PathPainter extends CustomPainter {
  final List<Offset?> points;
  PathPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 9.0
      ..style = PaintingStyle.stroke;

    Path path = Path();
    bool first = true;

    for (int i = 0; i < points.length; i++) {
      Offset? p = points[i];
      if (p == null) {
        first = true;
        continue;
      }
      if (first) {
        path.moveTo(p.dx, p.dy);
        first = false;
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant PathPainter oldDelegate) => true;
}