class LetterModel {
  final String id;
  final String letter;
  final String name;
  final String word;
  final String haraka; // حقل جديد لتحديد الحركة (فتحة، ضمة، كسرة)
  final String imageAsset;
  final String audioName;     
  final String combinedAudio; 
  final String colorHex;

  String get nameAudioAlias => audioName;

  LetterModel({
    required this.id,
    required this.letter,
    required this.name,
    required this.word,
    required this.haraka,
    required this.imageAsset,
    required this.audioName,
    required this.combinedAudio,
    required this.colorHex,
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
      id: json['id']?.toString() ?? '',
      letter: json['letter']?.toString() ?? '',
      name: json['letterName']?.toString() ?? json['name']?.toString() ?? '',
      word: json['word']?.toString() ?? '',
      haraka: json['haraka']?.toString() ?? 'fatha',
      imageAsset: _normalizeAssetPath(json['imageAsset']?.toString()),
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
      'haraka': haraka,
      'nameAudio': audioName,
      'combinedAudio': combinedAudio,
      'imageAsset': imageAsset,
      'colorHex': colorHex,
    };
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