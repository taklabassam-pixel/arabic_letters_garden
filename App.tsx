import React, { useRef, useMemo, useEffect, useState, useCallback } from 'react';

// ==========================================
// 1. الأنواع والبيانات المساعدة (Types & Data)
// ==========================================
export type DialogueState = 'ASK_GENDER' | 'ASK_LETTER' | 'ASK_NAME' | 'WELCOME';

export interface NamePattern {
  name: string;
  gender: 'boy' | 'girl';
}

// قاعدة بيانات مصغرة للأسماء (يمكن ربطها بقاعدتك الحالية)
const KNOWN_NAME_PATTERNS: NamePattern[] = [
  { name: 'أحمد', gender: 'boy' },
  { name: 'أمير', gender: 'boy' },
  { name: 'إبراهيم', gender: 'boy' },
  { name: 'آدم', gender: 'boy' },
  { name: 'باسم', gender: 'boy' },
  { name: 'بدر', gender: 'boy' },
  { name: 'تامر', gender: 'boy' },
  { name: 'جاسم', gender: 'boy' },
  { name: 'حسام', gender: 'boy' },
  { name: 'خالد', gender: 'boy' },
  { name: 'داوود', gender: 'boy' },
  { name: 'رامي', gender: 'boy' },
  { name: 'سليم', gender: 'boy' },
  { name: 'عمر', gender: 'boy' },
  { name: 'محمد', gender: 'boy' },
  { name: 'أمل', gender: 'girl' },
  { name: 'أميرة', gender: 'girl' },
  { name: 'آية', gender: 'girl' },
  { name: 'بسمة', gender: 'girl' },
  { name: 'تالا', gender: 'girl' },
  { name: 'جنى', gender: 'girl' },
  { name: 'حبيبة', gender: 'girl' },
  { name: 'دينا', gender: 'girl' },
  { name: 'ريم', gender: 'girl' },
  { name: 'سلمى', gender: 'girl' },
  { name: 'مريم', gender: 'girl' },
  { name: 'نور', gender: 'girl' },
  { name: 'ياسمين', gender: 'girl' },
];

// مسار الموارد المساعدة
const assetUrl = (path: string) => path;

// ==========================================
// 2. المكون الرئيسي للتطبيق
// ==========================================
export default function GardenWelcomeApp() {
  const [currentScreen, setCurrentScreen] = useState<'welcome' | 'main_garden'>('welcome');
  const [dialogueState, setDialogueState] = useState<DialogueState>('ASK_GENDER');

  const [childName, setChildName] = useState<string>('');
  const [childGender, setChildGender] = useState<'boy' | 'girl' | null>(null);
  const [selectedLetter, setSelectedLetter] = useState<string>('');

  const [isAudioPlaying, setIsAudioPlaying] = useState<boolean>(false);
  const [isIntroAudioFinished, setIsIntroAudioFinished] = useState<boolean>(false);

  const audioRef = useRef<HTMLAudioElement | null>(null);

  // حساب الحروف المتاحة بحسب الجنس المختار
  const availableLetters = useMemo(() => {
    if (!childGender) return [];
    const genderNames = KNOWN_NAME_PATTERNS.filter((p) => p.gender === childGender);
    const lettersSet = new Set<string>();
    genderNames.forEach((item) => {
      const firstChar = item.name.trim().charAt(0);
      const normalizedChar = ['أ', 'إ', 'آ'].includes(firstChar) ? 'أ' : firstChar;
      lettersSet.add(normalizedChar);
    });
    return Array.from(lettersSet).sort((a, b) => a.localeCompare(b, 'ar'));
  }, [childGender]);

  // حساب الأسماء المفلترة بحسب الجنس والحرف
  const filteredNames = useMemo<string[]>(() => {
    if (!selectedLetter || !childGender) return [];
    return KNOWN_NAME_PATTERNS
      .filter((p) => p.gender === childGender)
      .map((p) => p.name)
      .filter((nameVal: string) => {
        const firstChar = nameVal.trim().charAt(0);
        const normalizedChar = ['أ', 'إ', 'آ'].includes(firstChar) ? 'أ' : firstChar;
        return normalizedChar === selectedLetter;
      });
  }, [childGender, selectedLetter]);

  // 1. اختيار الجنس
  const handleSelectGender = (gender: 'boy' | 'girl') => {
    setChildGender(gender);
    setSelectedLetter('');
    setDialogueState('ASK_LETTER');
  };

  // 2. اختيار الحرف
  const handleSelectLetter = (letter: string) => {
    setSelectedLetter(letter);
    setDialogueState('ASK_NAME');
  };

  // 3. اختيار الاسم ثم الانتقال المباشر للحديقة
  const handleSelectName = (name: string) => {
    setChildName(name);
    setDialogueState('WELCOME');
    
    // الانتقال للواجهة الرئيسية للحديقة بعد اختيار الاسم
    setTimeout(() => {
      setCurrentScreen('main_garden');
    }, 1200);
  };

  // نص كلام البومة التفاعلي الخاص بحديقة الحروف
  const getOwlSpeech = useCallback((): string => {
    const isGirl = childGender === 'girl';
    const shatraText = isGirl ? 'يا شاطرة' : 'يا شاطر';
    const esmekText = isGirl ? 'اسمِك' : 'اسمَك';
    const chooseActionText = isGirl ? 'اختاري' : 'اختار';

    switch (dialogueState) {
      case 'ASK_GENDER':
        return 'أهلاً وسهلاً يا أبطال! أنا البومة كوكو 🦉.. مرحباً بكم في حديقة الحروف الناطقة! مين بدو يلعب معنا اليوم؟ انتَ أو انتِ؟';

      case 'ASK_LETTER':
        return `شو أول حرف من ${esmekText} ${shatraText}؟ 🌸`;

      case 'ASK_NAME':
        return `ممتاز يلّاك! ${chooseActionText} ${esmekText} الحلو من القائمة 🎈`;

      case 'WELCOME':
        return `أهلاً يا بطل الحروف ${childName}! 🥳 هيا بنا لنكتشف حديقتنا الناطقة معاً!`;

      default:
        return '';
    }
  }, [childGender, childName, dialogueState]);

  // التسلسل الصوتي التلقائي لكل مرحلة من المراحل
  useEffect(() => {
    let activeAudio: HTMLAudioElement | null = null;
    let isCancelled = false;

    const playAudioSequence = async () => {
      if (dialogueState === 'ASK_LETTER' && childGender) {
        const fileName = childGender === 'girl' ? 'Shou_ya_shatra.mp3' : 'Shou_ya_shater.mp3';
        activeAudio = new Audio(assetUrl(`/audio/static/${fileName}`));

        setIsAudioPlaying(true);
        activeAudio.play().catch((err) => console.error('خطأ في تشغيل الصوت:', err));
        activeAudio.onended = () => {
          if (!isCancelled) setIsAudioPlaying(false);
        };

      } else if (dialogueState === 'ASK_NAME' && childGender) {
        const fileName = childGender === 'girl' ? 'Yalla_esmek.mp3' : 'Yalla_esmak.mp3';
        activeAudio = new Audio(assetUrl(`/audio/static/${fileName}`));

        setIsAudioPlaying(true);
        activeAudio.play().catch((err) => console.error('خطأ في تشغيل الصوت:', err));
        activeAudio.onended = () => {
          if (!isCancelled) setIsAudioPlaying(false);
        };

      } else if (dialogueState === 'WELCOME' && childName) {
        const fileName = `اهلاَ_يا_${childName}.wav`;
        const nameAudioPath = assetUrl(`/audio/ahlan_names/${fileName}`);

        setIsAudioPlaying(true);
        const nameAudio = new Audio(nameAudioPath);
        activeAudio = nameAudio;

        nameAudio.play().then(() => {
          nameAudio.onended = () => {
            if (!isCancelled) setIsAudioPlaying(false);
          };
        }).catch(() => {
          if (!isCancelled) setIsAudioPlaying(false);
        });
      } else {
        setIsAudioPlaying(false);
      }
    };

    playAudioSequence();

    return () => {
      isCancelled = true;
      setIsAudioPlaying(false);
      if (activeAudio) {
        activeAudio.pause();
        activeAudio.currentTime = 0;
      }
    };
  }, [dialogueState, childGender, childName]);

  // تشغيل الصوت الترحيبي الأول للبومة
  const playOwlWelcome = () => {
    setIsAudioPlaying(true);

    if (audioRef.current) {
      audioRef.current.src = assetUrl("/audio/static/ahlan_wasahlan.mp3");
      audioRef.current.currentTime = 0;

      audioRef.current.play().catch((error) => {
        console.error("خطأ في تشغيل الصوت الترحيبي:", error);
        setIsAudioPlaying(false);
        setIsIntroAudioFinished(true);
      });

      audioRef.current.onended = () => {
        setIsAudioPlaying(false);
        setIsIntroAudioFinished(true);
      };
    } else {
      setTimeout(() => {
        setIsAudioPlaying(false);
        setIsIntroAudioFinished(true);
      }, 2500);
    }
  };

  // إعادة الضبط للبداية
  const resetToHome = () => {
    setChildGender(null);
    setSelectedLetter('');
    setChildName('');
    setDialogueState('ASK_GENDER');
    setIsIntroAudioFinished(false);
    setCurrentScreen('welcome');
  };

  return (
    <div className="min-h-screen bg-gradient-to-b from-emerald-950 via-teal-900 to-slate-950 text-white relative overflow-hidden select-none flex flex-col justify-between" dir="rtl">
      
      {/* عنصر الصوت المرجعي */}
      <audio ref={audioRef} />

      {/* هيدر التطبيق */}
      <header className="relative z-20 flex justify-between items-center p-4 md:px-8 bg-emerald-900/60 backdrop-blur-md border-b border-emerald-500/20">
        <div className="flex items-center gap-2 cursor-pointer" onClick={resetToHome}>
          <span className="text-3xl animate-bounce">🌸</span>
          <span className="text-2xl font-black bg-gradient-to-r from-green-300 via-amber-300 to-emerald-200 bg-clip-text text-transparent">
            حديقة الحروف الناطقة
          </span>
        </div>

        <button
          onClick={resetToHome}
          className="px-4 py-2 rounded-xl text-sm font-semibold bg-white/10 hover:bg-white/20 transition-all flex items-center gap-1 border border-white/10"
        >
          ↩️ البداية
        </button>
      </header>

      {/* المحتوى الرئيسي */}
      <main className="relative z-10 flex-1 flex flex-col items-center justify-center p-4 text-center">
        
        {currentScreen === 'welcome' ? (
          <div className="flex flex-col items-center gap-5 max-w-xl w-full mx-auto my-auto">
            
            {/* البومة التفاعلية */}
            <div 
              onClick={playOwlWelcome}
              className={`w-40 h-40 md:w-48 md:h-48 relative flex items-center justify-center cursor-pointer transition-transform duration-300 ${
                isAudioPlaying ? 'scale-110 animate-pulse' : 'hover:scale-105'
              }`}
            >
              <div className="w-full h-full rounded-full bg-emerald-800/40 border-4 border-amber-400/60 flex items-center justify-center shadow-[0_0_40px_rgba(52,211,153,0.3)]">
                <span className="text-7xl md:text-8xl">🦉</span>
              </div>
            </div>

            {/* فقاعة كلام البومة كوكو */}
            <div className="bg-emerald-900/90 border-2 border-amber-400/50 px-6 py-4 rounded-3xl text-amber-100 font-bold text-base md:text-lg shadow-2xl backdrop-blur-md max-w-md w-full animate-fade-in">
              "{getOwlSpeech()}"
            </div>

            {/* Step 1: اختيار الجنس */}
            {dialogueState === 'ASK_GENDER' && (
              <div className="mt-2 flex flex-col items-center gap-4 w-full animate-fade-in">
                <div className="flex items-center justify-center gap-6 w-full max-w-sm">
                  <div
                    onClick={() => handleSelectGender('boy')}
                    className="group cursor-pointer bg-slate-900/80 hover:bg-emerald-950 border-2 border-blue-400/50 hover:border-blue-300 p-4 rounded-3xl transition-all duration-300 transform hover:scale-105 shadow-xl flex flex-col items-center gap-2 w-36"
                  >
                    <div className="w-20 h-20 rounded-2xl bg-blue-950/60 flex items-center justify-center text-4xl border border-blue-400/30">
                      👦
                    </div>
                    <span className="font-extrabold text-blue-300 text-lg">ولد</span>
                  </div>

                  <div
                    onClick={() => handleSelectGender('girl')}
                    className="group cursor-pointer bg-slate-900/80 hover:bg-emerald-950 border-2 border-pink-400/50 hover:border-pink-300 p-4 rounded-3xl transition-all duration-300 transform hover:scale-105 shadow-xl flex flex-col items-center gap-2 w-36"
                  >
                    <div className="w-20 h-20 rounded-2xl bg-pink-950/60 flex items-center justify-center text-4xl border border-pink-400/30">
                      👧
                    </div>
                    <span className="font-extrabold text-pink-300 text-lg">بنت</span>
                  </div>
                </div>
              </div>
            )}

            {/* Step 2: اختيار الحرف الأول */}
            {dialogueState === 'ASK_LETTER' && (
              <div className="flex flex-col items-center gap-3 w-full max-w-md animate-fade-in">
                <div className="grid grid-cols-5 gap-2 max-h-56 overflow-y-auto p-2 w-full bg-slate-900/60 rounded-2xl border border-white/10">
                  {availableLetters.map((char) => (
                    <button
                      key={char}
                      onClick={() => handleSelectLetter(char)}
                      className="p-3 bg-emerald-800/80 hover:bg-amber-400 hover:text-slate-950 font-black text-xl rounded-xl transition border border-emerald-400/30 shadow-md transform hover:scale-110"
                    >
                      {char}
                    </button>
                  ))}
                </div>
                <button
                  onClick={() => setDialogueState('ASK_GENDER')}
                  className="text-xs text-amber-300 underline mt-1"
                >
                  ↩️ تغيير الجنس
                </button>
              </div>
            )}

            {/* Step 3: اختيار اسم الطفل */}
            {dialogueState === 'ASK_NAME' && (
              <div className="flex flex-col gap-2 max-h-56 overflow-y-auto p-2 w-full max-w-xs bg-slate-900/60 rounded-2xl border border-white/10 animate-fade-in">
                {filteredNames.map((personName, i) => (
                  <button
                    key={`${personName}-${i}`}
                    onClick={() => handleSelectName(personName)}
                    className="py-2.5 bg-emerald-600 hover:bg-amber-400 hover:text-slate-950 font-bold rounded-xl transition text-lg text-white shadow-md transform hover:scale-102"
                  >
                    {personName}
                  </button>
                ))}
                <button
                  onClick={() => setDialogueState('ASK_LETTER')}
                  className="text-xs text-amber-300 underline mt-1"
                >
                  ↩️ تغيير الحرف
                </button>
              </div>
            )}

          </div>
        ) : (
          /* الشاشة الرئيسية للحديقة بعد الانتهاء من الترحيب وتخصيص الاسم */
          <div className="flex flex-col items-center gap-6 max-w-2xl w-full mx-auto my-auto animate-fade-in">
            <div className="bg-emerald-900/80 border-2 border-amber-400/50 p-6 rounded-3xl shadow-2xl backdrop-blur-md w-full">
              <h2 className="text-3xl font-black text-amber-300 mb-2">
                مرحباً بك يا {childName} 🌸
              </h2>
              <p className="text-emerald-100 text-lg mb-6">
                حرفك المميز هو ({selectedLetter})! اختر الحرف الذي تريد تتبعه وتعلمه اليوم:
              </p>

              {/* شبكة الحروف التفاعلية لتطبيق حديقة الحروف */}
              <div className="grid grid-cols-4 sm:grid-cols-6 gap-3 max-h-72 overflow-y-auto p-2">
                {['أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س'].map((char) => (
                  <div
                    key={char}
                    className={`p-4 rounded-2xl font-black text-2xl cursor-pointer transition transform hover:scale-110 shadow-lg border flex items-center justify-center ${
                      char === selectedLetter
                        ? 'bg-amber-400 text-slate-950 border-amber-200 scale-105 ring-4 ring-amber-300/50'
                        : 'bg-emerald-950/80 text-emerald-200 border-emerald-500/40 hover:bg-emerald-700'
                    }`}
                  >
                    {char}
                  </div>
                ))}
              </div>
            </div>

            <button
              onClick={resetToHome}
              className="px-6 py-2.5 bg-white/10 hover:bg-white/20 text-white font-bold rounded-xl text-sm transition"
            >
              تسجيل طفل آخر 🔄
            </button>
          </div>
        )}

      </main>

      {/* الفوتر */}
      <footer className="relative z-20 py-3 text-center text-xs text-emerald-300/60 bg-emerald-950/80 border-t border-white/5">
        حديقة الحروف الناطقة &copy; {new Date().getFullYear()} - رحلة تفاعلية مبهجة لتعلم اللغة العربية
      </footer>
    </div>
  );
}