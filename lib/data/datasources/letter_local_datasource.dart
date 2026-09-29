import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/letter_model.dart';

class LetterLocalDatasource {
  Future<List<LetterModel>> loadLetters() async {
    try {
      // قراءة ملف الـ JSON من مجلد الأصول
      final String response = await rootBundle.loadString('assets/data/letters.json');
      final List<dynamic> data = json.decode(response);
      
      // تحويل البيانات إلى قائمة من نموذج LetterModel
      return data.map((jsonItem) => LetterModel.fromJson(jsonItem)).toList();
    } catch (e) {
      print('خطأ في تحميل بيانات الحروف: $e');
      return [];
    }
  }
}