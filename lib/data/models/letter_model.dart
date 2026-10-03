class LetterModel {
  final String id;
  final String letter;
  final String name;
  final String word;
  final String imageAsset;
  final String audioName;     // صوت اسم الحرف (مثل audio/alif_name.wav)
  final String combinedAudio; // صوت الدمج الجديد (مثل letter_word/alif/name_2.wav)
  final String colorHex;

  LetterModel({
    required this.id,
    required this.letter,
    required this.name,
    required this.word,
    required this.imageAsset,
    required this.audioName,
    required this.combinedAudio,
    required this.colorHex,
  });

  // 🧹 نقطة التطبيع الوحيدة لمسارات الملفات: القاعدة المعتمدة بالمشروع أن المسارات
  // تُخزَّن بالبيانات "نسبةً لمجلد assets" بدون بادئة assets/.
  static String _normalizeAssetPath(String? raw) {
    var path = (raw ?? '').trim();
    while (path.startsWith('assets/')) {
      path = path.substring('assets/'.length);
    }
    return path;
  }

  factory LetterModel.fromJson(Map<String, dynamic> json) {
    return LetterModel(
      id: json['id']?.toString() ?? '',
      letter: json['letter']?.toString() ?? '',
      name: json['letterName']?.toString() ?? json['name']?.toString() ?? '',
      word: json['word']?.toString() ?? '',
      imageAsset: _normalizeAssetPath(json['imageAsset']?.toString()),
      
      // مطابقة المفاتيح القادمة من الـ JSON الحديث
      audioName: _normalizeAssetPath(json['nameAudio']?.toString() ?? json['audioName']?.toString() ?? ''),
      combinedAudio: _normalizeAssetPath(json['combinedAudio']?.toString() ?? json['audioWord']?.toString() ?? ''),
      
      colorHex: json['colorHex']?.toString() ?? '#FF5722',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'letter': letter,
      'letterName': name,
      'word': word,
      'nameAudio': audioName,
      'combinedAudio': combinedAudio,
      'imageAsset': imageAsset,
      'colorHex': colorHex,
    };
  }
}