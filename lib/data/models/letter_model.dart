class LetterModel {
  final String id;
  final String letter;
  final String name;
  final String word;
  final String imageAsset;
  final String audioLetter;
  final String audioWord;
  final String colorHex;

  LetterModel({
    required this.id,
    required this.letter,
    required this.name,
    required this.word,
    required this.imageAsset,
    required this.audioLetter,
    required this.audioWord,
    required this.colorHex,
  });

  // 🧹 نقطة التطبيع الوحيدة لمسارات الملفات: القاعدة المعتمدة بالمشروع أن المسارات
  // تُخزَّن بالبيانات "نسبةً لمجلد assets" (مثل images/letters/asad.png) بدون بادئة assets/.
  static String _normalizeAssetPath(String? raw) {
    var path = (raw ?? '').trim();
    while (path.startsWith('assets/')) {
      path = path.substring('assets/'.length);
    }
    return path;
  }

  factory LetterModel.fromJson(Map<String, dynamic> json) {
    return LetterModel(
      // 🛠️ تم تعديل هذا السطر ليتحول الـ id إلى String بأمان سواء كان رقم أو نص
      id: json['id']?.toString() ?? '',
      letter: json['letter'] ?? '',
      name: json['name'] ?? '',
      word: json['word'] ?? '',
      imageAsset: _normalizeAssetPath(json['imageAsset']),
      audioLetter: _normalizeAssetPath(json['audioLetter']),
      audioWord: _normalizeAssetPath(json['audioWord']),
      colorHex: json['colorHex'] ?? '#2196F3',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'letter': letter,
      'name': name,
      'word': word,
      'imageAsset': imageAsset,
      'audioLetter': audioLetter,
      'audioWord': audioWord,
      'colorHex': colorHex,
    };
  }
}