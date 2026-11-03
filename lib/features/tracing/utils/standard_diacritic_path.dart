import 'dart:ui' as ui;
import 'package:flutter/material.dart';

enum DiacriticType { fatha, dammah, kasrah, none }

class StandardDiacriticPath {
  // ---------------------------------------------------------------------------
  // 1. الثوابت القياسية المقفلة للحركات (Ground Truth Constants)
  // ---------------------------------------------------------------------------
  // الفتحة والكسرة
  static const double strokeLength = 130.0;   // الطول الشامل (من -65 إلى 65)
  static const double strokeThickness = 22.0;// السُّمك القياسي
  static const double strokeAngle = -25.0;    // زاوية الميلان الثابتة

  // الضمة
  static const double dammahLoopRadius = 12.0; // نصف قطر الحلقة (القطر 24px)
  static const double dammahThickness = 20.0;  // سُمك الذيل المنحني
  static const double dammahAngle = -15.0;     // زاوية الميلان الثابتة

  /// دالة رئيسية تعيد مسار الحركة المطلوب مُزاحاً إلى المركز الإحداثي المخصص (posX, posY)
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
        // رسم خط مستقيم قياسي (الطول 130px) بنهايات دائرية
        basePath.moveTo(-strokeLength / 2, 0);
        basePath.lineTo(strokeLength / 2, 0);
        rotationAngle = strokeAngle;
        break;

      case DiacriticType.dammah:
        // رسم حلقة الضمة مع الذيل المنحني
        basePath.addOval(Rect.fromCircle(
          center: Offset.zero,
          radius: dammahLoopRadius,
        ));
        basePath.moveTo(dammahLoopRadius * 0.8, dammahLoopRadius * 0.4);
        basePath.quadraticCurveTo(
          dammahLoopRadius * 2,
          dammahLoopRadius * 1.6,
          dammahLoopRadius * 3.5,
          dammahLoopRadius * 2.8,
        );
        rotationAngle = dammahAngle;
        break;

      case DiacriticType.kasrah:
        // رسم خط مستقيم قياسي (الطول 130px) بنهايات دائرية
        basePath.moveTo(-strokeLength / 2, 0);
        basePath.lineTo(strokeLength / 2, 0);
        rotationAngle = strokeAngle;
        break;
    }

    // 2. تطبيق زاوية الدوران الثابتة حول نقطة الأصل
    final double radians = rotationAngle * (3.141592653589793 / 180.0);
    final Matrix4 rotationMatrix = Matrix4.identity()..rotateZ(radians);
    ui.Path rotatedPath = basePath.transform(rotationMatrix.storage);

    // 3. تطبيق الإزاحة الموقعية المطلقة (posX, posY)
    final Matrix4 translateMatrix = Matrix4.identity()..translate(posX, posY);
    return rotatedPath.transform(translateMatrix.storage);
  }
}