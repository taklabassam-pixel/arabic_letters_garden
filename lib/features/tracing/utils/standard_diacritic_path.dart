import 'dart:ui' as ui;
import 'package:flutter/material.dart';

enum DiacriticType { fatha, damma, kasrah, none }

class StandardDiacriticPath {
  // الفتحة والكسرة
  static const double strokeLength = 130.0;
  static const double strokeThickness = 22.0;
  static const double strokeAngle = -25.0;

  // الضمة
  static const double dammaLoopRadius = 12.0;
  static const double dammaThickness = 20.0;
  static const double dammaAngle = -15.0;

  static ui.Path getPath({
    required DiacriticType type,
    required double posX,
    required double posY,
  }) {
    if (type == DiacriticType.none) return ui.Path();

    ui.Path basePath = ui.Path();
    double rotationAngle = 0.0;

    switch (type) {
      case DiacriticType.fatha:
      case DiacriticType.kasrah:
        basePath.moveTo(-strokeLength / 2, 0);
        basePath.lineTo(strokeLength / 2, 0);
        rotationAngle = strokeAngle;
        break;

      case DiacriticType.damma:
        basePath.addOval(
          Rect.fromCircle(
            center: Offset.zero,
            radius: dammaLoopRadius,
          ),
        );
        basePath.moveTo(dammaLoopRadius * 0.8, dammaLoopRadius * 0.4);
        basePath.quadraticCurveTo(
          dammaLoopRadius * 2,
          dammaLoopRadius * 1.6,
          dammaLoopRadius * 3.5,
          dammaLoopRadius * 2.8,
        );
        rotationAngle = dammaAngle;
        break;

      case DiacriticType.none:
        return ui.Path();
    }

    final double radians = rotationAngle * (3.141592653589793 / 180.0);
    final Matrix4 rotationMatrix = Matrix4.identity()..rotateZ(radians);
    ui.Path rotatedPath = basePath.transform(rotationMatrix.storage);

    final Matrix4 translateMatrix = Matrix4.identity()..translate(posX, posY);
    return rotatedPath.transform(translateMatrix.storage);
  }
}