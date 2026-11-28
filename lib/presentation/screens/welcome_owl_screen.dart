import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';
import 'package:arabic_letters_garden/data/names_database.dart';
import 'package:arabic_letters_garden/presentation/screens/home_screen.dart';

class OwlWelcomeScreen extends StatefulWidget {
  const OwlWelcomeScreen({Key? key}) : super(key: key);

  @override
  State<OwlWelcomeScreen> createState() => _OwlWelcomeScreenState();
}

class _OwlWelcomeScreenState extends State<OwlWelcomeScreen> {
  bool _isAudioPlaying = false;

  String _dialogueState = 'ASK_GENDER';
  String? _childGender;
  String _selectedLetter = '';
  String _childName = '';

  late final AudioPlayer _speechPlayer;
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _speechPlayer = AudioPlayer();

    _videoController = VideoPlayerController.asset('assets/video/koko_welcome.mp4')
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _isVideoInitialized = true;
          });
        }
        _videoController.setLooping(false);
      });

    _speechPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      if (state == PlayerState.playing && _isVideoInitialized) {
        _videoController.seekTo(Duration.zero);
        _videoController.play();
      } else if (state == PlayerState.completed || state == PlayerState.stopped) {
        if (_isVideoInitialized) {
          _videoController.pause();
        }
      }
    });
  }

  @override
  void dispose() {
    _speechPlayer.dispose();
    _videoController.dispose();
    super.dispose();
  }

  List<String> get availableLetters {
    if (_childGender == null) return [];
    final genderNames = KNOWN_NAME_PATTERNS.where((p) => p.gender == _childGender);
    final Set<String> lettersSet = {};
    for (var item in genderNames) {
      final firstChar = item.name.trim().substring(0, 1);
      final normalizedChar = ['أ', 'إ', 'آ'].contains(firstChar) ? 'أ' : firstChar;
      lettersSet.add(normalizedChar);
    }
    final list = lettersSet.toList();
    list.sort((a, b) => a.compareTo(b));
    return list;
  }

  List<String> get filteredNames {
    if (_selectedLetter.isEmpty || _childGender == null) return [];
    return KNOWN_NAME_PATTERNS
        .where((p) => p.gender == _childGender)
        .map((p) => p.name)
        .where((nameVal) {
          final firstChar = nameVal.trim().substring(0, 1);
          final normalizedChar = ['أ', 'إ', 'آ'].contains(firstChar) ? 'أ' : firstChar;
          return normalizedChar == _selectedLetter;
        })
        .toList();
  }

  Future<void> _waitForCurrentClipComplete() async {
    try {
      await _speechPlayer.onPlayerComplete.first.timeout(const Duration(seconds: 25));
    } catch (_) {
      // حماية من التعليق في حال انقطاع حدث الإكمال
    }
  }

  void requestNavigateToHome() {
    if (_isAudioPlaying || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _changeDialogueStateWhenIdle(String nextState) {
    if (_isAudioPlaying) return;
    setState(() {
      _dialogueState = nextState;
    });
  }

  // تعريف موحد ودقيق لتسلسل الصوت بناءً على حالة الحوار الحالية
  Future<void> _playAudioSequenceForState(String state) async {
    if (!mounted) return;
    setState(() => _isAudioPlaying = true);
    try {
      await _speechPlayer.stop();
      if (state == 'ASK_GENDER') {
        await _speechPlayer.play(AssetSource('audio/static/ahlan_wasahlan.mp3'));
        await _waitForCurrentClipComplete();
      } else if (state == 'ASK_LETTER' && _childGender != null) {
        final fileName = _childGender == 'girl' ? 'Shou_ya_shatra.mp3' : 'Shou_ya_shater.mp3';
        await _speechPlayer.play(AssetSource('audio/static/$fileName'));
        await _waitForCurrentClipComplete();
      } else if (state == 'ASK_NAME' && _childGender != null) {
        final fileName = _childGender == 'girl' ? 'Yalla_esmek.mp3' : 'Yalla_esmak.mp3';
        await _speechPlayer.play(AssetSource('audio/static/$fileName'));
        await _waitForCurrentClipComplete();
      } else if (state == 'WELCOME' && _childName.isNotEmpty) {
        final nameAudioPath = 'audio/ahlan_names/اهلاَ_يا_$_childName.mp3';
        await _speechPlayer.play(AssetSource(nameAudioPath));
        await _waitForCurrentClipComplete();
        if (!mounted) return;
        await _speechPlayer.play(AssetSource('audio/static/ayya_harf.mp3'));
        await _waitForCurrentClipComplete();
      }
    } catch (e) {
      debugPrint('Audio playback error: $e');
    } finally {
      if (mounted) {
        setState(() => _isAudioPlaying = false);
      }
    }
  }

  void _handleSelectGender(String gender) {
    if (_isAudioPlaying) return;
    setState(() {
      _childGender = gender;
      _selectedLetter = '';
      _dialogueState = 'ASK_LETTER';
    });
    _playAudioSequenceForState('ASK_LETTER');
  }

  void _handleSelectLetter(String letter) {
    if (_isAudioPlaying) return;
    setState(() {
      _selectedLetter = letter;
      _dialogueState = 'ASK_NAME';
    });
    _playAudioSequenceForState('ASK_NAME');
  }

  void _handleSelectName(String name) {
    if (_isAudioPlaying) return;
    setState(() {
      _childName = name;
      _dialogueState = 'WELCOME';
    });
    _playAudioSequenceForState('WELCOME');
  }

  String getOwlSpeech() {
    final isGirl = _childGender == 'girl';
    final shatraText = isGirl ? 'يا شاطرة' : 'يا شاطر';
    final esmekText = isGirl ? 'اسمِك' : 'اسمَك';
    final chooseActionText = isGirl ? 'اختاري' : 'اختار';

    switch (_dialogueState) {
      case 'ASK_GENDER':
        return 'أهلاً وسهلاً يا أطفال! أنا المعلّمة كوكو!، اشتقتلكن... قولولي! مين بده يتعلّم الأحرف اليوم؟ إنتَ؟ أو إنتِ؟';
      case 'ASK_LETTER':
        return 'شو أول حرف من $esmekText $shatraText؟';
      case 'ASK_NAME':
        return 'ممتاز يللّا! $chooseActionText $esmekText الحلو';
      case 'WELCOME':
        return 'أهلاً يا $_childName! أيَّ حرف بدنا نتعلّم اليوم؟';
      default:
        return '';
    }
  }

  // عند النقر على البومة: تشغيل الفيديو وتفعيل الصوت المتطابق مع المرحلة الحالية
  void _playOwlWelcomeAndListen() async {
    try {
      if (_isVideoInitialized) {
        await _videoController.seekTo(Duration.zero);
        await _videoController.play();
      }
      await _playAudioSequenceForState(_dialogueState);
    } catch (e) {
      debugPrint('Welcome audio/video error: $e');
    }
  }

  void _resetToHome() {
    if (_isAudioPlaying) return;
    setState(() {
      _childGender = null;
      _selectedLetter = '';
      _childName = '';
      _dialogueState = 'ASK_GENDER';
    });
    if (_isVideoInitialized) {
      _videoController.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030712),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: const Color(0xFF0F172A).withOpacity(0.8),
                  child: SizedBox(
                    height: 44,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Center(
                          child: GestureDetector(
                            onTap: _resetToHome,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text('', style: TextStyle(fontSize: 26)),
                                SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'حَديقةُ الحروفِ النَّاطقة',
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFFBBF24),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: ElevatedButton(
                            onPressed: _resetToHome,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white12,
                              foregroundColor: Colors.white,
                              elevation: 0,
                            ),
                            child: const Text('↩️ عودة'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.amber.withOpacity(0.6), width: 3),
                          color: const Color(0xFF1E1B4B),
                        ),
                        child: ClipOval(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (_isVideoInitialized)
                                SizedBox.expand(
                                  child: FittedBox(
                                    fit: BoxFit.cover,
                                    child: SizedBox(
                                      width: _videoController.value.size.width,
                                      height: _videoController.value.size.height,
                                      child: VideoPlayer(_videoController),
                                    ),
                                  ),
                                )
                              else
                                const Center(child: CircularProgressIndicator(color: Colors.amber)),
                              Positioned.fill(
                                child: Listener(
                                  behavior: HitTestBehavior.opaque,
                                  onPointerDown: (_) => _playOwlWelcomeAndListen(),
                                  child: Container(color: Colors.transparent),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B0764).withOpacity(0.9),
                          border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.4)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '"${getOwlSpeech()}"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFFEF3C7), fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_dialogueState == 'ASK_GENDER') ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => _handleSelectGender('boy'),
                              child: Container(
                                width: 130,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F172A),
                                  border: Border.all(color: Colors.blue.withOpacity(0.4), width: 2),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 70,
                                      child: Image.asset('assets/images/he.webp', fit: BoxFit.contain, errorBuilder: (c, e, s) => const Text('👦', style: TextStyle(fontSize: 40))),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text('أنا', style: TextStyle(color: Color(0xFF93C5FD), fontWeight: FontWeight.bold, fontSize: 16)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTap: () => _handleSelectGender('girl'),
                              child: Container(
                                width: 130,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F172A),
                                  border: Border.all(color: Colors.pink.withOpacity(0.4), width: 2),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 70,
                                      child: Image.asset('assets/images/she.webp', fit: BoxFit.contain, errorBuilder: (c, e, s) => const Text('👧', style: TextStyle(fontSize: 40))),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text('أنا', style: TextStyle(color: Color(0xFFF472B6), fontWeight: FontWeight.bold, fontSize: 16)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_dialogueState == 'ASK_LETTER') ...[
                        SizedBox(
                          height: 180,
                          width: 280,
                          child: GridView.builder(
                            itemCount: availableLetters.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
                            itemBuilder: (context, index) {
                              final char = availableLetters[index];
                              return ElevatedButton(
                                onPressed: () => _handleSelectLetter(char),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F172A),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  side: const BorderSide(color: Colors.white12),
                                ),
                                child: Text(char, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              );
                            },
                          ),
                        ),
                        TextButton(
                          onPressed: () => _changeDialogueStateWhenIdle('ASK_GENDER'),
                          child: const Text('↩️ تغيير الاختيار', style: TextStyle(color: Color(0xFFFBBF24))),
                        ),
                      ],
                      if (_dialogueState == 'ASK_NAME') ...[
                        SizedBox(
                          height: 180,
                          width: 240,
                          child: ListView.builder(
                            itemCount: filteredNames.length,
                            itemBuilder: (context, index) {
                              final name = filteredNames[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: ElevatedButton(
                                  onPressed: () => _handleSelectName(name),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF059669),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                ),
                              );
                            },
                          ),
                        ),
                        TextButton(
                          onPressed: () => _changeDialogueStateWhenIdle('ASK_LETTER'),
                          child: const Text('🔄 تغيير الحرف', style: TextStyle(color: Color(0xFFFBBF24))),
                        ),
                      ],
                      if (_dialogueState == 'WELCOME') ...[
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: requestNavigateToHome,
                          icon: const Icon(Icons.park),
                          label: const Text('الانطلاق إلى حديقة الحروف 🌸', style: TextStyle(fontSize: 18, fontFamily: 'Cairo')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFBBF24),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}