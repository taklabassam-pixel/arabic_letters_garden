import 'package:flutter/material.dart';
import 'dart:ui' as ui;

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
    // 1. تم حذف جميع خطوط الكراسة (الصلبة والمقطعة) بناءً على رغبتك

    // 2. رسم خلايا الحرف الأساسية والخلايا المغطاة
    Paint uncoveredCellPaint = Paint()
      ..color = Colors.grey.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    Paint coveredCellPaint = Paint()
      ..color = Colors.green.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    int columns = (size.width / cellSize).floor();

    for (int cellId in letterCells) {
      int col = cellId % columns;
      int row = cellId ~/ columns;
      Rect cellRect = Rect.fromLTWH(
        col * cellSize,
        row * cellSize,
        cellSize,
        cellSize,
      );

      if (coveredCells.contains(cellId)) {
        canvas.drawRect(cellRect, coveredCellPaint);
      } else {
        canvas.drawRect(cellRect, uncoveredCellPaint);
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