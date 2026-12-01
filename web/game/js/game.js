// js/game.js - منطق اللعبة والمستويات مع عداد الأسئلة (5 أسئلة لكل مستوى)

let currentLevel = 1;
let score = 0;
let currentTarget = null;

let isSwitchingLevel = false;

// متغيرات تتبع حالة اللعبة والتحدي
let correctStreak = 0; // عداد البطاقات المنجزة بشكل صحيح متتالي
let wrongAttempts = 0; // عداد الأخطاء المرتكبة
let isGameWindowOpen = false; // حالة نافذة اللعبة (مفتوحة/مغلقة)

// متغيرات تتبع الأسئلة
let questionCount = 0;
const questionsPerLevel = 7;

// عناصر الصوت التفاعلية
const successAudio = document.getElementById('audio-success');
const wrongAudio = document.getElementById('audio-wrong');
const wordAudioPlayer = document.getElementById('audio-word-player');

// إعدادات ومسار ملف صوت النجمة
const STAR_UNLOCK_AUDIO_PATH = './assets/audio/win_star.mp3';
let starAudioPlayer = null;
let activeTargetAudio = null;
let starSequenceToken = 0;
let deferredTargetWordText = null;
let pendingStarReward = null;
window.isPlayingStarSound = false;
window.isShowingStarCongrats = false;

function normalizeAssetPath(rawPath) {
  const original = rawPath;
  if (!rawPath || typeof rawPath !== "string") {
    console.warn("[AssetPath] مسار غير صالح أو فارغ:", original);
    return "";
  }

  let cleaned = rawPath
    .trim()
    .replace(/\\/g, "/")
    .replace(/^(\.\.\/)+/, "")
    .replace(/^\.\//, "")
    .replace(/^\/+/, "");

  // إذا كان المسار يبدأ بـ game/assets/ نحوله إلى assets/
  if (cleaned.startsWith("game/assets/")) {
    cleaned = cleaned.replace(/^game\//, "");
  }

  // نضمن وجود /arabic_letters_garden/ قبل assets/ ليطابق C:\Users\h\Desktop\arabic_letters_garden\assets\...
  const projectPath = cleaned.startsWith("arabic_letters_garden/")
    ? `/${cleaned}`
    : `/arabic_letters_garden/${cleaned}`;

  const resolvedWebUrl = new URL(projectPath, window.location.origin).href;

  console.log("[AssetPath]", {
    original,
    cleaned,
    resolvedWebUrl,
  });

  return resolvedWebUrl;
}
// إيجاد أي ملف صوتي قيد التشغيل حالياً
function getCurrentlyPlayingAudio() {
  if (starAudioPlayer && !starAudioPlayer.paused && !starAudioPlayer.ended) {
    return starAudioPlayer;
  }

  if (activeTargetAudio && !activeTargetAudio.paused && !activeTargetAudio.ended) {
    return activeTargetAudio;
  }

  if (wordAudioPlayer && !wordAudioPlayer.paused && !wordAudioPlayer.ended) {
    return wordAudioPlayer;
  }

  const successAudioElem = document.getElementById('audio-success') || successAudio;
  if (successAudioElem && !successAudioElem.paused && !successAudioElem.ended) {
    return successAudioElem;
  }

  const wrongAudioElem = document.getElementById('audio-wrong') || wrongAudio;
  if (wrongAudioElem && !wrongAudioElem.paused && !wrongAudioElem.ended) {
    return wrongAudioElem;
  }

  const allAudios = Array.from(document.querySelectorAll('audio'));
  return allAudios.find(el => !el.paused && !el.ended) || null;
}

// انتظار انتهاء الملف الصوتي الشغال حالياً
function waitForCurrentAudioToFinish(fallbackMs = 4500) {
  return new Promise(resolve => {
    const activeAudio = getCurrentlyPlayingAudio();
    if (!activeAudio) {
      resolve();
      return;
    }

    let settled = false;
    const done = () => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      activeAudio.removeEventListener('ended', done);
      activeAudio.removeEventListener('error', done);
      resolve();
    };

    const timer = setTimeout(done, fallbackMs);
    activeAudio.addEventListener('ended', done, { once: true });
    activeAudio.addEventListener('error', done, { once: true });
  });
}

// تشغيل ملف النجاح وانتظار انتهائه فعلياً قبل تفعيل دالة النجمة
function playSuccessAudioAndWait(fallbackMs = 3500) {
  return new Promise(resolve => {
    const successAudioElem =
      document.getElementById('audio-success') ||
      (typeof successAudio !== 'undefined' ? successAudio : null);

    if (!successAudioElem) {
      resolve();
      return;
    }

    let settled = false;
    const done = () => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      successAudioElem.removeEventListener('ended', done);
      successAudioElem.removeEventListener('error', done);
      resolve();
    };

    const timer = setTimeout(done, fallbackMs);
    successAudioElem.addEventListener('ended', done, { once: true });
    successAudioElem.addEventListener('error', done, { once: true });

    try {
      successAudioElem.currentTime = 0;
      const playPromise = successAudioElem.play();
      if (playPromise && typeof playPromise.catch === 'function') {
        playPromise.catch(() => done());
      }
    } catch (_) {
      done();
    }
  });
}

// إيقاف أي أصوات أخرى قبل تشغيل صوت النجمة لمنع التضارب
function stopOtherAudioForStarSound() {
  const otherAudios = [
    activeTargetAudio,
    wordAudioPlayer,
    document.getElementById('audio-success') || successAudio,
    document.getElementById('audio-wrong') || wrongAudio,
    ...Array.from(document.querySelectorAll('audio'))
  ].filter(Boolean);

  otherAudios.forEach(audioEl => {
    if (audioEl !== starAudioPlayer && !audioEl.paused) {
      try {
        audioEl.pause();
        audioEl.currentTime = 0;
      } catch (_) {}
    }
  });
}

// تشغيل ملف صوت النجمة وانتظار انتهائه
function playStarAudioAndWait(fallbackMs = 5000) {
  return new Promise(resolve => {
    if (!STAR_UNLOCK_AUDIO_PATH) {
      resolve();
      return;
    }

    stopOtherAudioForStarSound();

    if (!starAudioPlayer) {
      starAudioPlayer = new Audio();
      starAudioPlayer.preload = 'auto';
    }

    starAudioPlayer.pause();
    starAudioPlayer.currentTime = 0;
    starAudioPlayer.src = STAR_UNLOCK_AUDIO_PATH;
    window.isPlayingStarSound = true;

    let settled = false;
    const finish = () => {
      if (settled) return;
      settled = true;
      clearTimeout(safetyTimer);
      window.isPlayingStarSound = false;
      starAudioPlayer.removeEventListener('ended', finish);
      starAudioPlayer.removeEventListener('error', finish);
      resolve();
    };

    const safetyTimer = setTimeout(finish, fallbackMs);
    starAudioPlayer.addEventListener('ended', finish, { once: true });
    starAudioPlayer.addEventListener('error', finish, { once: true });

    starAudioPlayer.play().catch(() => {
      finish();
    });
  });
}

// إظهار النجمة في مكانها
function revealStarsBadge(starsCount, previousStars) {
  const starsBadge = document.getElementById('stars-badge');
  const starsMedalsElement = document.getElementById('stars-medals');
  const starsCountElement = document.getElementById('stars-count');
  if (!starsBadge) return;

  starsBadge.dataset.starsCount = String(starsCount);
  starsBadge.classList.remove('stars-hidden');
  starsBadge.classList.add('stars-attention');

  if (starsCountElement) {
    starsCountElement.textContent = String(starsCount);
  }

  if (starsMedalsElement) {
    starsMedalsElement.innerHTML = '';
    for (let i = 0; i < starsCount; i++) {
      const medal = document.createElement('span');
      medal.className = 'star-medal';
      medal.textContent = '⭐';
      if (i >= previousStars) {
        medal.classList.add('star-pulse');
      }
      starsMedalsElement.appendChild(medal);
    }
  }

  starsBadge.classList.remove('star-pulse');
  void starsBadge.offsetWidth;
  starsBadge.classList.add('star-pulse');

  setTimeout(() => {
    starsBadge.classList.remove('star-pulse');
  }, 450);
}

// دالة النجمة:
// 1. إيقاف/تجاوز عرض الكلمة المفترضة وعرض الجملة بنفس مواصفات الكلمة
// 2. تشغيل ملف صوت النجمة وإظهار النجمة في مكانها
// 3. انتظار انتهاء ملف صوت النجمة ثم إعادة الحاوية إلى حالتها الطبيعية
async function runNewStarSequence(starsCount, previousStars) {
  const token = ++starSequenceToken;
  deferredTargetWordText = null;
  window.isShowingStarCongrats = true;

  await waitForCurrentAudioToFinish();
  if (token !== starSequenceToken) return;

  const wordElement = document.getElementById('target-word');
  const previousWordText = wordElement ? wordElement.textContent : '';
  const congratsText = 'مبروك حصلت على نجمة';

  if (wordElement) {
    wordElement.dataset.preStarWord = previousWordText;
    wordElement.textContent = congratsText;
  }

  revealStarsBadge(starsCount, previousStars);
  await playStarAudioAndWait();
  if (token !== starSequenceToken) return;

  window.isShowingStarCongrats = false;
  if (wordElement) {
    if (deferredTargetWordText !== null) {
      wordElement.textContent = deferredTargetWordText;
    } else if (wordElement.textContent === congratsText) {
      wordElement.textContent = wordElement.dataset.preStarWord || '---';
    }
    delete wordElement.dataset.preStarWord;
  }
  deferredTargetWordText = null;
}

// تشغيل الصوت الذاتي للكلمة المستهدفة أو الحرف في المستوى الثالث
function playCurrentAudio() {
  if (!currentTarget) return;
  if (window.isPlayingStarSound) return;

  let audioPath = currentTarget.audioPath; // المسار الافتراضي (للمستويات 1 و 2)

  // في المستوى الثالث، نستخدم مسار الصوت الخاص بالحرف المشكول المخصص
  if (currentLevel === 3 && currentTarget.letterAudioPath) {
    audioPath = currentTarget.letterAudioPath;
  }

  if (audioPath && wordAudioPlayer) {
    wordAudioPlayer.src = normalizeAssetPath(audioPath);
    wordAudioPlayer.currentTime = 0;
    wordAudioPlayer.play().catch(err => console.log("Audio file pending:", audioPath));
  }
}

// مدة إضافية بالمللي ثانية لإبقاء جملة التهنئة ظاهرة (مثلاً 1500 = 1.5 ثانية)
const STAR_CONGRATS_EXTRA_HOLD_MS = 2000;

function waitMs(ms) {
  return new Promise(resolve => {
    const safeMs = Number.isFinite(ms) && ms > 0 ? ms : 0;
    if (safeMs <= 0) {
      resolve();
      return;
    }
    setTimeout(resolve, safeMs);
  });
}

async function runNewStarSequence(starsCount, previousStars) {
  const token = ++starSequenceToken;
  deferredTargetWordText = null;
  window.isShowingStarCongrats = true;

  await waitForCurrentAudioToFinish();
  if (token !== starSequenceToken) return;

  const cardElement = document.getElementById('target-card');
  const wordElement = document.getElementById('target-word');
  const previousWordText = wordElement ? wordElement.textContent : '';
  const congratsText = 'مبروك حصلت على نجمة';

  if (cardElement) {
    cardElement.classList.add('star-congrats-active');
  }

  if (wordElement) {
    wordElement.dataset.preStarWord = previousWordText;
    wordElement.textContent = congratsText;
    wordElement.classList.add('star-congrats-text');
  }

  revealStarsBadge(starsCount, previousStars);
  await playStarAudioAndWait();
  if (token !== starSequenceToken) return;

  if (typeof STAR_CONGRATS_EXTRA_HOLD_MS !== 'undefined') {
    await waitMs(STAR_CONGRATS_EXTRA_HOLD_MS);
    if (token !== starSequenceToken) return;
  }

  window.isShowingStarCongrats = false;

  if (cardElement) {
    cardElement.classList.remove('star-congrats-active');
  }

  if (wordElement) {
    wordElement.classList.remove('star-congrats-text');
    if (deferredTargetWordText !== null) {
      wordElement.textContent = deferredTargetWordText;
    } else if (wordElement.textContent === congratsText) {
      wordElement.textContent = wordElement.dataset.preStarWord || '---';
    }
    delete wordElement.dataset.preStarWord;
  }
  deferredTargetWordText = null;
}
// تحميل سؤال جديد (الكلمة المستهدفة + 3 خيارات صور/كلمات مطابقة بالكامل)
function loadQuestion() {
  const feedback = document.getElementById('feedback-msg');
  feedback.textContent = '';
  feedback.className = 'feedback-banner';

  if (educationalItems.length === 0) {
    console.error("educationalItems is not defined or empty.");
    return;
  }

  // التحقق من إنهاء الأسئلة الـ 5 للمستوى الحالي
  if (questionCount >= questionsPerLevel) {
    showLevelCompleteScreen();
    return;
  }

  // اختيار العنصر المستهدف ككتلة واحدة متكاملة (ID + Word + Image + Audio Paths)
  const randomIndex = Math.floor(Math.random() * educationalItems.length);
  currentTarget = educationalItems[randomIndex];

  // 🔍 تتبع للتأكد من تطابق الـ ID والمسارات في وحدة التحكم
  console.log("🎯 العنصر المستهدف الكامل:", currentTarget);

  const instruction = document.getElementById('instruction');
  const targetWord = document.getElementById('target-word');
  const optionsContainer = document.getElementById('options-container');

  optionsContainer.innerHTML = '';

  const progressText = ` (السؤال رقم ${questionCount + 1} )`;
  let nextTargetText = '---';

  // ==========================================
  // المستوى 1: الكلمة والصورة
  // ==========================================
  if (currentLevel === 1) {
    instruction.textContent = ' إختر الصورة المطابقة للكلمة -' + progressText;
    nextTargetText = currentTarget.word;

    let pool = educationalItems.filter(item => item.id !== currentTarget.id);
    pool.sort(() => Math.random() - 0.5);
    let selectedOptions = [currentTarget, pool[0], pool[1]];
    selectedOptions.sort(() => Math.random() - 0.5);

    selectedOptions.forEach(item => {
      const card = document.createElement('div');
      card.className = 'option-card';
      
      const img = document.createElement('img');
      img.src = normalizeAssetPath(normalizeAssetPath(item.imagePath););
      img.alt = item.word;
      
      img.onerror = () => {
        card.innerHTML = `<span class="option-text">${item.word}</span>`;
      };

      card.appendChild(img);
      // ✅ تمرير العنصر card هنا
      card.onclick = () => checkAnswer(item.id, card);
      optionsContainer.appendChild(card);
    });

  // ==========================================
  // المستوى 2: الحرف والكلمة
  // ==========================================
  } else if (currentLevel === 2) {
    instruction.textContent = 'اختر الكلمة التي تبدأ بهذا الحرف:' + progressText;
    nextTargetText = `حرف (${currentTarget.letter})`;

    let pool = educationalItems.filter(item => item.id !== currentTarget.id);
    pool.sort(() => Math.random() - 0.5);
    let selectedOptions = [currentTarget, pool[0], pool[1]];
    selectedOptions.sort(() => Math.random() - 0.5);

    selectedOptions.forEach(item => {
      const card = document.createElement('div');
      card.className = 'option-card';
      card.innerHTML = `<span class="option-text">${item.word}</span>`;
      // ✅ تمرير العنصر card هنا أيضاً
      card.onclick = () => checkAnswer(item.id, card);
      optionsContainer.appendChild(card);
    });

  // ==========================================
  // المستوى 3: الحرف والصورة
  // ==========================================
  } else if (currentLevel === 3) {
    instruction.textContent = 'اختر الصورة التي تبدأ بهذا الحرف:' + progressText;
    
    const firstLetterWithHarakat = currentTarget.word ? currentTarget.word.slice(0, 2) : currentTarget.letter;
    nextTargetText = `حرف - ${firstLetterWithHarakat}`;

    let pool = educationalItems.filter(item => 
      item.id !== currentTarget.id && 
      (!item.word || item.word.slice(0, 2) !== firstLetterWithHarakat)
    );

    if (pool.length < 2) {
      pool = educationalItems.filter(item => item.id !== currentTarget.id);
    }

    pool.sort(() => Math.random() - 0.5);
    
    let selectedOptions = [currentTarget, pool[0], pool[1]];
    selectedOptions.sort(() => Math.random() - 0.5);

    optionsContainer.innerHTML = '';

    selectedOptions.forEach(item => {
      const card = document.createElement('div');
      card.className = 'option-card';
      
      const img = document.createElement('img');
      img.src = normalizeAssetPath(normalizeAssetPath(item.imagePath););
      img.alt = item.word;
      
      img.onerror = () => {
        card.innerHTML = `<span class="option-text">${item.word}</span>`;
      };

      card.appendChild(img);
      
      card.onclick = () => {
        const audioFileName = item.pictureAudioPath ? item.pictureAudioPath.split('/').pop() : 'غير متوفر';
        const letterAudioFileName = item.letterAudioPath ? item.letterAudioPath.split('/').pop() : 'غير متوفر';

        console.log("🔊 معرف/اسم ملف صوت الصورة (الفعلي):", audioFileName, "| المسار الكامل:", item.pictureAudioPath);
        console.log("🔊 معرف/اسم ملف صوت الحرف:", letterAudioFileName, "| المسار الكامل:", item.letterAudioPath);
        console.log("🏷️ ID العنصر النظيف:", item.id, "| الكلمة:", item.word);
        
        // ✅ تمرير العنصر card هنا أيضاً في المستوى الثالث
        checkAnswer(item.id, card);
      };
      optionsContainer.appendChild(card);
    });
  }

  // إذا كانت جملة التهنئة معروضة حالياً، نُؤجّل كتابة النص الجديد حتى ينتهي صوت النجمة
  if (targetWord) {
    if (window.isShowingStarCongrats) {
      deferredTargetWordText = nextTargetText;
    } else {
      targetWord.textContent = nextTargetText;
    }
  }
}

// ==========================================
// 🔍 كود المراقبة والتتبع (Console Debugging)
// ==========================================

// المتغيرات الأساسية للمستويات والتقدم
let highestUnlockedLevel = 1; // 🔒 يبدأ المستوى 1 فقط متاحاً، والمستويان 2 و3 مقفلان

// فحص الإجابة المختارة
function checkAnswer(selectedId, clickedCard) {
  const feedback = document.getElementById('feedback-msg');
  
  // تعطيل النقر المؤقت لمنع التكرار أثناء التشغيل
  const cards = document.querySelectorAll('.option-card');
  cards.forEach(card => card.style.pointerEvents = 'none');

  // التحقق هل الإجابة صحيحة أم خاطئة بناءً على المطابقة التامة للـ ID
  if (selectedId === currentTarget.id) {
    // 🌟 إجابة صحيحة
    correctStreak++;
    wrongAttempts = 0; // إعادة تعيين عداد الأخطاء عند الإجابة الصحيحة
    
    feedback.textContent = 'إجابة صحيحة! أحسنت 🎉';
    feedback.className = 'feedback-banner success';

    // 🎯 [إصلاح عداد النقاط]
    if (typeof score !== 'undefined') {
      score += 10;
    }

    // التحقق من عدد النقاط: إذا كان أكبر أو يساوي 30 وتم استحقاق نجمة جديدة، ننتظر انتهاء ملف النجاح ثم نفعّل دالة النجمة
    const numericScore = Number(typeof score === 'undefined' ? 0 : score);
    const safeScore = Number.isFinite(numericScore) && numericScore > 0 ? numericScore : 0;
    const starsBadge = document.getElementById('stars-badge');
    const starsCountElement = document.getElementById('stars-count');
    const previousStars = Number(starsBadge?.dataset.starsCount || starsCountElement?.textContent || 0);
    const nextStarsCount = Math.floor(safeScore / 30);

    if (safeScore >= 30 && nextStarsCount > previousStars) {
      pendingStarReward = { starsCount: nextStarsCount, previousStars };
    } else {
      pendingStarReward = null;
    }

    if (typeof updateScoreDisplay === 'function') {
      updateScoreDisplay();
    } else {
      const scoreElement = document.getElementById('score') || document.getElementById('points');
      if (scoreElement) scoreElement.textContent = score;
    }

    // تلوين البطاقة الصحيحة بالأخضر
    if (clickedCard) {
      clickedCard.style.border = '4px solid #4CAF50';
    }

    // 🔓 التحقق من فتح نافذة اللعبة تلقائياً عند إنجاز 3 بطاقات صحيحة
    if (correctStreak >= 3 && !isGameWindowOpen) {
      openGameActiveWindow();
    }

    // 🔊 تشغيل صوت العنصر الفعلي أولاً
    // 🔊 تشغيل صوت العنصر الفعلي أولاً
    const rawAudioSrc = currentTarget.pictureAudioPath || currentTarget.letterAudioPath;
    const normalizedPath = typeof normalizeAssetPath === 'function'
      ? normalizeAssetPath(rawAudioSrc)
      : rawAudioSrc;
    const cleanRelPath = String(normalizedPath || '')
      .replace(/^(\.\.\/)+/, '')
      .replace(/^\.?\//, '');
    const audioSrc = new URL(cleanRelPath, window.location.href).href;
    const targetAudio = new Audio(audioSrc);
    activeTargetAudio = targetAudio;
    targetAudio.play().catch(err => {
      console.log("Target audio error:", err);
      if (activeTargetAudio === targetAudio) activeTargetAudio = null;
    });

    targetAudio.onended = () => {
      if (activeTargetAudio === targetAudio) activeTargetAudio = null;
      triggerSuccessAndNext();
    };

    const fallbackTimer = setTimeout(() => {
      if (targetAudio.paused) {
        if (activeTargetAudio === targetAudio) activeTargetAudio = null;
        triggerSuccessAndNext();
      }
    }, 2500);

    async function triggerSuccessAndNext() {
      clearTimeout(fallbackTimer);

      if (typeof confetti === 'function') {
        confetti({ particleCount: 70, spread: 60, origin: { y: 0.6 } });
      }

      const starRewardToRun = pendingStarReward;
      pendingStarReward = null;

      if (starRewardToRun) {
        // انتظار ملف النجاح حتى ينتهي، ثم تفعيل دالة النجمة
        await playSuccessAudioAndWait();
        await runNewStarSequence(starRewardToRun.starsCount, starRewardToRun.previousStars);
      } else if (!window.isPlayingStarSound) {
        const successAudioElem = document.getElementById('audio-success') || (typeof successAudio !== 'undefined' ? successAudio : null);
        if (successAudioElem) {
          successAudioElem.currentTime = 0;
          successAudioElem.play().catch(() => {});
        }
      }

      questionCount++;
      
      setTimeout(() => {
        // التحقق من إتمام 7 أسئلة لإنهاء المستوى الحالي بنجاح
        if (questionCount >= 7) {
          showLevelCompleteScreen();
        } else {
          transitionToNextQuestion();
        }
      }, 0);
    }
    
  } else {
    // ❌ إجابة خاطئة
    wrongAttempts++;
    correctStreak = 0; // تصفير عداد الإجابات الصحيحة المتتالية عند الخطأ

    feedback.textContent = 'حاول مرة أخرى! ❌';
    feedback.className = 'feedback-banner error';

    // 🔴 تلوين إطار البطاقة المضغوطة باللون الأحمر
    if (clickedCard) {
      clickedCard.classList.add('wrong-selection');
    }

    // 🔊 تشغيل ملف الفشل (إذا لم يكن صوت النجمة قيد التشغيل)
    if (!window.isPlayingStarSound) {
      const wrongAudio = document.getElementById('audio-wrong');
      if (wrongAudio) {
        wrongAudio.currentTime = 0;
        wrongAudio.play().catch(err => console.log("Wrong audio error:", err));
      }
    }

    // 🛑 التحقق من إغلاق نافذة اللعبة والعودة للواجهة الأساسية عند الوصول لخطأين
    if (wrongAttempts >= 2) {
      setTimeout(() => {
        closeGameWindowAndReturnHome();
      }, 1000);
      return;
    }

    setTimeout(() => {
      cards.forEach(card => {
        card.style.pointerEvents = 'auto';
        card.classList.remove('wrong-selection');
      });
      feedback.textContent = '';
      feedback.className = 'feedback-banner';
    }, 1200);
  }
}

// دالة تحديث عرض النقاط والنجوم منفصلين (⭐ نجمة لكل 30 نقطة)
// دالة تحديث عرض النقاط والنجوم (تظهر فقط عند الوصول لـ 30 نقطة فأكثر)
function updateScoreDisplay() {
  const scoreElement =
    document.querySelector('.score-badge') ||
    document.getElementById('score') ||
    document.getElementById('points');

  const starsBadge = document.getElementById('stars-badge');
  const starsMedalsElement = document.getElementById('stars-medals');
  const starsCountElement = document.getElementById('stars-count');

  // تحويل آمن للنقاط إلى رقم
  const rawScore = typeof score === 'undefined' ? 0 : score;
  const numericScore = Number(rawScore);
  const safeScore = Number.isFinite(numericScore) && numericScore > 0 ? numericScore : 0;
  const starsCount = Math.floor(safeScore / 30);

  // 1. تحديث عداد النقاط وحده
  if (scoreElement) {
    scoreElement.textContent = `النقاط: ${safeScore}`;

    scoreElement.classList.remove('animate-spin');
    void scoreElement.offsetWidth;
    scoreElement.classList.add('animate-spin');

    setTimeout(() => {
      scoreElement.classList.remove('animate-spin');
    }, 800);
  }

  // 2. إخفاء النجوم/الأوسمة طالما النقاط أقل من 30، وإظهارها بحركة دورية عند 30 فأكثر
  if (starsBadge) {
    if (safeScore < 30 || starsCount <= 0) {
      starsBadge.dataset.starsCount = '0';
      starsBadge.classList.add('stars-hidden');
      starsBadge.classList.remove('stars-attention', 'star-pulse');
      if (starsCountElement) starsCountElement.textContent = '0';
      if (starsMedalsElement) starsMedalsElement.innerHTML = '';
      return;
    }

    const previousStars = Number(starsBadge.dataset.starsCount || starsCountElement?.textContent || 0);

    // إذا كان هناك استحقاق نجمة جديدة قيد الانتظار لانتهاء ملف النجاح، نؤجل تفعيلها حتى ينتهي ملف النجاح
    if (starsCount > previousStars) {
      starsBadge.dataset.starsCount = String(starsCount);
      if (!pendingStarReward) {
        runNewStarSequence(starsCount, previousStars);
      }
      return;
    }

    starsBadge.classList.remove('stars-hidden');
    starsBadge.classList.add('stars-attention');

    if (starsCountElement) {
      starsCountElement.textContent = String(starsCount);
    }

    if (starsMedalsElement) {
      starsMedalsElement.innerHTML = '';
      for (let i = 0; i < starsCount; i++) {
        const medal = document.createElement('span');
        medal.className = 'star-medal';
        medal.textContent = '⭐';
        starsMedalsElement.appendChild(medal);
      }
    }
  }
}

// دالة فتح نافذة اللعبة تلقائياً
function openGameActiveWindow() {
  isGameWindowOpen = true;
  const gameContainer = document.querySelector('.game-container');
  if (gameContainer) {
    gameContainer.style.display = 'block';
    gameContainer.classList.add('active-game-window');
  }
  console.log("🔓 تم فتح نافذة اللعبة تلقائياً لتجاوز 3 بطاقات صحيحة بنجاح!");
}

// دالة إغلاق النافذة وعرض صورة try_again.webp مع النص داخل إطار واحد عند بلوغ خطأين
function closeGameWindowAndReturnHome() {
  isGameWindowOpen = false;
  correctStreak = 0;
  wrongAttempts = 0;

  const gameContainer = document.querySelector('.game-container');
  if (gameContainer) {
    gameContainer.style.display = 'none';
  }

  // إنشاء أو إظهار طبقة عرض الإطار الموحّد
  let tryAgainOverlay = document.getElementById('try-again-overlay');
  if (!tryAgainOverlay) {
    tryAgainOverlay = document.createElement('div');
    tryAgainOverlay.id = 'try-again-overlay';
    tryAgainOverlay.style.cssText = [
      'position: fixed',
      'inset: 0',
      'z-index: 9999',
      'display: flex',
      'align-items: center',
      'justify-content: center',
      'background: rgba(11, 16, 32, 0.85)',
      'padding: 20px',
      'opacity: 0',
      'transition: opacity 2s ease'
    ].join(';');

    // الإطار الواحد الذي يجمع الصورة والنص معاً
    const card = document.createElement('div');
    card.id = 'try-again-card';
    card.style.cssText = [
      'display: flex',
      'flex-direction: column',
      'align-items: center',
      'gap: 14px',
      'padding: 20px',
      'border-radius: 22px',
      'background: #FFF9C4',
      'border: 3px solid #FF9800',
      'box-shadow: 0 12px 32px rgba(0, 0, 0, 0.35)',
      'max-width: 90vw',
      'max-height: 85vh'
    ].join(';');

    const img = document.createElement('img');
    img.src = '../../assets/images/try_again.webp';
    img.alt = 'حاول مرة أخرى';
    img.style.cssText = [
      'max-width: 100%',
      'max-height: 55vh',
      'object-fit: contain',
      'border-radius: 14px'
    ].join(';');

    const msg = document.createElement('p');
    msg.id = 'try-again-message';
    msg.dir = 'rtl';
    msg.textContent = 'لا تحزن. اجتهد أكثر وستعود إلى اللعبة!';
    msg.style.cssText = [
      'margin: 0',
      'padding: 10px 18px',
      'border-radius: 12px',
      'background: #FFFFFF',
      'border: 2px solid #FFB74D',
      'color: #1A1A1A',
      'font-size: clamp(18px, 3vw, 24px)',
      'font-weight: bold',
      'text-align: center'
    ].join(';');

    card.appendChild(img);
    card.appendChild(msg);
    tryAgainOverlay.appendChild(card);
    document.body.appendChild(tryAgainOverlay);
  } else {
    tryAgainOverlay.style.transition = 'opacity 2s ease';
    tryAgainOverlay.style.opacity = '0';
    tryAgainOverlay.style.display = 'flex';
  }

  // دخول تدريجي للإطار بعد إطار رسم واحد لضمان تشغيل الانتقال بسلاسة
  requestAnimationFrame(() => {
    requestAnimationFrame(() => {
      tryAgainOverlay.style.opacity = '1';
    });
  });

  // إشعار النافذة الأم (التطبيق الرئيسي) لإعادة تفعيل الوضعية السابقة
  try {
    if (window.opener && !window.opener.closed) {
      window.opener.postMessage({ type: 'game-two-mistakes-return' }, '*');
    }
    if (window.parent && window.parent !== window) {
      window.parent.postMessage({ type: 'game-two-mistakes-return' }, '*');
    }
  } catch (err) {
    console.warn('تعذر إرسال رسالة العودة إلى النافذة الأم:', err);
  }

  // بدء الخروج التدريجي بعد فترة ثبات قصيرة
  setTimeout(() => {
    tryAgainOverlay.style.opacity = '0';
  }, 3800);

  // إغلاق نافذة اللعبة بعد انتهاء الخروج التدريجي
  setTimeout(() => {
    tryAgainOverlay.style.display = 'none';
    try {
      window.close();
    } catch (err) {
      console.warn('تعذر إغلاق النافذة تلقائياً:', err);
    }
  }, 3800);
}

function switchLevel(level) {
  console.log(
    `%c 🚀 [محاولة انتقال]: طلب الانتقال إلى المستوى (${level}) | المستوى الأعلى المتاح حالياً: (${highestUnlockedLevel})`,
    'color: #2196F3; font-weight: bold; font-size: 13px;'
  );

  if (level > highestUnlockedLevel) {
    console.warn(
      `%c ⛔ [رفض الانتقال]: المستوى ${level} مقفل ولا يمكن فتحه حالياً!`,
      'color: #F44336; font-weight: bold;'
    );
    alert('عذراً، يجب إكمال المستوى السابق أولاً لفتح هذا المستوى!');
    return;
  }

  // منع تداخل النقرات السريعة أثناء انقلاب الصفحة
  if (isSwitchingLevel) return;
  isSwitchingLevel = true;

  // استهدف حاوية محتوى المستوى إن وجدت، وإلا عناصر .game-container باستثناء عداد النقاط
  const container = document.querySelector('.game-container');
  const flipTarget = document.getElementById('level-content') || container;

  const applyLevelData = () => {
    currentLevel = level;
    questionCount = 0;

    console.log(
      `%c ✅ [نجاح الانتقال]: تم تعيين currentLevel بنجاح إلى: (${currentLevel})`,
      'color: #4CAF50; font-weight: bold;'
    );

    document.querySelectorAll('.level-btn').forEach(btn => btn.classList.remove('active'));
    const activeBtn = document.getElementById(`level-btn-${level}`);
    if (activeBtn) {
      activeBtn.classList.add('active');
      console.log(
        `%c 📌 [تحديث الزر النشط]: تم تفعيل الكلاس 'active' للزر #level-btn-${level}`,
        'color: #FF9800;'
      );
    }

    updateLevelButtonsUI();

    if (typeof loadQuestion === 'function') {
      console.log(
        `%c 🔄 [تحميل الأسئلة]: استدعاء دالة loadQuestion() للمستوى ${currentLevel}`,
        'color: #9C27B0;'
      );
      loadQuestion();
    } else {
      console.warn('⚠️ تنبيه: دالة loadQuestion غير معرفة أو غير موجودة.');
    }
  };

  if (!flipTarget) {
    applyLevelData();
    isSwitchingLevel = false;
    return;
  }

  flipTarget.classList.remove('page-flip-in');
  flipTarget.classList.add('page-flip-out');

  setTimeout(() => {
    applyLevelData();

    flipTarget.classList.remove('page-flip-out');
    flipTarget.classList.add('page-flip-in');

    setTimeout(() => {
      flipTarget.classList.remove('page-flip-in');
      isSwitchingLevel = false;
    }, 450);
  }, 420);
}

// دالة تحديث حالة الأزرار مع تتبع حالة كل زر في الكونسول
function updateLevelButtonsUI() {
  console.group("🎨 [تحديث واجهة الأزرار - updateLevelButtonsUI]");
  
  for (let i = 1; i <= 3; i++) {
    const btn = document.getElementById(`level-btn-${i}`);
    if (!btn) {
      console.log(`⚠️ الزر level-btn-${i} غير موجود في الـ DOM!`);
      continue;
    }

    btn.classList.remove('unlocked', 'locked');

    if (i <= highestUnlockedLevel) {
      // 🔓 المستوى مفتوح وفعال
      btn.disabled = false;
      btn.style.opacity = '1';                  
      btn.style.cursor = 'pointer';
      btn.classList.add('unlocked');

      if (i === currentLevel) {
        btn.style.backgroundColor = '#4CAF50'; 
        btn.style.color = '#ffffff';          
      } else {
        btn.style.backgroundColor = '#8BC34A'; 
        btn.style.color = '#ffffff';
      }

      if (btn.textContent.includes('🔒')) {
        btn.textContent = btn.textContent.replace('🔒', '🔓');
      } else if (!btn.textContent.includes('🔓')) {
        btn.textContent = '🔓 ' + btn.textContent.replace(/^[🔓🔒]\s*/, '');
      }

      console.log(`✔️ زر المستوى ${i}: [مفتوح ومفعل] | الأيقونة: 🔓 | الشفافية: 1`);

    } else {
      // 🔒 المستوى مغلق وغير فعال
      btn.disabled = true;
      btn.style.opacity = '0.4';                
      btn.style.cursor = 'not-allowed';
      btn.style.backgroundColor = '#e0e0e0';    
      btn.style.color = '#757575';
      btn.classList.add('locked');

      if (btn.textContent.includes('🔓')) {
        btn.textContent = btn.textContent.replace('🔓', '🔒');
      } else if (!btn.textContent.includes('🔒')) {
        btn.textContent = '🔒 ' + btn.textContent.replace(/^[🔓🔒]\s*/, '');
      }

      console.log(`❌ زر المستوى ${i}: [مقفل وخامل] | الأيقونة: 🔒 | الشفافية: 0.4`);
    }
  }
  
  console.groupEnd();
}

// دالة شاشة إنهاء المستوى الموحدة والسليمة (بدون عبارة "انتقل للمستوى التالي" في المستوى الثالث)
function showLevelCompleteScreen() {
  const optionsContainer = document.getElementById('options-container');
  const targetWord = document.getElementById('target-word');
  const instruction = document.getElementById('instruction');
  const feedback = document.getElementById('feedback-msg');

  if (targetWord) targetWord.textContent = "🎉 أحسنت!";
  if (instruction) instruction.textContent = `أتممت المستوى ${currentLevel} بنجاح!`;
  
  // تخصيص رسالة الـ feedback حسب المستوى (عدم إظهار عبارة الانتقال إذا كان المستوى 3)
  if (feedback) {
    if (currentLevel < 3) {
      feedback.textContent = ''; // تم حذف عبارة انتقل للمستوى التالي
    } else {
      feedback.textContent = 'لقد أتممت كل المستويات بنجاح !';
    }
    feedback.className = 'feedback-banner success';
  }
  
  if (optionsContainer) optionsContainer.innerHTML = '';

  // 🔓 تحديث أعلى مستوى تم الوصول إليه وفتحه تلقائياً
  if (currentLevel >= highestUnlockedLevel && currentLevel < 3) {
    highestUnlockedLevel = currentLevel + 1;
    updateLevelButtonsUI(); 
  }

  // إنشاء زر الانتقال للمستوى التالي أو إعادة اللعب
  const nextBtn = document.createElement('button');
  nextBtn.className = 'level-btn active';
  nextBtn.style.padding = '15px 30px';
  nextBtn.style.fontSize = '18px';
  nextBtn.style.marginTop = '20px';
  nextBtn.style.cursor = 'pointer';

    const levelNames = {
    1: 'الأول',
    2: 'الثاني',
    3: 'الثالث'
  };

  if (currentLevel < 3) {
  const nextLevel = currentLevel + 1;
  const levelLabel = levelNames[nextLevel] || nextLevel;
  nextBtn.textContent = `الانتقال إلى المستوى ${levelLabel} `;
  nextBtn.onclick = () => switchLevel(nextLevel);
} else {
  nextBtn.textContent = `🏆 إعادة اللعب من البداية`;
  nextBtn.onclick = () => {
    highestUnlockedLevel = 1;
    updateLevelButtonsUI();
    switchLevel(1);
  };
}

  if (optionsContainer) {
    optionsContainer.appendChild(nextBtn);
  }

  if (typeof confetti === 'function') {
    confetti({ particleCount: 150, spread: 100, origin: { y: 0.5 } });
  }
}

// دالة الانتقال للسؤال التالي بتأثير الحركة
function transitionToNextQuestion() {
  const container = document.getElementById('game-board') || document.getElementById('options-container').parentElement;
  if (!container) {
    loadQuestion();
    return;
  }
  
  container.classList.add('page-flip-out');

  setTimeout(() => {
    loadQuestion();
    container.classList.remove('page-flip-out');
    container.classList.add('page-flip-in');

    setTimeout(() => {
      container.classList.remove('page-flip-in');
    }, 600);
  }, 400);
}

// تشغيل أول سؤال عند تحميل الصفحة وتحديث الأزرار ومزامنة عرض النقاط والنجوم
window.onload = () => {
  updateLevelButtonsUI();
  if (typeof updateScoreDisplay === 'function') {
    updateScoreDisplay();
  }
  if (typeof loadQuestion === 'function') {
    loadQuestion();
  }
};