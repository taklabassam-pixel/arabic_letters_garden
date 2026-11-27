const gameData = [
  // 🦁 الحيوانات (10)
  {
    id: 'asad',
    letter: 'أ',
    word: 'أَسَدٌ',
    imagePath: '../../assets/images/letters/asad.webp',
    audioPath: './assets/audio/words/asad.mp3',
    letterAudioPath: '../../assets/audio/letter_word/alif_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/alif_fatha_2.mp3'
  },
  {
    id: 'ankabut',
    letter: 'ع',
    word: 'عَنْكَبُوتٌ',
    imagePath: '../../assets/images/letters/ankabut.webp',
    audioPath: './assets/audio/words/ankabut.mp3',
    letterAudioPath: '../../assets/audio/letter_word/ain_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ain_fatha_2.mp3'
  },
  {
    id: 'batta',
    letter: 'ب',
    word: 'بَطَّةٌ',
    imagePath: '../../assets/images/letters/batta.webp',
    audioPath: './assets/audio/words/batta.mp3',
    letterAudioPath: '../../assets/audio/letter_word/baa_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/baa_fatha_2.mp3'
  },
  {
    id: 'jamal',
    letter: 'ج',
    word: 'جَمَلٌ',
    imagePath: '../../assets/images/letters/jamal.webp',
    audioPath: './assets/audio/words/jamal.mp3',
    letterAudioPath: '../../assets/audio/letter_word/jeem_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/jeem_fatha_2.mp3'
  },
  {
    id: 'wurud',
    letter: 'و',
    word: 'وُرُودٌ',
    imagePath: '../../assets/images/letters/wurud.webp',
    audioPath: './assets/audio/words/wurud.mp3',
    letterAudioPath: '../../assets/audio/letter_word/waw_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/waw_damma_2.mp3'
  },
  {
    id: 'hisan',
    letter: 'ح',
    word: 'حِصَانٌ',
    imagePath: '../../assets/images/letters/hisan.webp',
    audioPath: './assets/audio/words/hisan.mp3',
    letterAudioPath: '../../assets/audio/letter_word/haa_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/haa_kasra_2.mp3'
  },
  {
    id: 'dolfeen',
    letter: 'د',
    word: 'دُلفينٌ',
    imagePath: '../../assets/images/letters/dolfeen.webp',
    audioPath: './assets/audio/words/dolfeen.mp3',
    letterAudioPath: '../../assets/audio/letter_word/daal_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/dal_damma_2.mp3'
  },
  {
    id: 'dhib',
    letter: 'ذ',
    word: 'ذِئْبٌ',
    imagePath: '../../assets/images/letters/dhib.webp',
    audioPath: './assets/audio/words/dhib.mp3',
    letterAudioPath: '../../assets/audio/letter_word/dhal_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/dhal_kasra_2.mp3'
  },
  {
    id: 'zarafa',
    letter: 'ز',
    word: 'زَرَافَةٌ',
    imagePath: '../../assets/images/letters/zarafa.webp',
    audioPath: './assets/audio/words/zarafa.mp3',
    letterAudioPath: '../../assets/audio/letter_word/zay_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/zay_fatha_2.mp3'
  },
  {
    id: 'samaka',
    letter: 'س',
    word: 'سَمَكَةٌ',
    imagePath: '../../assets/images/letters/samaka.webp',
    audioPath: './assets/audio/words/samaka.mp3',
    letterAudioPath: '../../assets/audio/letter_word/seen_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/seen_fatha_2.mp3'
  },
  {
    id: 'feel',
    letter: 'ف',
    word: 'فِيلٌ',
    imagePath: '../../assets/images/letters/feel.webp',
    audioPath: './assets/audio/words/feel.mp3',
    letterAudioPath: '../../assets/audio/letter_word/faa_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/faa_kasra_2.mp3'
  },
  {
    id: 'qitta',
    letter: 'ق',
    word: 'قِطَّةٌ',
    imagePath: '../../assets/images/letters/qitta.webp',
    audioPath: './assets/audio/words/qitta.mp3',
    letterAudioPath: '../../assets/audio/letter_word/qaf_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/qi_qitta.mp3'
  },
  {
    id: 'qird',
    letter: 'ق',
    word: 'قِرْدٌ',
    imagePath: '../../assets/images/letters/qird.webp',
    audioPath: './assets/audio/words/qird.mp3',
    letterAudioPath: '../../assets/audio/letter_word/qaf_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/qaf_kasra_2.mp3'
  },


  // 🍎 الفواكه والطبيعة (10)
  {
    id: 'tuffaha',
    letter: 'ت',
    word: 'تُفَّاحَةٌ',
    imagePath: '../../assets/images/letters/tuffaha.webp',
    audioPath: './assets/audio/words/tuffaha.mp3',
    letterAudioPath: '../../assets/audio/letter_word/taa_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/taa_damma_2.mp3'
  },
  {
    id: 'mawza',
    letter: 'م',
    word: 'مَوْزَةٌ',
    imagePath: '../../assets/images/letters/mawza.webp',
    audioPath: './assets/audio/words/mawza.mp3',
    letterAudioPath: '../../assets/audio/letter_word/meem_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/meem_fatha_2.mp3'
  },
  {
    id: 'burtuqal',
    letter: 'ب',
    word: 'بُرْتُقَالٌ',
    imagePath: '../../assets/images/letters/burtuqala.webp',
    audioPath: './assets/audio/words/burtuqala.mp3',
    letterAudioPath: '../../assets/audio/letter_word/baa_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/baa_damma_2.mp3'
  },
  {
    id: 'teen',
    letter: 'ت',
    word: 'تِينٌ',
    imagePath: '../../assets/images/letters/teen.webp',
    audioPath: './assets/audio/words/teen.mp3',
    letterAudioPath: '../../assets/audio/letter_word/taa_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/te_teen.mp3'
  },
  {
    id: 'timsah',
    letter: 'ت',
    word: 'تِمْسَاحٌ',
    imagePath: '../../assets/images/letters/timsah.webp',
    audioPath: './assets/audio/words/timsah.mp3',
    letterAudioPath: '../../assets/audio/letter_word/taa_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/taa_kasra_2.mp3'
  },

  {
    id: 'thum',
    letter: 'ث',
    word: 'ثُومٌ',
    imagePath: '../../assets/images/letters/thum.webp',
    audioPath: './assets/audio/words/thum.mp3',
    letterAudioPath: '../../assets/audio/letter_word/thaa_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/thu_thum.mp3'
  },
  {
    id: 'thuban',
    letter: 'ث',
    word: 'ثُعْبَانٌ',
    imagePath: '../../assets/images/letters/thuban.webp',
    audioPath: './assets/audio/words/thuban.mp3',
    letterAudioPath: '../../assets/audio/letter_word/thaa_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/thaa_damma_2.mp3'
  },

  {
    id: 'rumman',
    letter: 'ر',
    word: 'رُمَّانٌ',
    imagePath: '../../assets/images/letters/rumman.webp',
    audioPath: './assets/audio/words/rumman.mp3',
    letterAudioPath: '../../assets/audio/letter_word/raa_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/raa_damma_2.mp3'
  },
  {
    id: 'zaytun',
    letter: 'ز',
    word: 'زَيْتُونٌ',
    imagePath: '../../assets/images/letters/zaytun.webp',
    audioPath: './assets/audio/words/zaytun.mp3',
    letterAudioPath: '../../assets/audio/letter_word/zay_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/za_zaytun.mp3'
  },
  {
    id: 'inab',
    letter: 'ع',
    word: 'عِنَبٌ',
    imagePath: '../../assets/images/letters/inab.webp',
    audioPath: './assets/audio/words/inab.mp3',
    letterAudioPath: '../../assets/audio/letter_word/ain_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/i_inab.mp3'
  },
  {
    id: 'ijl',
    letter: 'ع',
    word: 'عِجْلٌ',
    imagePath: '../../assets/images/letters/ijl.webp',
    audioPath: './assets/audio/words/ijl.mp3',
    letterAudioPath: '../../assets/audio/letter_word/ain_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ain_kasra_2.mp3'
  },
  {
    id: 'ferjar',
    letter: 'ف',
    word: 'فِرْجَارٌ',
    imagePath: '../../assets/images/letters/ferjar.webp',
    audioPath: './assets/audio/words/ferjar.mp3',
    letterAudioPath: '../../assets/audio/letter_word/faa_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/fe_ferjar.mp3'
  },
  {
    id: 'laymun',
    letter: 'ل',
    word: 'لَيْمُونٌ',
    imagePath: '../../assets/images/letters/laymun.webp',
    audioPath: './assets/audio/words/laymun.mp3',
    letterAudioPath: '../../assets/audio/letter_word/lam_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/la_laymun.mp3'
  },
  
  // 🧸 الأشياء والأدوات (10)
  {
    id: 'ibriq',
    letter: 'إ',
    word: 'إِبْرِيقٌ',
    imagePath: '../../assets/images/letters/ibriq.webp',
    audioPath: './assets/audio/words/ibriq.mp3',
    letterAudioPath: '../../assets/audio/letter_word/alif_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/alif_kasra_2.mp3'
  },
  {
    id: 'bab',
    letter: 'ب',
    word: 'بَابٌ',
    imagePath: '../../assets/images/letters/bab.webp',
    audioPath: './assets/audio/words/bab.mp3',
    letterAudioPath: '../../assets/audio/letter_word/baa_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ba_bab.mp3'
  },
  {
    id: 'hut',
    letter: 'ح',
    word: 'حُوتٌ',
    imagePath: '../../assets/images/letters/hut.webp',
    audioPath: './assets/audio/words/hut.mp3',
    letterAudioPath: '../../assets/audio/letter_word/haa_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/haa_damma_2.mp3'
  },
  {
    id: 'bitiq',
    letter: 'ب',
    word: 'بِطِّيخٌ',
    imagePath: '../../assets/images/letters/bitiq.webp',
    audioPath: './assets/audio/words/bitiq.mp3',
    letterAudioPath: '../../assets/audio/letter_word/baa_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/baa_kasra_2.mp3'
  },
  {
    id: 'ddabu2',
    letter: 'ض',
    word: 'ضَبُعٌ',
    imagePath: '../../assets/images/letters/ddabu2.webp',
    audioPath: './assets/audio/words/ddabu2.mp3',
    letterAudioPath: '../../assets/audio/letter_word/dad_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/dad_fatha_2.mp3'
  },
  {
    id: 'ddifda2',
    letter: 'ض',
    word: 'ضِفْدَعٌ',
    imagePath: '../../assets/images/letters/ddifda2.webp',
    audioPath: './assets/audio/words/ddifda2.mp3',
    letterAudioPath: '../../assets/audio/letter_word/dad_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/dad_kasra_2.mp3'
  },
  {
  id: 'deek',
  letter: 'د',
  word: 'دِيكٌ',
  imagePath: '../../assets/images/letters/deek.webp',
  audioPath: './assets/audio/words/deek.mp3',
  letterAudioPath: '../../assets/audio/letter_word/daal_kasra_1.mp3',
  pictureAudioPath: '../../assets/audio/letter_word/daal_kasra_2.mp3'
  },
  {
    id: 'taj',
    letter: 'ت',
    word: 'تَاجٌ',
    imagePath: '../../assets/images/letters/taj.webp',
    audioPath: './assets/audio/words/taj.mp3',
    letterAudioPath: '../../assets/audio/letter_word/taa_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ta_taj.mp3'
  },
  {
    id: 'kura',
    letter: 'ك',
    word: 'كُرَةٌ',
    imagePath: '../../assets/images/letters/kura.webp',
    audioPath: './assets/audio/words/kura.mp3',
    letterAudioPath: '../../assets/audio/letter_word/kaf_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/kaf_damma_2.mp3'
  },
  {
    id: 'dhayl',
    letter: 'ذ',
    word: 'ذَيْلٌ',
    imagePath: '../../assets/images/letters/dhayl.webp',
    audioPath: './assets/audio/words/dhayl.mp3',
    letterAudioPath: '../../assets/audio/letter_word/daal_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/dhal_fatha_2.mp3'
  },
  {
    id: 'dhubaba',
    letter: 'ذ',
    word: 'ذُبَابَةٌ',
    imagePath: '../../assets/images/letters/dhubaba.webp',
    audioPath: './assets/audio/words/dhubaba.mp3',
    letterAudioPath: '../../assets/audio/letter_word/daal_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/dhal_damma_2.mp3'
  },
  {
    id: 'tamr',
    letter: 'ت',
    word: 'تَمْرٌ',
    imagePath: '../../assets/images/letters/tamr.webp',
    audioPath: './assets/audio/words/tamr.mp3',
    letterAudioPath: '../../assets/audio/letter_word/taa_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/taa_fatha_2.mp3'
  },
  {
    id: 'farasha',
    letter: 'ف',
    word: 'فَرَاشَةٌ',
    imagePath: '../../assets/images/letters/farasha.webp',
    audioPath: './assets/audio/words/farasha.mp3',
    letterAudioPath: '../../assets/audio/letter_word/faa_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/faa_fatha_2.mp3'
  },
  {
    id: 'jaras',
    letter: 'ج',
    word: 'جَرَسٌ',
    imagePath: '../../assets/images/letters/jaras.webp',
    audioPath: './assets/audio/words/jaras.mp3',
    letterAudioPath: '../../assets/audio/letter_word/jeem_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ja_jaras.mp3'
  },
 {
    id: 'hadiya',
    letter: 'ه',
    word: 'هَدِيَّةٌ',
    imagePath: '../../assets/images/letters/hadiya.webp',
    audioPath: './assets/audio/words/hadiya.mp3',
    letterAudioPath: '../../assets/audio/letter_word/ha_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ha_fatha_2.mp3'
  },
  {
    id: 'hamama',
    letter: 'ح',
    word: 'حَمَامَةٌ',
    imagePath: '../../assets/images/letters/hamama.webp',
    audioPath: './assets/audio/words/hamama.mp3',
    letterAudioPath: '../../assets/audio/letter_word/haa_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/haa_fatha_2.mp3'
  },
  {
    id: 'fulla',
    letter: 'ف',
    word: 'فُلَّةٌ',
    imagePath: '../../assets/images/letters/fulla.webp',
    audioPath: './assets/audio/words/fulla.mp3',
    letterAudioPath: '../../assets/audio/letter_word/faa_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/faa_damma_2.mp3'
  },
  {
    id: 'darraja',
    letter: 'د',
    word: 'دَرَّاجَةٌ',
    imagePath: '../../assets/images/letters/darraja.webp',
    audioPath: './assets/audio/words/darraja.mp3',
    letterAudioPath: '../../assets/audio/letter_word/daal_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/dal_fatha_2.mp3'
  },
  {
    id: 'ghazal',
    letter: 'غ',
    word: 'غَزَالٌ',
    imagePath: '../../assets/images/letters/ghazal.webp',
    audioPath: './assets/audio/words/ghazal.mp3',
    letterAudioPath: '../../assets/audio/letter_word/ghayn_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ghayn_fatha_2.mp3'
  },
  {
    id: 'zahra',
    letter: 'ز',
    word: 'زَهْرَةٌ',
    imagePath: '../../assets/images/letters/zahra.webp',
    audioPath: './assets/audio/words/zahra.mp3',
    letterAudioPath: '../../assets/audio/letter_word/zay_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/za_zahra.mp3'
  },
  {
    id: 'sayyara',
    letter: 'س',
    word: 'سَيَّارَةٌ',
    imagePath: '../../assets/images/letters/sayyara.webp',
    audioPath: './assets/audio/words/sayyara.mp3',
    letterAudioPath: '../../assets/audio/letter_word/seen_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/sa_sayyara.mp3'
  },
  {
    id: 'ghurab',
    letter: 'غ',
    word: 'غُرَابٌ',
    imagePath: '../../assets/images/letters/ghurab.webp',
    audioPath: './assets/audio/words/ghurab.mp3',
    letterAudioPath: '../../assets/audio/letter_word/ghayn_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ghayn_damma_2.mp3'
  },
  {
    id: 'ghitaa',
    letter: 'غ',
    word: 'غِطَاءٌ',
    imagePath: '../../assets/images/letters/ghitaa.webp',
    audioPath: './assets/audio/words/ghitaa.mp3',
    letterAudioPath: '../../assets/audio/letter_word/ghayn_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/ghayn_kasra_2.mp3'
  },
  {
    id: 'qamar',
    letter: 'ق',
    word: 'قَمَرٌ',
    imagePath: '../../assets/images/letters/qamar.webp',
    audioPath: './assets/audio/words/qamar.mp3',
    letterAudioPath: '../../assets/audio/letter_word/qaf_fatha_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/qaf_fatha_2.mp3'
  },
  {
    id: 'jurdh',
    letter: 'ج',
    word: 'جُرْذٌ',
    imagePath: '../../assets/images/letters/jurdh.webp',
    audioPath: './assets/audio/words/jurdh.mp3',
    letterAudioPath: '../../assets/audio/letter_word/jeem_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/jeem_damma_2.mp3'
  },
  {
    id: 'kitab',
    letter: 'ك',
    word: 'كِتَابٌ',
    imagePath: '../../assets/images/letters/kitab.webp',
    audioPath: './assets/audio/words/kitab.mp3',
    letterAudioPath: '../../assets/audio/letter_word/kaf_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/kaf_kasra_2.mp3'
  },
  {
    id: 'khubz',
    letter: 'خ',
    word: 'خُبْزٌ',
    imagePath: '../../assets/images/letters/khubz.webp',
    audioPath: './assets/audio/words/khubz.mp3',
    letterAudioPath: '../../assets/audio/letter_word/kha_damma_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/kha_damma_2.mp3'
  },
  {
    id: 'miqass',
    letter: 'م',
    word: 'مِقَصٌّ',
    imagePath: '../../assets/images/letters/miqass.webp',
    audioPath: './assets/audio/words/miqass.mp3',
    letterAudioPath: '../../assets/audio/letter_word/meem_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/meem_kasra_2.mp3'
  },
  {
    id: 'miftah',
    letter: 'م',
    word: 'مِفْتَاحٌ',
    imagePath: '../../assets/images/letters/miftah.webp',
    audioPath: './assets/audio/words/miftah.mp3',
    letterAudioPath: '../../assets/audio/letter_word/meem_kasra_1.mp3',
    pictureAudioPath: '../../assets/audio/letter_word/mi_miftah.mp3'
  }
];

const educationalItems = gameData;

