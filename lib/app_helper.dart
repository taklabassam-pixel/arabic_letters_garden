class AppHelper {
  // تنظيف مسار الصور ليتناسب مع Image.asset
  static String getImagePath(String rawPath) {
    if (rawPath.isEmpty) return '';
    String clean = rawPath.trim();
    while (clean.startsWith('assets/assets/')) {
      clean = clean.replaceFirst('assets/', '');
    }
    if (!clean.startsWith('assets/')) {
      clean = 'assets/$clean';
    }
    return clean;
  }

  // تنظيف مسار الصوت ليتناسب مع AssetSource
  static String getAudioPath(String rawPath) {
    if (rawPath.isEmpty) return '';
    String clean = rawPath.trim();
    while (clean.startsWith('assets/assets/')) {
      clean = clean.replaceFirst('assets/', '');
    }
    if (clean.startsWith('assets/')) {
      clean = clean.replaceFirst('assets/', '');
    }
    return clean;
  }
}