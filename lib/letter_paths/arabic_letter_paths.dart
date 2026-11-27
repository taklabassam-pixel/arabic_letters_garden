import 'package:flutter/material.dart';
import 'dart:ui' as ui;

// الملفات الأساسية الموجودة في المجلد
import 'alif_path.dart';
import 'baa_path.dart';
import 'taa_path.dart';
import 'ba_base_path.dart';
import 'dal_base_path.dart';
import 'damma_path.dart';
import 'dot_path.dart';
import 'ra_base_path.dart';
import 'seen_base_path.dart';
import 'sad_base_path.dart';
import 'tta_base_path.dart';
import 'ain_base_path.dart';
import 'faa_base_path.dart';
import 'fatha_path.dart';
import 'qaf_base_path.dart';
import 'kaf_base_path.dart';
import 'lam_base_path.dart';
import 'meem_base_path.dart';
import 'noon_base_path.dart';
import 'ha_base_path.dart';
import 'haa_base_path.dart';
import 'waw_base_path.dart';
import 'yaa_base_path.dart';

class ArabicLetterPaths {
  static ui.Path getPathForLetter(String letterKey, Size size) {
    final String key = letterKey.trim();

    switch (key) {
      // مجموعة الألف والهمزة
      case 'أَ':
      case 'أُ':
      case 'إِ':
      case 'آ':
      case 'ء':
      case 'Alif':
      case 'Hamza':
        return AlifPath.getPath(size);

      // مجموعة الباء والتاء والثاء
      case 'ب':
      case 'Baa':
        return BaaPath.getPath(size);

      case 'ت':
      case 'Taa':
        return _withDots(
          basePath: BaaPath.getPath(size),
          size: size,
          dotFractions: const [
            Offset(0.45, 0.34),
            Offset(0.55, 0.34),
          ],
        );

      
      case 'ث':
      case 'Thaa':
        return _withDots(
          basePath: BaaPath.getPath(size),
          size: size,
          dotFractions: const [
            Offset(0.45, 0.34),
            Offset(0.55, 0.34),
            Offset(0.50, 0.27),
          ],
        );

        case 'ح':
        case 'Haa':
          return HaaBasePath.getPath(size);

      case 'ج':
      case 'Jeem':
      case 'Jim':
        return _addDotMarkers(
          basePath: HaaBasePath.getPath(size),
          size: size,
          dotFractions: const [
            Offset(0.50, 0.56),
          ],
        );

      case 'خ':
      case 'Khaa':
      case 'Kha':
        return _addDotMarkers(
          basePath: HaaBasePath.getPath(size),
          size: size,
          dotFractions: const [
            Offset(0.56, 0.25),
          ],
        );

      // مجموعة الدال والذال
      case 'د':
      case 'Daal':
        return DalBasePath.getPath(size);

      case 'ذ':
      case 'Dhaal':
        return _withDots(
          basePath: DalBasePath.getPath(size),
          size: size,
          dotFractions: const [Offset(0.56, 0.28)],
        );

      // مجموعة الراء والزاي
      case 'ر':
      case 'Raa':
        return RaBasePath.getPath(size);

      case 'ز':
      case 'Zaa':
        return _withDots(
          basePath: RaBasePath.getPath(size),
          size: size,
          dotFractions: const [Offset(0.56, 0.28)],
        );

        // سين: المسار الأساسي
      case 'س':
      case 'Seen':
        return SeenBasePath.getPath(size);

      // شين: نفس المسار الأساسي للسين + النقاط الثلاث
      case 'ش':
      case 'Sheen':
        return _addDotMarkers(
          basePath: SeenBasePath.getPath(size),
          size: size,
          dotFractions: const [
            Offset(0.52, 0.34),
            Offset(0.68, 0.34),
            Offset(0.60, 0.27),
          ],
        );

      // مجموعة الصاد والضاد (تشارك الشكل الأساسي)
      case 'ص':
      case 'Saad':
      case 'Sad':
        return CustomBasePath.getPath(size);

      case 'ض':
      case 'Daad':
        return _withDots(
          basePath: CustomBasePath.getPath(size),
          size: size,
          dotFractions: const [Offset(0.71, 0.29)],
        );

      // مجموعة الطاء والظاء (تشارك الشكل الأساسي)
      case 'ط':
      case 'Tah':
      case 'Tta':
        return TtaBasePath.getPath(size);

      case 'ظ':
      case 'Zah':
        return _withDots(
          basePath: TtaBasePath.getPath(size),
          size: size,
          dotFractions: const [Offset(0.64, 0.30)],
        );

      // مجموعة العين والغين (تشارك الشكل الأساسي)
      case 'ع':
      case 'Ain':
        return AinBasePath.getPath(size);

      case 'غ':
      case 'Ghain':
        return _withDots(
          basePath: AinBasePath.getPath(size),
          size: size,
          dotFractions: const [Offset(0.55, 0.24)],
        );

      // الفاء والقاف
      case 'ف':
      case 'Faa':
        return FaaBasePath.getPath(size);

      case 'ق':
      case 'Qaf':
        return _withDots(
          basePath: QafBasePath.getPath(size),
          size: size,
          dotFractions: const [
            Offset(0.45, 0.27),
            Offset(0.55, 0.27),
          ],
        );

      // الكاف واللام والميم والنون
      case 'ك':
      case 'Kaaf':
      case 'Kaf':
        return KafBasePath.getPath(size);

      case 'ل':
      case 'Laam':
      case 'Lam':
        return LamBasePath.getPath(size);

      case 'م':
      case 'Meem':
      case 'MeemLetter':
        return MeemBasePath.getPath(size);

      case 'ن':
      case 'Noon':
        return NoonBasePath.getPath(size);

      // الهاء والواو والياء
      case 'ه':
      case 'HaaEnding':
        return HaaBasePath.getPath(size);

        case 'ة':
      case 'TaaMarbuta':
        return _withDots(
          basePath: HaBasePath.getPath(size),
          size: size,
          dotFractions: const [
            Offset(0.45, 0.27),
            Offset(0.55, 0.27),
          ],
        );

      case 'و':
      case 'ؤ':
      case 'Waaw':
      case 'Waw':
        return WawBasePath.getPath(size);

      case 'ي':
      case 'ى':
      case 'ئ':
      case 'Yaa':
      case 'AlifMaksura':
        return YaaBasePath.getPath(size);

      default:
        return BaBasePath.getPath(size);
    }
  }

  /// يضيف نقاطاً صغيرة بنسب من أبعاد البطاقة (size) فوق المسار الأساسي
  static ui.Path _withDots({
    required ui.Path basePath,
    required Size size,
    required List<Offset> dotFractions,
  }) {
    final ui.Path combined = ui.Path()..addPath(basePath, Offset.zero);
    final double dotRadius = (size.shortestSide * 0.012).clamp(1.5, 4.0);

    for (final Offset fraction in dotFractions) {
      final Offset center = Offset(
        size.width * fraction.dx,
        size.height * fraction.dy,
      );
      combined.addOval(Rect.fromCircle(center: center, radius: dotRadius));
    }

    return combined;
  }

  static ui.Path _addDotMarkers({
    required ui.Path basePath,
    required ui.Size size,
    required List<Offset> dotFractions,
  }) {
    final ui.Path result = ui.Path()..addPath(basePath, Offset.zero);
    final double tick = (size.shortestSide * 0.015).clamp(2.0, 5.0);

    for (final Offset f in dotFractions) {
      final double x = size.width * f.dx;
      final double y = size.height * f.dy;
      result
        ..moveTo(x - tick * 0.5, y)
        ..lineTo(x + tick * 0.5, y);
    }

    return result;
  }
}