class LetterModel {
  final String id;
  final String letter;
  final String name;
  final String word;
  final String imageAsset;
  final String word2;
  final String imageAsset2;
  final String word3;
  final String imageAsset3;
  final String haraka;
  final String audioName;
  final String combinedAudio;
  final String secondAudio; // الحقل الجديد
  final String colorHex;
  final String tracingAsset;
  final String svgPath;

  LetterModel({
    required this.id,
    required this.letter,
    required this.name,
    required this.word,
    required this.imageAsset,
    required this.word2,
    required this.imageAsset2,
    required this.word3,
    required this.imageAsset3,
    required this.haraka,
    required this.audioName,
    required this.combinedAudio,
    this.secondAudio = '', // قيمة افتراضية فارغة لتجنب الأخطاء
    required this.colorHex,
    required this.tracingAsset,
    required this.svgPath,
  });

  static String _normalizeAssetPath(String? raw) {
    var path = (raw ?? '').trim();
    while (path.startsWith('assets/')) {
      path = path.substring('assets/'.length);
    }
    return path;
  }

  factory LetterModel.fromJson(Map<String, dynamic> json) {
    return LetterModel(
      id: json['id'] ?? '',
      letter: json['letter'] ?? '',
      name: json['letterName'] ?? '',
      word: json['word'] ?? '',
      imageAsset: json['imageAsset'] ?? '',
      word2: json['word2'] ?? json['word'] ?? '',
      imageAsset2: json['imageAsset2'] ?? json['imageAsset'] ?? '',
      word3: json['word3'] ?? json['word'] ?? '',
      imageAsset3: json['imageAsset3'] ?? json['imageAsset'] ?? '',
      haraka: json['haraka'] ?? '',
      audioName: json['nameAudio'] ?? '',
      combinedAudio: json['combinedAudio'] ?? '',
      secondAudio: json['secondAudio'] ?? '', // ⬅️ إضافته هنا ليتم قراءته من JSON
      colorHex: json['colorHex'] ?? '#FF5722',
      tracingAsset: json['tracingAsset'] ?? '',
      svgPath: json['svgPath'] ?? '',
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
      'secondAudio': secondAudio, // ⬅️ إضافته هنا عند التصدير لملف JSON
      'imageAsset': imageAsset,
      'colorHex': colorHex,
      'tracingAsset': tracingAsset,
      'svgPath': svgPath,
    };
  }
}