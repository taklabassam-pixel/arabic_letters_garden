import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'damma_path.dart';

enum DotType { single, double, triple, none }

class StandardDotPath {
  static const double dotSize = 36.0;
  static const double dotRadius = 6.0;
  static const double dotAngle = 45.0;
  static const double doubleGap = 28.0;
  static const double tripleHeight = 28.0;

  static ui.Path getPath({
    required DotType type,
    required double posX,
    required double posY,
    DiacriticType diacritic = DiacriticType.none,
    double diacriticOffsetY = -56.0,
  }) {
    if (type == DotType.none && diacritic == DiacriticType.none) {
      return ui.Path();
    }

    ui.Path combinedPath = ui.Path();

    switch (type) {
      case DotType.single:
        combinedPath.addPath(_createSingleDot(), Offset.zero);
        break;
      case DotType.double:
        combinedPath.addPath(_createSingleDot(), const Offset(-doubleGap / 2, 0));
        combinedPath.addPath(_createSingleDot(), const Offset(doubleGap / 2, 0));
        break;
      case DotType.triple:
        combinedPath.addPath(_createSingleDot(), const Offset(-doubleGap / 2, 0));
        combinedPath.addPath(_createSingleDot(), const Offset(doubleGap / 2, 0));
        combinedPath.addPath(_createSingleDot(), const Offset(0, -tripleHeight));
        break;
      case DotType.none:
        break;
    }

    if (diacritic != DiacriticType.none) {
      final markPath = StandardDiacriticPath.getPath(
        type: diacritic,
        posX: 0,
        posY: diacriticOffsetY,
      );
      combinedPath.addPath(markPath, Offset.zero);
    }

    final Matrix4 translateMatrix = Matrix4.identity()..translate(posX, posY);
    return combinedPath.transform(translateMatrix.storage);
  }

  static ui.Path _createSingleDot() {
    ui.Path single = ui.Path();
    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: dotSize, height: dotSize),
      const Radius.circular(dotRadius),
    );
    single.addRRect(rrect);
    final double radians = dotAngle * (3.141592653589793 / 180.0);
    final Matrix4 rotation = Matrix4.identity()..rotateZ(radians);
    return single.transform(rotation.storage);
  }
}