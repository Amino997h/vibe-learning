<?php
// ==========================================
// 1. مصفوفة المستويات الأوروبية المعتمدة (A1 -> C2)
// ==========================================

$levels = [
    'A1' => [
        'name' => 'A1 - مبتدئ تماماً (Beginner / Discovery)',
        'desc' => 'أول خطوة: الطباعة، المتغيرات البسيطة، العمليات الحسابية الأساسية، واستقبال المدخلات.'
    ],
    'A2' => [
        'name' => 'A2 - أساسي (Elementary / Foundation)',
        'desc' => 'الشروط if/else، المعاملات المنطقية، الحلقات البسيطة for/while، ونصوص وأرقام.'
    ],
    'B1' => [
        'name' => 'B1 - متوسط أول (Intermediate / Building Blocks)',
        'desc' => 'المصفوفات والقوائم، الدوال Functions والمعاملات، والقيم المعادة return.'
    ],
    'B2' => [
        'name' => 'B2 - متوسط متقدم (Upper-Intermediate / OOP & Data)',
        'desc' => 'الكائنات Objects/Classes، معالجة الأخطاء try/catch، وهياكل البيانات الأساسية.'
    ],
    'C1' => [
        'name' => 'C1 - متقدم احترافي (Advanced / Architecture)',
        'desc' => 'البرمجة غير المتزامنة async/promises، إدارة الذاكرة/المؤشرات، أنماط التصميم وخوارزميات متقدمة.'
    ],
    'C2' => [
        'name' => 'C2 - خبير وإتقان كامل (Mastery / Deep Internals)',
        'desc' => 'خفايا اللغة العميقة، الأداء العالي وتحسين الذاكرة، المقاطعات، Metaprogramming، وتحليل التعقيد.'
    ]
];

// ==========================================
// 2. مصفوفة اللغات ومناهجها التفصيلية لكل مستوى (A1-C2)
// ==========================================

$languages = [
    'c' => [
        'name' => 'لغة C',
        'icon' => '⚡',
        'curriculum' => [
            'A1' => 'أساسيات C: دالة main، الطباعة بـ printf، الإدخال بـ scanf، المتغيرات int و float، والجمع والطرح.',
            'A2' => 'الشروط if/else و switch، الحلقات التكرارية for و while، والمتغيرات المنطقية وحساب الباقي %.',
            'B1' => 'المصفوفات أحادية وثنائية الأبعاد (1D/2D Arrays)، سلاسل النصوص char arrays/strings، والدوال وتمرير القيم.',
            'B2' => 'المؤشرات الأساسية Pointers (& و *)، وتمرير المؤشرات للدوال، والهياكل Structs وتعدادات enum.',
            'C1' => 'إدارة الذاكرة الديناميكية malloc و free و calloc، مؤشرات الدوال Function Pointers، والقوائم المتصلة Linked Lists.',
            'C2' => 'خفايا C: إدارة الذاكرة المنخفضة، Bitwise manipulation، الماكرو والمعالج المسبق #define، وتحسين أداء الذاكرة والتخزين المؤقت.'
        ]
    ],
    'javascript' => [
        'name' => 'جافا سكريبت (JavaScript)',
        'icon' => '🟨',
        'curriculum' => [
            'A1' => 'أساسيات JS: المتغيرات let و const، أنواع البيانات الأولية، console.log، والعمليات الحسابية.',
            'A2' => 'الشروط if/else، التكرار for و while، القوالب النصية Template Literals، والمقارنات == و ===.',
            'B1' => 'الدوال العادية والسهمية Arrow Functions، المصفوفات وتوابعها push/pop/slice، والكائنات البسيطة.',
            'B2' => 'توابع المصفوفات المتقدمة map/filter/reduce، التفكيك Destructuring، معالجة الأخطاء try/catch، ومفهوم Scope & Closures.',
            'C1' => 'البرمجة غير المتزامنة: الوعود Promises، دوال async/await، معالجة fetch API، والـ Event Loop.',
            'C2' => 'خفايا JS: الـ Prototypes و Prototype Chain، المولدات Generators و Iterators، WeakMap/WeakSet، وتحسين محرك V8.'
        ]
    ],
    'java' => [
        'name' => 'جافا (Java)',
        'icon' => '☕',
        'curriculum' => [
            'A1' => 'أساسيات Java: بنية الكلاس الرئيسي ودالة public static void main، الطباعة بـ System.out.println، والمتغيرات int/double.',
            'A2' => 'استقبال المدخلات بـ Scanner، الشروط if/else، والحلقات for و while، والمعاملات المنطقية.',
            'B1' => 'المصفوفات Arrays، الدوال Methods وتمرير المعاملات والقيم المعادة، واستخدام ArrayList البسيط.',
            'B2' => 'البرمجة كائنية التوجه OOP: إنشاء Classes و Objects، المنشئات Constructors، الكبسلة Encapsulation والـ Getters/Setters.',
            'C1' => 'الوراثة Inheritance، تعدد الأشكال Polymorphism، الكلاسات المجردة Abstract Classes والواجهات Interfaces، والـ Exceptions.',
            'C2' => 'خفايا Java: الـ Generics المتقدمة، تعبيرات Lambda و Streams API، الخيوط وتزامن الذاكرة Multithreading/Concurrency، وخفايا JVM.'
        ]
    ],
    'php' => [
        'name' => 'بي إتش بي (PHP)',
        'icon' => '🐘',
        'curriculum' => [
            'A1' => 'أساسيات PHP: المتغيرات المسبوقة بـ $، الطباعة بـ echo، دمج النصوص بنقطة (.)، والعمليات الحسابية.',
            'A2' => 'الشروط if/else، الحلقات for و while، المتغيرات المنطقية، ومصفوفات الفهرس Indexed Arrays.',
            'B1' => 'المصفوفات الترابطية Associative Arrays، الحلقات foreach، الدوال المخصصة وتمرير المعاملات.',
            'B2' => 'معالجة النماذج وسوبرجلوبالز $_GET و $_POST، إدارة الجلسات $_SESSION والكوكيز، وتوابع النصوص والتواريخ.',
            'C1' => 'البرمجة كائنية التوجه OOP: الكلاسات والخصائص والوراثة، فضاءات الأسماء Namespaces، و PDO للاتصال بقواعد البيانات.',
            'C2' => 'خفايا PHP: الخصائص السحرية Magic Methods (__get, __set)، الـ Traits، معالجة الذاكرة واستخدام Generators/Yield، والـ Middleware.'
        ]
    ],
    'css' => [
        'name' => 'سي إس إس (CSS)',
        'icon' => '🎨',
        'curriculum' => [
            'A1' => 'أساسيات CSS: محددات العناصر والفئات (.class و #id)، الألوان color و background، وحجم الخطوط font-size.',
            'A2' => 'نموذج الصندوق Box Model: الهوامش الخارجية margin، الحشوة padding، الحدود borders، و width/height.',
            'B1' => 'تحديد المواقع: خاصية position (relative, absolute, fixed)، التحكم بالعرض display (inline, block, inline-block)، و overflow.',
            'B2' => 'تخطيط Flexbox الشامل: justify-content، align-items، flex-direction، flex-wrap، وتصميم واجهات متجاوبة.',
            'C1' => 'تخطيط CSS Grid ثنائي الأبعاد، استعلامات الشاشات Media Queries للتجاوب مع الهواتف، والتحويلات الانتقالية Transitions.',
            'C2' => 'خفايا CSS: الرسوم المتحركة المعقدة @keyframes، متغيرات CSS المخصصة (--vars)، دوال calc/clamp، وتحسين أداء الرسم (Paint/Reflow).'
        ]
    ],
    'sql' => [
        'name' => 'إس كيو إل (SQL)',
        'icon' => '🗄️',
        'curriculum' => [
            'A1' => 'أساسيات SQL: استعلام SELECT، جلب جميع الأعمدة أو أعمدة محددة من جدول، والفرز البسيط بـ ORDER BY (ASC/DESC).',
            'A2' => 'التصفية والفلترة: شرط WHERE، المعاملات المقارنة (=, <, >)، المعاملات المنطقية AND و OR، ومطابقة النصوص LIKE.',
            'B1' => 'الدوال التجميعية: COUNT و SUM و AVG و MIN و MAX، تجميع البيانات بـ GROUP BY، والتصفية التجميعية بـ HAVING.',
            'B2' => 'تعديل البيانات: الإدراج INSERT INTO، التحديث UPDATE مع WHERE، الحذف DELETE، وإنشاء الجداول CREATE TABLE البسيط.',
            'C1' => 'دمج الجداول: INNER JOIN، LEFT JOIN، RIGHT JOIN، والمفاتيح الأساسية والأجنبية Primary & Foreign Keys.',
            'C2' => 'خفايا SQL: الاستعلامات الفرعية Subqueries المعقدة، الفهارس Indexes وتحسين سرعة الاستعلام EXPLAIN، المعاملات Transactions (COMMIT/ROLLBACK).'
        ]
    ],
    'assembly' => [
        'name' => 'أسمبلي (Assembly x86)',
        'icon' => '⚙️',
        'curriculum' => [
            'A1' => 'أساسيات Assembly x86: السجلات العامة (EAX, EBX, ECX, EDX)، تعليمة نقل البيانات MOV، والقيم الثابتة.',
            'A2' => 'العمليات الحسابية والمنطقية: الجمع ADD، الطرح SUB، الزيادة INC، الإنقاص DEC، والعمليات AND و OR.',
            'B1' => 'التحكم بالمسار: تعليمة المقارنة CMP، وأوامر القفز JMP، JE (إذا تساوى)، JNE (إذا اختلف)، وحلقات LOOP.',
            'B2' => 'إدارة المكدس Stack: تعليمات الدفع PUSH والسحب POP، ومؤشر المكدس ESP، ومؤشر القاعدة EBP.',
            'C1' => 'الدوال والإجراءات: استدعاء الدوال CALL والعودة RET، اصطلاحات التمرير Calling Conventions، وتخصيص المتغيرات المحلية.',
            'C2' => 'خفايا Assembly: مقاطعات النظام Syscalls/Interrupts (int 0x80 / syscall)، عمليات البتات والرايات Flags (ZF, CF, SF, OF)، وتحليل الذاكرة المنخفض.'
        ]
    ],
    'dart' => [
        'name' => 'دارت (Dart)',
        'icon' => '🎯',
        'curriculum' => [
            'A1' => 'أساسيات Dart: دالة void main()، المتغيرات var و int و double و String، دالة print، والعمليات الحسابية.',
            'A2' => 'الشروط if/else، التكرار for و while، المعاملات المنطقية، وسلاسل النصوص وتضمين المتغيرات داخلها ($var).',
            'B1' => 'المجموعات: القوائم List، الخرائط Map، الدوال Functions ذات المعاملات المسماة Named Parameters، ودوال السهم (=>).',
            'B2' => 'سلامة المؤشرات الخالية Null Safety: المتغيرات القابلة للخلو (?)، معامل التوكيد (!)، ومعامل الإسناد الافتراضي (??).',
            'C1' => 'البرمجة كائنية التوجه OOP: الكلاسات والمنشئات المتقدمة (Named/Factory Constructors)، الوراثة والواجهات، والـ Mixins.',
            'C2' => 'البرمجة غير المتزامنة المتقدمة: Future و async/await، التيارات Streams و StreamSubscription، ومعالجة العزل Isolates للأداء المتوازي.'
        ]
    ],
    'python' => [
        'name' => 'بايثون (Python)',
        'icon' => '🐍',
        'curriculum' => [
            'A1' => 'أساسيات Python: الدالة print، المتغيرات النصية والرقمية، العمليات الحسابية، واستقبال المدخلات بـ input().',
            'A2' => 'الشروط if/elif/else، الحلقات التكرارية for و while، المعاملات المنطقية and/or/not، ونصوص f-strings.',
            'B1' => 'القوائم Lists، القواميس Dictionaries، المجموعات Sets، والدوال def وتمرير المعاملات وإرجاع القيم return.',
            'B2' => 'فهم القوائم List Comprehensions، معالجة الاستثناءات try/except، التعامل مع الملفات open/with، والمولدات yield.',
            'C1' => 'البرمجة كائنية التوجه OOP: الكلاسات __init__، الوراثة وتعدد الأشكال، المزينات Decorators، والـ Context Managers.',
            'C2' => 'خفايا Python: الـ Metaclasses، البرمجة غير المتزامنة asyncio، خفايا GIL، وفحص الأنواع المتقدم typing.'
        ]
    ],
    'html' => [
        'name' => 'إتش تي إم إل (HTML5)',
        'icon' => '🌐',
        'curriculum' => [
            'A1' => 'أساسيات HTML: وسوم العناوين h1-h6، الفقرات p، الروابط a مع href، وإدراج الصور img مع src و alt.',
            'A2' => 'القوائم المرتبة ol وغير المرتبة ul، الجداول table/tr/td، وسوم التنسيق b/i/strong/em، وتقسيم div و span.',
            'B1' => 'النماذج Forms: حقول الإدخال input بأنواعها المختلفة، الأزرار button، القوائم المنسدلة select، والسمات required و placeholder.',
            'B2' => 'وسوم HTML5 الدلالية: header و nav و main و section و article و footer، مع تضمين الصوت audio والفيديو video.',
            'C1' => 'الوسوم التفاعلية: لوحة الرسم canvas، تضمين الصفحات iframe، سمات الوصول الرقمي ARIA الأساسية، ومخطط الميتا meta و viewport.',
            'C2' => 'معايير الويب المتقدمة: وسوم الـ Web Components (template و slot)، التخزين المحلي، وتهيئة SEO وتحسين محركات البحث في head.'
        ]
    ],
];

// قائمة سياقات وسيناريوهات عشوائية لتنويع الأسئلة باستمرار
$themePool = [
    'تطبيق توصيل ومطاعم ذكي',
    'لعبة فضاء ومغامرات خيال علمي',
    'متجر إلكتروني للملابس وحساب الخصومات',
    'تطبيق رياضي لمتابعة اللياقة والسعرات',
    'نظام حجز تذاكر قطارات وسياحة',
    'محطة أرصاد جوية وقياس درجات الحرارة',
    'لعبة سباق سيارات وحساب السرعة والوقت',
    'نظام إدارة مستشفى وملفات المرضى'
];
$selectedTheme = $themePool[array_rand($themePool)];

// التحقق من الاختيارات
$selectedLang = $_GET['lang'] ?? null;
$selectedLevel = strtoupper($_GET['level'] ?? 'A1');

if (!isset($levels[$selectedLevel])) {
    $selectedLevel = 'A1';
}

$isLessonActive = ($selectedLang && isset($languages[$selectedLang]));

$exercises = null;
$errorMsg = null;
$randomSeed = rand(10000, 99999);
$generationTime = date("H:i:s");

if ($isLessonActive) {
    $apiKey = getenv('GEMINI_API_KEY') ?: "YOUR_GEMINI_API_KEY";
    $url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=" . $apiKey;

    $langData = $languages[$selectedLang];
    $langName = $langData['name'];
    $levelData = $levels[$selectedLevel];
    $curriculumTopic = $langData['curriculum'][$selectedLevel] ?? $langData['curriculum']['A1'];

    $prompt = 'أنت محرك توليد تمارين برمجية تفاعلية بأسلوب دولينجو.
المطلوب: توليد 8 تمارين متنوعة للغة (' . $langName . ') للمستوى (' . $levelData['name'] . ').
المنهاج المستهدف بدقة: "' . $curriculumTopic . '"
السياق الإبداعي: (' . $selectedTheme . ')
رقم الجلسة: ' . $randomSeed . '

يجب أن تعيد حصراً مصفوفة JSON تحتوي على 8 كائنات بالهيكل والمفاتيح التالية تماماً:
[
  {
    "type": "fill_blank",
    "question": "اكتب هنا نص السؤال بالعربية",
    "code": "كود لغة ' . $langName . ' يحتوي على فراغ ___ واحد",
    "options": ["خيار 1", "خيار 2", "خيار 3"],
    "answer": "الخيار المطابق للفراغ",
    "explanation": "شرح تعليمي في سطر واحد"
  },
  {
    "type": "bug_tap",
    "question": "اضغط على السطر الذي يحتوي على خطأ:",
    "lines": ["سطر 1 سليم", "سطر 2 فيه خطأ", "سطر 3 سليم"],
    "answerIndex": 1,
    "explanation": "شرح الخطأ وكيف يصحح"
  },
  {
    "type": "predict_output",
    "question": "ما هي نتيجة تشغيل هذا الكود؟",
    "code": "كود ينتهي بطباعة",
    "options": ["ناتج 1", "ناتج 2", "ناتج 3"],
    "answer": "الناتج الصحيح",
    "explanation": "توضيح كيف تم الوصول للناتج"
  },
  {
    "type": "true_false",
    "question": "هل هذا الكود البرمجي مكتوب بشكل سليم وسيعمل دون أخطاء؟",
    "code": "كود برمجي إما سليم وإما يحتوي على خطأ في بناء الجملة أو المنطق",
    "answer": true,
    "explanation": "شرح يوضح هل الكود سليم تماماً أم يحتوي على خطأ محدد وكيف يصحح"
  },
  {
    "type": "scramble",
    "question": "رتب أسطر الكود بالترتيب المنطقي للتشغيل:",
    "blocks": ["سطر 2", "سطر 1", "سطر 3"],
    "correctOrder": ["سطر 1", "سطر 2", "سطر 3"],
    "explanation": "توضيح الترتيب المنطقي"
  },
  {
    "type": "code_purpose",
    "question": "ما هو الغرض الأساسي من هذا البرنامج؟",
    "code": "كود برمجي يؤدي وظيفة محددة",
    "options": ["الغرض الأول", "الغرض الثاني الصحيح", "الغرض الثالث"],
    "answer": "الغرض الثاني الصحيح",
    "explanation": "شرح وظيفة البرنامج"
  },
  {
    "type": "type_missing",
    "question": "اكتب الكلمة أو الرمز المفقود مكان الفراغ يدويًا:",
    "code": "كود به فراغ ___",
    "answer": "الكلمة أو الرمز الدقيق المطلوب",
    "explanation": "شرح دور هذا الرمز أو الكلمة"
  },
  {
    "type": "speed_match",
    "question": "طابق كل أداة أو مفهوم مع ما يناسبه:",
    "pairs": {
      "مفهوم 1": "وظيفة 1",
      "مفهوم 2": "وظيفة 2",
      "مفهوم 3": "وظيفة 3"
    },
    "explanation": "تطابق كل مفهوم مع وظيفته"
  }
]';

    $postData = [
        "contents" => [
            ["parts" => [["text" => $prompt]]]
        ],
        "generationConfig" => [
            "response_mime_type" => "application/json",
            "temperature" => 0.8
        ]
    ];

    $ch = curl_init($url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ["Content-Type: application/json"]);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($postData));
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);

    $response = curl_exec($ch);
    $httpStatus = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    $apiResult = json_decode($response, true);
    $rawJson = $apiResult['candidates'][0]['content']['parts'][0]['text'] ?? '[]';
    $exercises = json_decode($rawJson, true);

    if (!is_array($exercises) || count($exercises) < 5) {
        $errorMsg = "تعذر توليد التمارين، يرجى المحاولة مرة أخرى بالضغط على ✕.";
    }
}

// دالة مساعدة لجلب نص السؤال بأمان
function getQuestionText($ex, $default) {
    if (!empty($ex['question'])) return $ex['question'];
    if (!empty($ex['prompt'])) return $ex['prompt'];
    if (!empty($ex['title'])) return $ex['title'];
    return $default;
}
?>
<!DOCTYPE html>
<html lang="ar">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <title>منصة البرمجة التفاعلية (A1 - C2)</title>
  <link rel="stylesheet" href="style.css?v=<?= time() ?>">
</head>
<body>

<?php if (!$isLessonActive || $errorMsg): ?>
  <!-- ==========================================
       الشاشة الرئيسية: اختيار اللغة والمستوى (A1 -> C2)
       ========================================== -->
  <div class="home-screen">
    <div class="home-logo">🦉💻</div>
    <h1 class="home-title">منصة البرمجة التفاعلية</h1>
    <p class="home-subtitle">اختر لغة البرمجة ومستواك المعتمد (من A1 حتى C2) لبدء التحدي التفاعلي بالذكاء الاصطناعي</p>

    <?php if ($errorMsg): ?>
      <div style="background-color: #3b1e22; border: 1px solid #ea2b2b; color: #ff8080; padding: 12px; border-radius: 12px; width: 100%; font-size: 14px;">
        ⚠️ <?= htmlspecialchars($errorMsg) ?>
      </div>
    <?php endif; ?>

    <form method="GET" action="index.php" class="setup-form">
      <div class="form-group">
        <label class="form-label" for="lang">
          <span>🌐</span> لغة البرمجة المستهدفة:
        </label>
        <select name="lang" id="lang" class="custom-select" required>
          <?php foreach ($languages as $key => $lang): ?>
            <option value="<?= $key ?>" <?= ($selectedLang === $key) ? 'selected' : '' ?>>
              <?= $lang['icon'] ?> <?= $lang['name'] ?>
            </option>
          <?php endforeach; ?>
        </select>
      </div>

      <div class="form-group">
        <label class="form-label" for="level">
          <span>📶</span> حدد مستواك الدقيق (A1 - C2):
        </label>
        <select name="level" id="level" class="custom-select" required>
          <?php foreach ($levels as $lvlKey => $lvlInfo): ?>
            <option value="<?= $lvlKey ?>" <?= ($selectedLevel === $lvlKey) ? 'selected' : '' ?>>
              <?= $lvlInfo['name'] ?>
            </option>
          <?php endforeach; ?>
        </select>
      </div>

      <button type="submit" class="btn-start">انطلق وابدأ التحدي 🚀</button>
    </form>
  </div>

<?php else: ?>
  <!-- ==========================================
       شاشة الدرس: السؤال خطوة بخطوة (Duolingo Style)
       ========================================== -->
  <?php
    $ex1 = $exercises[0] ?? null;
    $ex2 = $exercises[1] ?? null;
    $ex3 = $exercises[2] ?? null;
    $ex4 = $exercises[3] ?? null;
    $ex5 = $exercises[4] ?? null;
    $ex6 = $exercises[5] ?? null;
    $ex7 = $exercises[6] ?? null;
    $ex8 = $exercises[7] ?? null;
  ?>

  <!-- Navigation Bar -->
  <header class="top-nav">
    <a href="index.php" class="close-btn" title="العودة للشاشة الرئيسية">✕</a>
    <div class="progress-container">
      <div id="progress-fill" class="progress-fill"></div>
    </div>
    <span id="question-counter" class="question-counter">1 / 8</span>
  </header>

  <div style="text-align: center; font-size: 11px; color: #8496a0; margin-top: -6px; margin-bottom: 8px;">
    <?= $languages[$selectedLang]['icon'] ?> <b><?= $languages[$selectedLang]['name'] ?></b> • <span style="background-color: #202f36; padding: 2px 8px; border-radius: 6px; color: #58cc02; font-weight: bold;"><?= $selectedLevel ?></span> | 🎭 سياق: <b style="color: #1cb0f6;"><?= htmlspecialchars($selectedTheme) ?></b>
  </div>

  <!-- Main Container -->
  <main class="main-wrapper">

    <!-- 1. ملء الفراغ بالخيارات -->
    <?php if ($ex1): ?>
    <section id="step-1" class="step-card active">
      <span class="question-type-badge">تمرين 1 • ملء الفراغ</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex1, "أكمل الكود البرمجي التالي بملء الفراغ:")) ?></h2>
      <div class="code-box"><?= htmlspecialchars($ex1['code'] ?? '') ?></div>
      <div class="options-grid">
        <?php foreach ($ex1['options'] as $opt): ?>
          <button class="opt-btn" onclick="checkOption(this, <?= ($opt === $ex1['answer']) ? 'true' : 'false' ?>, <?= htmlspecialchars(json_encode($ex1['answer'])) ?>, <?= htmlspecialchars(json_encode($ex1['explanation'] ?? '')) ?>)">
            <?= htmlspecialchars($opt) ?>
          </button>
        <?php endforeach; ?>
      </div>
    </section>
    <?php endif; ?>

    <!-- 2. صائد الأخطاء -->
    <?php if ($ex2): ?>
    <section id="step-2" class="step-card">
      <span class="question-type-badge">تمرين 2 • صائد الأخطاء</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex2, "اضغط على السطر الذي يحتوي على خطأ برمجي:")) ?></h2>
      <div>
        <?php 
          $correctLineText = $ex2['lines'][$ex2['answerIndex']] ?? '';
        ?>
        <?php foreach ($ex2['lines'] as $idx => $line): ?>
          <button class="line-btn" onclick="checkOption(this, <?= ($idx === (int)$ex2['answerIndex']) ? 'true' : 'false' ?>, <?= htmlspecialchars(json_encode('السطر ' . ($ex2['answerIndex'] + 1) . ': ' . $correctLineText)) ?>, <?= htmlspecialchars(json_encode($ex2['explanation'] ?? '')) ?>)">
            <?= htmlspecialchars($line) ?>
          </button>
        <?php endforeach; ?>
      </div>
    </section>
    <?php endif; ?>

    <!-- 3. توقع الناتج -->
    <?php if ($ex3): ?>
    <section id="step-3" class="step-card">
      <span class="question-type-badge">تمرين 3 • توقع الناتج</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex3, "ما هي نتيجة تشغيل هذا الكود البرمجي؟")) ?></h2>
      <div class="code-box"><?= htmlspecialchars($ex3['code'] ?? '') ?></div>
      <div class="options-grid">
        <?php foreach ($ex3['options'] as $opt): ?>
          <button class="opt-btn" onclick="checkOption(this, <?= ($opt === $ex3['answer']) ? 'true' : 'false' ?>, <?= htmlspecialchars(json_encode($ex3['answer'])) ?>, <?= htmlspecialchars(json_encode($ex3['explanation'] ?? '')) ?>)">
            <?= htmlspecialchars($opt) ?>
          </button>
        <?php endforeach; ?>
      </div>
    </section>
    <?php endif; ?>

    <!-- 4. صح أم خطأ (سلامة الكود) -->
    <?php if ($ex4): ?>
    <section id="step-4" class="step-card">
      <span class="question-type-badge">تمرين 4 • هل الكود سليم؟</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex4, "هل هذا الكود البرمجي مكتوب بشكل سليم وسيعمل دون أخطاء؟")) ?></h2>
      <div class="code-box"><?= htmlspecialchars($ex4['code'] ?? '') ?></div>
      <div class="options-grid">
        <?php $ansText = $ex4['answer'] ? 'كود سليم ✔️' : 'كود به خطأ ❌'; ?>
        <button class="opt-btn" onclick="checkOption(this, <?= ($ex4['answer'] === true) ? 'true' : 'false' ?>, <?= htmlspecialchars(json_encode($ansText)) ?>, <?= htmlspecialchars(json_encode($ex4['explanation'] ?? '')) ?>)">كود سليم ✔️</button>
        <button class="opt-btn" onclick="checkOption(this, <?= ($ex4['answer'] === false) ? 'true' : 'false' ?>, <?= htmlspecialchars(json_encode($ansText)) ?>, <?= htmlspecialchars(json_encode($ex4['explanation'] ?? '')) ?>)">كود به خطأ ❌</button>
      </div>
    </section>
    <?php endif; ?>

    <!-- 5. ترتيب الكتل المبعثرة -->
    <?php if ($ex5): ?>
    <section id="step-5" class="step-card">
      <span class="question-type-badge">تمرين 5 • رتب الكتل</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex5, "رتب أسطر الكود بالترتيب المنطقي السليم للتشغيل:")) ?></h2>
      <div id="scramble-display" class="code-box" style="min-height: 60px; color: #fff;"></div>
      <div class="scramble-pool" id="scramble-btns">
        <?php foreach ($ex5['blocks'] as $idx => $block): ?>
          <button class="scramble-item" onclick="selectScrambleBlock(this, <?= $idx ?>)"><?= htmlspecialchars($block) ?></button>
        <?php endforeach; ?>
      </div>
      <button onclick="resetCurrentScramble()" style="margin-top: 15px; background: none; border: none; color: #1cb0f6; font-size: 14px; font-weight: bold; cursor: pointer; text-align: right;">↺ إعادة الترتيب من البداية</button>
    </section>
    <script>
      window.scrambleBlocks = <?= json_encode($ex5['blocks'] ?? []) ?>;
      window.correctOrder = <?= json_encode($ex5['correctOrder'] ?? []) ?>;
      window.scrambleExplanation = <?= json_encode($ex5['explanation'] ?? '') ?>;
    </script>
    <?php endif; ?>

    <!-- 6. تحديد الغرض من البرنامج -->
    <?php if ($ex6): ?>
    <section id="step-6" class="step-card">
      <span class="question-type-badge">تمرين 6 • الغرض من الكود</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex6, "ما هو الغرض الأساسي من هذا البرنامج؟")) ?></h2>
      <div class="code-box"><?= htmlspecialchars($ex6['code'] ?? '') ?></div>
      <div class="options-grid">
        <?php foreach ($ex6['options'] as $opt): ?>
          <button class="opt-btn" onclick="checkOption(this, <?= ($opt === $ex6['answer']) ? 'true' : 'false' ?>, <?= htmlspecialchars(json_encode($ex6['answer'])) ?>, <?= htmlspecialchars(json_encode($ex6['explanation'] ?? '')) ?>)">
            <?= htmlspecialchars($opt) ?>
          </button>
        <?php endforeach; ?>
      </div>
    </section>
    <?php endif; ?>

    <!-- 7. كتابة الجزء الناقص يدوياً -->
    <?php if ($ex7): ?>
    <section id="step-7" class="step-card">
      <span class="question-type-badge">تمرين 7 • اكتب الكود بنفسك</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex7, "اكتب الكلمة أو الرمز المفقود مكان الفراغ يدويًا:")) ?></h2>
      <div class="code-box"><?= htmlspecialchars($ex7['code'] ?? '') ?></div>
      <div class="input-wrapper">
        <input type="text" id="type-input" class="duo-input" placeholder="اكتب الرمز أو الكلمة..." autocomplete="off" autocapitalize="none">
      </div>
    </section>
    <script>
      window.ex7Answer = <?= json_encode($ex7['answer'] ?? '') ?>;
      window.ex7Expl = <?= json_encode($ex7['explanation'] ?? '') ?>;
    </script>
    <?php endif; ?>

    <!-- 8. مطابقة الأزواج (Speed Match) -->
    <?php if ($ex8 && !empty($ex8['pairs'])): ?>
    <?php 
      $keys = array_keys($ex8['pairs']);
      $values = array_values($ex8['pairs']);
      shuffle($values);
    ?>
    <section id="step-8" class="step-card">
      <span class="question-type-badge">تمرين 8 • مطابقة المفاهيم</span>
      <h2 class="question-text"><?= htmlspecialchars(getQuestionText($ex8, "طابق كل مفهوم مع تعريفه أو استخدامه المناسب:")) ?></h2>
      <div class="match-columns">
        <div class="match-side">
          <?php foreach ($keys as $k): ?>
            <button class="match-card" onclick="selectLeftPair(this, <?= htmlspecialchars(json_encode($k)) ?>)"><?= htmlspecialchars($k) ?></button>
          <?php endforeach; ?>
        </div>
        <div class="match-side">
          <?php foreach ($values as $v): ?>
            <button class="match-card" onclick="selectRightPair(this, <?= htmlspecialchars(json_encode($v)) ?>)"><?= htmlspecialchars($v) ?></button>
          <?php endforeach; ?>
        </div>
      </div>
    </section>
    <script>
      window.matchPairs = <?= json_encode($ex8['pairs']) ?>;
      window.matchExplanation = <?= json_encode($ex8['explanation'] ?? '') ?>;
    </script>
    <?php endif; ?>

    <!-- شاشة إتمام الدرس -->
    <div id="finish-screen" class="finish-screen">
      <div class="finish-icon">🏆</div>
      <h1 class="finish-title">درس مكتمل بنجاح!</h1>
      <p class="finish-desc">أحسنت! أتممت بنجاح تمارين <?= htmlspecialchars($languages[$selectedLang]['name']) ?> للمستوى <?= htmlspecialchars($selectedLevel) ?>.</p>
      <div style="display: flex; gap: 10px; width: 100%; max-width: 320px; margin-top: 15px;">
        <button class="action-btn" onclick="location.reload()" style="flex: 1;">تكرار بأسئلة جديدة ↻</button>
        <a href="index.php" class="action-btn" style="flex: 1; background-color: #1cb0f6; border-bottom-color: #1899d6; text-decoration: none; text-align: center; display: flex; align-items: center; justify-content: center;">لغة أخرى 🏠</a>
      </div>
    </div>

  </main>

  <!-- Bottom Sheet / Feedback Area -->
  <footer id="bottom-bar" class="bottom-bar">
    <div id="feedback-content" class="feedback-content">
      <div id="feedback-title" class="feedback-title"></div>
      <div id="feedback-desc" class="feedback-desc"></div>
    </div>
    <button id="main-action-btn" class="action-btn" onclick="handleMainAction()">تحقق</button>
  </footer>

  <script src="script.js?v=<?= time() ?>"></script>
<?php endif; ?>

</body>
</html>
