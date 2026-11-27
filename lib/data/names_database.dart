class NamePattern {
  final String id;
  final String name;
  final String gender;

  const NamePattern({
    required this.id,
    required this.name,
    required this.gender,
  });
}

const List<NamePattern> KNOWN_NAME_PATTERNS = [
  // ---------------- أسماء الذكور ----------------
  // حرف الألف
   NamePattern(id: 'ahmad', name: 'أحمد', gender: 'boy'),
   NamePattern(id: 'amir', name: 'أمير', gender: 'boy' ),
   NamePattern(id: 'adam', name: 'آدم', gender: 'boy' ),
   NamePattern(id: 'anass', name: 'أنس', gender: 'boy' ),
   NamePattern(id: 'ayman', name: 'أيمن', gender: 'boy' ),
   NamePattern(id: 'iyad', name: 'إياد', gender: 'boy' ),
   NamePattern(id: 'ibrahim', name: 'إبراهيم', gender: 'boy' ),
   NamePattern(id: 'ismail', name: 'إسماعيل', gender: 'boy' ),
   NamePattern(id: 'osama', name: 'أسامة', gender: 'boy' ),
   NamePattern(id: 'amjad', name: 'أمجد', gender: 'boy' ),
   NamePattern(id: 'asser', name: 'آسر', gender: 'boy' ),
   
  // حرف الباء
   NamePattern(id: 'badr', name: 'بدر', gender: 'boy' ),
   NamePattern(id: 'bilal', name: 'بلال', gender: 'boy' ),
   NamePattern(id: 'bahaa', name: 'بهاء', gender: 'boy' ),
   NamePattern(id: 'bassel', name: 'باسل', gender: 'boy' ),
   NamePattern(id: 'bsharr', name: 'بشار', gender: 'boy' ),

  // حرف التاء والثاء
   NamePattern(id: 'taym', name: 'تيم', gender: 'boy' ),
   NamePattern(id: 'tariq', name: 'طارق', gender: 'boy' ),
   NamePattern(id: 'tamim', name: 'تميم', gender: 'boy' ),
   NamePattern(id: 'tamer', name: 'تامر', gender: 'boy' ),
   NamePattern(id: 'thabit', name: 'ثابت', gender: 'boy' ),

  // حرف الجيم والحاء والخاء
   NamePattern(id: 'jad', name: 'جاد', gender: 'boy' ),
   NamePattern(id: 'jawad', name: 'جواد', gender: 'boy' ),
   NamePattern(id: 'jaber', name: 'جابر', gender: 'boy' ),
   NamePattern(id: 'jlal', name: 'جلال', gender: 'boy' ),
   NamePattern(id: 'hamza', name: 'حمزة', gender: 'boy' ),
   NamePattern(id: 'hassan', name: 'حسن', gender: 'boy' ),
   NamePattern(id: 'hussein', name: 'حسين', gender: 'boy' ),
   NamePattern(id: 'hashem', name: 'هاشم', gender: 'boy' ),
   NamePattern(id: 'hadi', name: 'هادي', gender: 'boy' ),
   NamePattern(id: 'khaled', name: 'خالد', gender: 'boy' ),
   NamePattern(id: 'khalil', name: 'خليل', gender: 'boy' ),

  // حرف الدال والذال والراء والزاي
   NamePattern(id: 'dawood', name: 'داوود', gender: 'boy' ),
   NamePattern(id: 'dani', name: 'داني', gender: 'boy' ),
   NamePattern(id: 'zakariya', name: 'زكريا', gender: 'boy' ),
   NamePattern(id: 'rayan', name: 'ريان', gender: 'boy' ),
   NamePattern(id: 'rNamePattern(ida', name: 'رضا', gender: 'boy' ),
   NamePattern(id: 'ramy', name: 'رامي', gender: 'boy' ),
   NamePattern(id: 'zayd', name: 'زيد', gender: 'boy' ),
   NamePattern(id: 'ziad', name: 'زياد', gender: 'boy' ),
   NamePattern(id: 'zain', name: 'زين', gender: 'boy' ),

  // حرف السين والشين والصاد والضاد
   NamePattern(id: 'sami', name: 'سامي', gender: 'boy' ),
   NamePattern(id: 'saad', name: 'سعد', gender: 'boy' ),
   NamePattern(id: 'saeed', name: 'سعيد', gender: 'boy' ),
   NamePattern(id: 'selim', name: 'سليم', gender: 'boy' ),
   NamePattern(id: 'sulaiman', name: 'سليمان', gender: 'boy' ),
   NamePattern(id: 'samer', name: 'سامر', gender: 'boy' ),
   NamePattern(id: 'saif', name: 'سيف', gender: 'boy' ),
   NamePattern(id: 'salah', name: 'صلاح', gender: 'boy' ),
   NamePattern(id: 'suhaib', name: 'صهيب', gender: 'boy' ),
   NamePattern(id: 'dhea', name: 'ضياء', gender: 'boy' ),

  // حرف العين وغين وفاء وقاف
   NamePattern(id: 'abbas', name: 'عباس', gender: 'boy' ),
   NamePattern(id: 'omar', name: 'عمر', gender: 'boy' ),
   NamePattern(id: 'ali', name: 'علي', gender: 'boy' ),
   NamePattern(id: 'obada', name: 'عبادة', gender: 'boy' ),
   NamePattern(id: 'abdallah', name: 'عبد الله', gender: 'boy' ),
   NamePattern(id: 'abdelrahman', name: 'عبد الرحمن', gender: 'boy' ),
   NamePattern(id: 'ghassan', name: 'غسان', gender: 'boy' ),
   NamePattern(id: 'faysal', name: 'فيصل', gender: 'boy' ),
   NamePattern(id: 'faris', name: 'فارس', gender: 'boy' ),
   NamePattern(id: 'fadi', name: 'فادي', gender: 'boy' ),
   NamePattern(id: 'kays', name: 'قيس', gender: 'boy' ),
   NamePattern(id: 'kassim', name: 'قاسم', gender: 'boy' ),

  // حرف الكاف واللام والميم والنون
   NamePattern(id: 'kareem', name: 'كريم', gender: 'boy' ),
   NamePattern(id: 'kinan', name: 'كينان', gender: 'boy' ),
   NamePattern(id: 'layth', name: 'ليث', gender: 'boy' ),
   NamePattern(id: 'mohammed', name: 'محمد', gender: 'boy' ),
   NamePattern(id: 'malek', name: 'مالك', gender: 'boy' ),
   NamePattern(id: 'moustafa', name: 'مصطفى', gender: 'boy' ),
   NamePattern(id: 'mahmoud', name: 'محمود', gender: 'boy' ),
   NamePattern(id: 'majed', name: 'ماجد', gender: 'boy' ),
   NamePattern(id: 'mounir', name: 'منير', gender: 'boy' ),
   NamePattern(id: 'mahir', name: 'ماهر', gender: 'boy' ),
   NamePattern(id: 'nasser', name: 'ناصر', gender: 'boy' ),
   NamePattern(id: 'nabil', name: 'نبيل', gender: 'boy' ),
   NamePattern(id: 'nawaf', name: 'نواف', gender: 'boy' ),

  // حرف الهاء والواو والياء
   NamePattern(id: 'haitham', name: 'هيثم', gender: 'boy' ),
   NamePattern(id: 'waleed', name: 'وليد', gender: 'boy' ),
   NamePattern(id: 'wassim', name: 'وسيم', gender: 'boy' ),
   NamePattern(id: 'youssef', name: 'يوسف', gender: 'boy' ),
   NamePattern(id: 'yasin', name: 'ياسين', gender: 'boy' ),
   NamePattern(id: 'yahya', name: 'يحيى', gender: 'boy' ),
   NamePattern(id: 'yazan', name: 'يزن', gender: 'boy' ),
   NamePattern(id: 'yaser', name: 'ياسر', gender: 'boy' ),

  // ---------------- أسماء الإناث ----------------
  // حرف الألف
   NamePattern(id: 'amira', name: 'أميرة', gender: 'girl' ),
   NamePattern(id: 'aya', name: 'آية', gender: 'girl' ),
   NamePattern(id: 'amal', name: 'أمل', gender: 'girl' ),
   NamePattern(id: 'almaa', name: 'ألما', gender: 'girl' ),
   NamePattern(id: 'areej', name: 'أريج', gender: 'girl' ),
   NamePattern(id: 'israa', name: 'إسراء', gender: 'girl' ),

  // حرف الباء والتاء
   NamePattern(id: 'batoul', name: 'بتول', gender: 'girl' ),
   NamePattern(id: 'bayan', name: 'بيان', gender: 'girl' ),
   NamePattern(id: 'basma', name: 'بسمة', gender: 'girl' ),
   NamePattern(id: 'baysan', name: 'بيسان', gender: 'girl' ),
   NamePattern(id: 'tala', name: 'تالا', gender: 'girl' ),
   NamePattern(id: 'tia', name: 'تيا', gender: 'girl' ),
   NamePattern(id: 'talin', name: 'تالين', gender: 'girl' ),
   NamePattern(id: 'tara', name: 'تارا', gender: 'girl' ),

  // حرف الجيم والحاء والخاء
   NamePattern(id: 'janna', name: 'جنة', gender: 'girl' ),
   NamePattern(id: 'jana', name: 'جنى', gender: 'girl' ),
   NamePattern(id: 'judy', name: 'جودي', gender: 'girl' ),
   NamePattern(id: 'joumana', name: 'جومانا', gender: 'girl' ),
   NamePattern(id: 'jouri', name: 'جوري', gender: 'girl' ),
   NamePattern(id: 'hawraa', name: 'حوراء', gender: 'girl' ),
   NamePattern(id: 'huda', name: 'هدى', gender: 'girl' ),
   NamePattern(id: 'hala', name: 'حلا', gender: 'girl' ),
   NamePattern(id: 'haneen', name: 'حنين', gender: 'girl' ),
   NamePattern(id: 'khadija', name: 'خديجة', gender: 'girl' ),

  // حرف الدال والراء والزاي
   NamePattern(id: 'dana', name: 'دانا', gender: 'girl' ),
   NamePattern(id: 'dalia', name: 'داليا', gender: 'girl' ),
   NamePattern(id: 'dima', name: 'ديما', gender: 'girl' ),
   NamePattern(id: 'dania', name: 'دانية', gender: 'girl' ),
   NamePattern(id: 'reem', name: 'ريم', gender: 'girl' ),
   NamePattern(id: 'rahaf', name: 'رهف', gender: 'girl' ),
   NamePattern(id: 'roza', name: 'روزة', gender: 'girl' ),
   NamePattern(id: 'razan', name: 'رزان', gender: 'girl' ),
   NamePattern(id: 'raniya', name: 'رانية', gender: 'girl' ),
   NamePattern(id: 'rawan', name: 'روان', gender: 'girl' ),
   NamePattern(id: 'rima', name: 'ريما', gender: 'girl' ),
   NamePattern(id: 'zahraa', name: 'زهراء', gender: 'girl' ),
   NamePattern(id: 'zainab', name: 'زينب', gender: 'girl' ),
   NamePattern(id: 'zeina', name: 'زينة', gender: 'girl' ),

  // حرف السين والشين والصاد
   NamePattern(id: 'sara', name: 'سارة', gender: 'girl' ),
   NamePattern(id: 'salma', name: 'سلمى', gender: 'girl' ),
   NamePattern(id: 'siwar', name: 'سوار', gender: 'girl' ),
   NamePattern(id: 'cynthia', name: 'سينتيا', gender: 'girl' ),
   NamePattern(id: 'celine', name: 'سيلا', gender: 'girl' ),
   NamePattern(id: 'sandra', name: 'ساندرا', gender: 'girl' ),
   NamePattern(id: 'sNamePattern(idra', name: 'سدرة', gender: 'girl' ),
   NamePattern(id: 'shahad', name: 'شهد', gender: 'girl' ),
   NamePattern(id: 'shaza', name: 'شذا', gender: 'girl' ),
   NamePattern(id: 'saba', name: 'صبا', gender: 'girl' ),
   NamePattern(id: 'safa', name: 'صفاء', gender: 'girl' ),

  // حرف العين والغين والفاء
   NamePattern(id: 'aisha', name: 'عائشة', gender: 'girl' ),
   NamePattern(id: 'alia', name: 'عليا', gender: 'girl' ),
   NamePattern(id: 'ghazal', name: 'غزل', gender: 'girl' ),
   NamePattern(id: 'ghala', name: 'غلا', gender: 'girl' ),
   NamePattern(id: 'fatima', name: 'فاطمة', gender: 'girl' ),
   NamePattern(id: 'farah', name: 'فرح', gender: 'girl' ),
   NamePattern(id: 'fay', name: 'فيّ', gender: 'girl' ),

  // حرف الكاف واللام والميم
   NamePattern(id: 'kenda', name: 'كندة', gender: 'girl' ),
   NamePattern(id: 'karma', name: 'كارما', gender: 'girl' ),
   NamePattern(id: 'leen', name: 'لين', gender: 'girl' ),
   NamePattern(id: 'lana', name: 'لانا', gender: 'girl' ),
   NamePattern(id: 'layla', name: 'ليلى', gender: 'girl' ),
   NamePattern(id: 'lama', name: 'لمى', gender: 'girl' ),
   NamePattern(id: 'lori', name: 'لوري', gender: 'girl' ),
   NamePattern(id: 'layan', name: 'ليان', gender: 'girl' ),
   NamePattern(id: 'lara', name: 'لارا', gender: 'girl' ),
   NamePattern(id: 'lamis', name: 'لميس', gender: 'girl' ),
   NamePattern(id: 'mira', name: 'ميرا', gender: 'girl' ),
   NamePattern(id: 'maryam', name: 'مريم', gender: 'girl' ),
   NamePattern(id: 'maya', name: 'مايا', gender: 'girl' ),
   NamePattern(id: 'massa', name: 'ماسة', gender: 'girl' ),
   NamePattern(id: 'manal', name: 'منال', gender: 'girl' ),
   NamePattern(id: 'marina', name: 'مارينا', gender: 'girl' ),

  // حرف النون والهاء والواو والياء
   NamePattern(id: 'naya', name: 'نايا', gender: 'girl' ),
   NamePattern(id: 'nour', name: 'نور', gender: 'girl' ),
   NamePattern(id: 'nagham', name: 'نغم', gender: 'girl' ),
   NamePattern(id: 'nadin', name: 'نادين', gender: 'girl' ),
   NamePattern(id: 'norah', name: 'نورة', gender: 'girl' ),
   NamePattern(id: 'hadeel', name: 'هديل', gender: 'girl' ),
   NamePattern(id: 'wateen', name: 'وتين', gender: 'girl' ),
   NamePattern(id: 'yara', name: 'يارا', gender: 'girl' ),
   NamePattern(id: 'yasmina', name: 'ياسمينة', gender: 'girl' ),
   NamePattern(id: 'yosra', name: 'يسرى', gender: 'girl' ),
];



