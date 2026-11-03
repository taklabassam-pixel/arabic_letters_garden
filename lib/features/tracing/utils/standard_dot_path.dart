import 'dart:ui' as ui;
import 'package:flutter/material.dart';

enum DotType { single, double, triple, none }

class StandardDotPath {
  // ---------------------------------------------------------------------------
  // 1. الثوابت القياسية المقفلة للنقاط
  // ---------------------------------------------------------------------------
  static const double dotSize = 36.0;      // مقاس المربع 36x36px
  static const double dotRadius = 6.0;     // انحناء زوايا النقطة
  static const double dotAngle = 45.0;     // زاوية تدوير النقطة
  static const double doubleGap = 28.0;    // المسافة بين النقطتين
  static const double tripleHeight = 28.0; // ارتفاع النقطة الثالثة في الهرم

  /// دالة تعيد مسار النقاط (مفردة، مزدوجة، أو ثلاثية) متماركزة عند (posX, posY)
  static ui.Path getPath({
    required DotType type,
    required double posX,
    required double posY,
  }) {
    if (type == DotType.none) return ui.Path();

    ui.Path combinedPath = ui.Path();

    switch (type) {
      case DotType.single:
        combinedPath.addPath(_createSingleDot(), Offset.zero);
        break;

      case DotType.double:
        // نقطتان متجاورتان أفقيًا بنفس الإحداثيات
        combinedPath.addPath(_createSingleDot(), const Offset(-doubleGap / 2, 0));
        combinedPath.addPath(_createSingleDot(), const Offset(doubleGap / 2, 0));
        break;

      case DotType.triple:
        // ثلاث نقاط على شكل هرم متناسق
        combinedPath.addPath(_createSingleDot(), const Offset(-doubleGap / 2, 0));
        combinedPath.addPath(_createSingleDot(), const Offset(doubleGap / 2, 0));
        combinedPath.addPath(_createSingleDot(), const Offset(0, -tripleHeight));
        break;

      case DotType.none:
        break;
    }

    // تطبيق الإزاحة إلى المركز المحدد (posX, posY)
    final Matrix4 translateMatrix = Matrix4.identity()..translate(posX, posY);
    return combinedPath.transform(translateMatrix.storage);
  }

  /// إنشاء نقطة معينية واحدة بمرجع سنتر (0,0)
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