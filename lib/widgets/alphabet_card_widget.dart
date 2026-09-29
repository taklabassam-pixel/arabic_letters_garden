import 'package:flutter/material.dart';

class AlphabetCardWidget extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTapAudio;

  const AlphabetCardWidget({
    Key? key,
    required this.item,
    required this.onTapAudio,
  }) : super(key: key);

  String _getPureLetter(String rawLetter) {
    return rawLetter
        .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final String rawLetter = item['letter'] ?? item['displayLetter'] ?? '';
    final String pureLetter = _getPureLetter(rawLetter);
    final String displayLetter = item['letter'] ?? item['displayLetter'] ?? '';
    final String word = item['word'] ?? '';
    final String imageAsset = item['imageAsset'] ?? '';

    // رفع الحروف التي لها امتداد سفلي
    final bool isTallOrDescenderLetter = ['ج', 'ح', 'خ', 'ع', 'غ'].contains(pureLetter);

    // الألوان بوضوح تام (أحمر قاني صريح)
    const Color exactRedColor = Color(0xFFB71C1C); 
    const Color exactBlackColor = Colors.black;

    return Container(
      margin: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardHeight = constraints.maxHeight;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // 🔤 1. الحرف الكبير في الأعلى (مرفوع للحروف المحددة)
                Transform.translate(
                  offset: Offset(0, isTallOrDescenderLetter ? -cardHeight * 0.04 : 0),
                  child: Padding(
                    padding: EdgeInsets.only(top: cardHeight * 0.01),
                    child: Text(
                      pureLetter,
                      style: TextStyle(
                        fontSize: cardHeight * 0.22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                  ),
                ),

                // 🖼️ 2. صورة الكرتون في المنتصف
                SizedBox(
                  height: cardHeight * 0.38,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Image.asset(
                      imageAsset.startsWith('assets/') ? imageAsset : 'assets/$imageAsset',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                    ),
                  ),
                ),

                // 🔤 3. الحرف المشكول والشرطة والكلمة في الأسفل
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  textDirection: TextDirection.rtl,
                  children: [
                    // الحرف المشكول السفلي (أحمر قاني)
                    Text(
                      displayLetter,
                      style: TextStyle(
                        fontSize: cardHeight * 0.09,
                        fontWeight: FontWeight.w900,
                        color: exactRedColor,
                      ),
                    ),
                    // الشرطة الفاصلة (أسود صريح ومكبرة)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0),
                      child: Text(
                        '-',
                        style: TextStyle(
                          fontSize: cardHeight * 0.095,
                          fontWeight: FontWeight.w900,
                          color: exactBlackColor,
                        ),
                      ),
                    ),
                    // الكلمة مع الحرف الأول الملون بالأحمر القاني
                    _buildHighlightedWord(word, exactRedColor, cardHeight * 0.085),
                  ],
                ),

                // 🔊 4. زر الاستماع للصوت
                SizedBox(
                  height: cardHeight * 0.13,
                  child: ElevatedButton.icon(
                    onPressed: onTapAudio,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    ),
                    icon: const Icon(Icons.volume_up, size: 18),
                    label: const Text(
                      'استمع',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHighlightedWord(String fullWord, Color highlightColor, double fontSize) {
    if (fullWord.isEmpty) return const SizedBox.shrink();

    String targetChar = fullWord[0];
    String remainingChars = fullWord.substring(1);

    return RichText(
      textDirection: TextDirection.rtl,
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
        children: [
          TextSpan(
            text: targetChar,
            style: TextStyle(
              color: highlightColor,
              shadows: const [
                Shadow(
                  blurRadius: 2.0,
                  color: Colors.black26,
                  offset: Offset(1.0, 1.0),
                ),
              ],
            ),
          ),
          TextSpan(
            text: remainingChars,
            style: const TextStyle(
              color: Color(0xFF37474F),
            ),
          ),
        ],
      ),
    );
  }
}