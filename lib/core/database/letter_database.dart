import 'package:flutter/material.dart';
import '../../features/tracing/utils/standard_diacritic_path.dart';
import '../../features/tracing/utils/standard_dot_path.dart';

/// تكوين تثبيت الحرف مع حركاته ونقاطه (Ground Truth Reference)
class ArabicLetterConfig {
  final String letterName;
  final Map<DiacriticType, Offset> diacritics;
  final DotConfig dotConfig;

  const ArabicLetterConfig({
    required this.letterName,
    required this.diacritics,
    required this.dotConfig,
  });
}

class DotConfig {
  final DotType type;
  final Offset pos;

  const DotConfig({required this.type, required this.pos});
}

class LetterDatabase {
  /// سجل الإحداثيات المعتمدة من استوديو المعاينة (شبكة 1024x1024 / Baseline Y=680)
  static const Map<String, ArabicLetterConfig> registry = {
    // -------------------------------------------------------------------------
    // 1. حرف الباء (ب)
    // -------------------------------------------------------------------------
    'baa': ArabicLetterConfig(
      letterName: 'baa',
      diacritics: {
        DiacriticType.fatha: Offset(512.0, 430.0),
        DiacriticType.dammah: Offset(512.0, 410.0),
        DiacriticType.kasrah: Offset(512.0, 770.0),
      },
      dotConfig: DotConfig(
        type: DotType.single,
        pos: Offset(512.0, 750.0),
      ),
    ),

    // -------------------------------------------------------------------------
    // 2. حرف التاء (ت)
    // -------------------------------------------------------------------------
    'taa': ArabicLetterConfig(
      letterName: 'taa',
      diacritics: {
        DiacriticType.fatha: Offset(512.0, 430.0),
        DiacriticType.dammah: Offset(512.0, 410.0),
        DiacriticType.kasrah: Offset(512.0, 770.0),
      },
      dotConfig: DotConfig(
        type: DotType.double,
        pos: Offset(512.0, 500.0), // إحداثيات النقطتين المعتمدة عند المركز
      ),
    ),

    // -------------------------------------------------------------------------
    // 3. حرف الثاء (ث)
    // -------------------------------------------------------------------------
    'thaa': ArabicLetterConfig(
      letterName: 'thaa',
      diacritics: {
        DiacriticType.fatha: Offset(512.0, 390.0),
        DiacriticType.dammah: Offset(512.0, 370.0),
        DiacriticType.kasrah: Offset(512.0, 770.0),
      },
      dotConfig: DotConfig(
        type: DotType.triple,
        pos: Offset(512.0, 500.0), // إحداثيات الـ 3 نقاط المعتمدة عند المركز
      ),
    ),
  };
}