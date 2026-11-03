import 'package:flutter/material.dart';
import 'dart:ui' as ui;

// استيراد ملفات الحروف المستقلة
import 'alif_path.dart';
import 'baa_path.dart';
import 'taa_path.dart';

class ArabicLetterPaths {
  static ui.Path getPathForLetter(String letterKey, Size size) {
    switch (letterKey.trim()) {
      case 'أ':
      case 'Alif':
        return AlifPath.getPath(size); // التصحيح هنا (AlifPath بحرف كبير)
        
      case 'ب':
      case 'Baa':
        return BaaPath.getPath(size); // التصحيح هنا (BaaPath بحرف كبير)
        
      case 'ت':
      case 'Taa':
        return TaaPath.getPath(size); // التصحيح هنا (TaaPath بحرف كبير)
        
      default:
        return AlifPath.getPath(size); // المسار الافتراضي
    }
  }
}