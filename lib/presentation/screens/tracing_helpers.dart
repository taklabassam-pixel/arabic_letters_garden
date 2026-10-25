import 'package:flutter/material.dart';

const double kGuideFontSize = 75; 
const double kCellSize = 14.0;
const int kMatchAlphaThreshold = 50;
const double kGuideStrokeWidth = 1.0;
const double kTrueLetterStrokeWidth = 6.0;
const int kTouchToleranceRadius = 0;
const double kMatchThresholdPercent = 80.0;
const Duration kCheckStepDelay = Duration(milliseconds: 700);

const double kBaselineFraction = 2 / 3;
const double kDashOpacityFaint = 0.15;
const double kDashOpacityClear = 0.5;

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