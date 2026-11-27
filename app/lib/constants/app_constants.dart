import 'package:flutter/material.dart';

class LanguageInfo {
  final String id;
  final String name;
  final String mono; // e.g. "PY", "JS", "C"
  final int darkTint; // Background badge color (dark)
  final int darkFg; // Foreground text color (dark)
  final int lightTint; // Background badge color (light)
  final int lightFg; // Foreground text color (light)
  final Map<String, String> curriculum;

  const LanguageInfo({
    required this.id,
    required this.name,
    required this.mono,
    required this.darkTint,
    required this.darkFg,
    required this.lightTint,
    required this.lightFg,
    required this.curriculum,
  });

  int getTint(bool isDark) => isDark ? darkTint : lightTint;
  int getFg(bool isDark) => isDark ? darkFg : lightFg;

  // Backwards compatibility
  int get tint => darkTint;
  int get fg => darkFg;
}

class AppPalette {
  final bool isDark;

  // Primary brand identity
  final Color brandPink; // وردي الهوية
  final Color brandDarkPink; // وردي داكن
  final Color brandLightPink; // وردي فاتح

  // Core background & surfaces
  final Color background; // خلفية الشاشة
  final Color cardBg; // خلفية البطاقات
  final Color border; // حدود البطاقات والعناصر
  final Color borderSubtle; // حدود خفيفة
  final Color codeBg; // خلفية محرر الكود

  // Typography
  final Color textMain; // النص الرئيسي
  final Color textMuted; // النص الثانوي
  final Color textDim; // النص الباهت

  // Status & Gamification
  final Color success; // إجابة صحيحة
  final Color successBg; // خلفية النتيجة الصحيحة
  final Color successBorder; // حدود النتيجة الصحيحة
  final Color successText; // نص الإجابة الصحيحة
  final Color error; // إجابة خاطئة
  final Color errorBg; // خلفية الخطأ
  final Color errorBorder; // حدود الخطأ
  final Color xpYellow; // نقاط XP والحرائق

  // Shimmer colors for skeleton loader
  final Color shimmerBase;
  final Color shimmerHighlight;

  const AppPalette({
    required this.isDark,
    required this.brandPink,
    required this.brandDarkPink,
    required this.brandLightPink,
    required this.background,
    required this.cardBg,
    required this.border,
    required this.borderSubtle,
    required this.codeBg,
    required this.textMain,
    required this.textMuted,
    required this.textDim,
    required this.success,
    required this.successBg,
    required this.successBorder,
    required this.successText,
    required this.error,
    required this.errorBg,
    required this.errorBorder,
    required this.xpYellow,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  // Dark Theme Palette (الوضع الليلي)
  static const AppPalette dark = AppPalette(
    isDark: true,
    brandPink: Color(0xFFE44869),
    brandDarkPink: Color(0xFFB02F4D),
    brandLightPink: Color(0xFFFF8AA1),
    background: Color(0xFF15121B),
    cardBg: Color(0xFF1E1A26),
    border: Color(0xFF342D40),
    borderSubtle: Color(0xFF272131),
    codeBg: Color(0xFF0F0C14),
    textMain: Color(0xFFF6F3F8),
    textMuted: Color(0xFFA99FB8),
    textDim: Color(0xFF867B97),
    success: Color(0xFF38D9A9),
    successBg: Color(0x2638D9A9),
    successBorder: Color(0xFF1F5C4A),
    successText: Color(0xFF38D9A9),
    error: Color(0xFFFF9A5C),
    errorBg: Color(0x26FF9A5C),
    errorBorder: Color(0xFF6B3A22),
    xpYellow: Color(0xFFFFC247),
    shimmerBase: Color(0xFF231E2C),
    shimmerHighlight: Color(0xFF342C42),
  );

  // Light Theme Palette (الوضع النهاري - Flow)
  static const AppPalette light = AppPalette(
    isDark: false,
    brandPink: Color(0xFFE44869),
    brandDarkPink: Color(0xFFB81F42),
    brandLightPink: Color(0xFFFBE2E8),
    background: Color(0xFFFFF9FA),
    cardBg: Color(0xFFFFFFFF),
    border: Color(0xFFE9CFD6),
    borderSubtle: Color(0xFFF7EDF0),
    codeBg: Color(0xFFFBF1F4),
    textMain: Color(0xFF2A1820),
    textMuted: Color(0xFF7A6670),
    textDim: Color(0xFF9A8590),
    success: Color(0xFF38D9A9),
    successBg: Color(0xFFE6F9F2),
    successBorder: Color(0xFF9FE3CB),
    successText: Color(0xFF0B7A5A),
    error: Color(0xFFFF9A5C),
    errorBg: Color(0xFFFFF0EA),
    errorBorder: Color(0xFFFFCBB2),
    xpYellow: Color(0xFFF5A623),
    shimmerBase: Color(0xFFF0DCE1),
    shimmerHighlight: Color(0xFFFFFFFF),
  );
}

class AppColors {
  // Legacy constants for backward-compatibility
  static const int brandPink = 0xFFE44869;
  static const int brandDarkPink = 0xFFB02F4D;
  static const int brandLightPink = 0xFFFF8AA1;
  static const int background = 0xFF15121B;
  static const int cardBg = 0xFF1E1A26;
  static const int border = 0xFF342D40;
  static const int codeBg = 0xFF0F0C14;
  static const int borderSubtle = 0xFF272131;
  static const int textMuted = 0xFFA99FB8;
  static const int textMain = 0xFFF6F3F8;
  static const int textDim = 0xFF867B97;
  static const int surface = 0xFF1E1A26;

  static const int success = 0xFF38D9A9;
  static const int successLight = 0xFF5FE8BF;
  static const int successBg = 0xFF10302A;
  static const int successBorder = 0xFF1F5C4A;
  static const int successShadow = 0xFF1E9C77;

  static const int error = 0xFFFF9A5C;
  static const int xpYellow = 0xFFFFC247;
}

class AppConstants {
  static const Map<String, String> levels = {
    'A1': 'A1 - مبتدئ تماماً (Beginner)',
    'A2': 'A2 - أساسي (Elementary)',
    'B1': 'B1 - متوسط أول (Intermediate)',
    'B2': 'B2 - متوسط متقدم (Upper-Intermediate)',
    'C1': 'C1 - متقدم احترافي (Advanced)',
    'C2': 'C2 - خبير وإتقان كامل (Mastery)',
  };

  static const List<LanguageInfo> languages = [
    LanguageInfo(
      id: 'python',
      name: 'Python',
      mono: 'Py',
      darkTint: 0xFF2B3A4A,
      darkFg: 0xFF4B8BBE,
      lightTint: 0xFFE3EDFF,
      lightFg: 0xFF2455A8,
      curriculum: {
        'A1': 'أساسيات Python: الدالة print، المتغيرات النصية والرقمية، العمليات الحسابية، واستقبال المدخلات بـ input().',
        'A2': 'الشروط if/elif/else، الحلقات التكرارية for و while، المعاملات المنطقية and/or/not، ونصوص f-strings.',
        'B1': 'القوائم Lists، القواميس Dictionaries، المجموعات Sets، والدوال def وتمرير المعاملات وإرجاع القيم return.',
        'B2': 'فهم القوائم List Comprehensions، معالجة الاستثناءات try/except، التعامل مع الملفات open/with، والمولدات yield.',
        'C1': 'البرمجة كائنية التوجه OOP: الكلاسات __init__، الوراثة وتعدد الأشكال، المزينات Decorators، والـ Context Managers.',
        'C2': 'خفايا Python: الـ Metaclasses، البرمجة غير المتزامنة asyncio، خفايا GIL، وفحص الأنواع المتقدم typing.',
      },
    ),
    LanguageInfo(
      id: 'javascript',
      name: 'JavaScript',
      mono: 'JS',
      darkTint: 0xFF3D3820,
      darkFg: 0xFFFFD700,
      lightTint: 0xFFFFF3C7,
      lightFg: 0xFF8A6100,
      curriculum: {
        'A1': 'أساسيات JS: المتغيرات let و const، أنواع البيانات الأولية، console.log، والعمليات الحسابية.',
        'A2': 'الشروط if/else، التكرار for و while، القوالب النصية Template Literals، والمقارنات == و ===.',
        'B1': 'الدوال العادية والسهمية Arrow Functions، المصفوفات وتوابعها push/pop/slice، والكائنات البسيطة.',
        'B2': 'توابع المصفوفات المتقدمة map/filter/reduce، التفكيك Destructuring، معالجة الأخطاء try/catch، ومفهوم Scope & Closures.',
        'C1': 'البرمجة غير المتزامنة: الوعود Promises، دوال async/await، معالجة fetch API، والـ Event Loop.',
        'C2': 'خفايا JS: الـ Prototypes و Prototype Chain، المولدات Generators و Iterators، WeakMap/WeakSet، وتحسين محرك V8.',
      },
    ),
    LanguageInfo(
      id: 'html',
      name: 'HTML5',
      mono: 'H5',
      darkTint: 0xFF3F2620,
      darkFg: 0xFFE44D26,
      lightTint: 0xFFFFE9E1,
      lightFg: 0xFFB23A1B,
      curriculum: {
        'A1': 'أساسيات HTML: وسوم العناوين h1-h6، الفقرات p، الروابط a مع href، وإدراج الصور img مع src و alt.',
        'A2': 'القوائم المرتبة ol وغير المرتبة ul، الجداول table/tr/td، وسوم التنسيق b/i/strong/em، وتقسيم div و span.',
        'B1': 'النماذج Forms: حقول الإدخال input بأنواعها المختلفة، الأزرار button، القوائم المنسدلة select، والسمات required و placeholder.',
        'B2': 'وسوم HTML5 الدلالية: header و nav و main و section و article و footer، مع تضمين الصوت audio والفيديو video.',
        'C1': 'الوسوم التفاعلية: لوحة الرسم canvas، تضمين الصفحات iframe، سمات الوصول الرقمي ARIA الأساسية، ومخطط الميتا meta و viewport.',
        'C2': 'معايير الويب المتقدمة: وسوم الـ Web Components (template و slot)، التخزين المحلي، وتهيئة SEO وتحسين محركات البحث في head.',
      },
    ),
    LanguageInfo(
      id: 'css',
      name: 'CSS3',
      mono: 'CS',
      darkTint: 0xFF202F44,
      darkFg: 0xFF264DE4,
      lightTint: 0xFFE6E8FF,
      lightFg: 0xFF3B45B8,
      curriculum: {
        'A1': 'أساسيات CSS: محددات العناصر والفئات (.class و #id)، الألوان color و background، وحجم الخطوط font-size.',
        'A2': 'نموذج الصندوق Box Model: الهوامش الخارجية margin، الحشوة padding، الحدود borders، و width/height.',
        'B1': 'تحديد المواقع: خاصية position (relative, absolute, fixed)، التحكم بالعرض display (inline, block, inline-block)، و overflow.',
        'B2': 'تخطيط Flexbox الشامل: justify-content، align-items، flex-direction، flex-wrap، وتصميم واجهات متجاوبة.',
        'C1': 'تخطيط CSS Grid ثنائي الأبعاد، استعلامات الشاشات Media Queries للتجاوب مع الهواتف، والتحويلات الانتقالية Transitions.',
        'C2': 'خفايا CSS: الرسوم المتحركة المعقدة @keyframes، متغيرات CSS المخصصة (--vars)، دوال calc/clamp، وتحسين أداء الرسم (Paint/Reflow).',
      },
    ),
    LanguageInfo(
      id: 'c',
      name: 'C',
      mono: 'C',
      darkTint: 0xFF202A38,
      darkFg: 0xFF5C6BC0,
      lightTint: 0xFFE3EBF8,
      lightFg: 0xFF34568C,
      curriculum: {
        'A1': 'أساسيات C: دالة main، الطباعة بـ printf، الإدخال بـ scanf، المتغيرات int و float، والجمع والطرح.',
        'A2': 'الشروط if/else و switch، الحلقات التكرارية for و while، والمتغيرات المنطقية وحساب الباقي %.',
        'B1': 'المصفوفات أحادية وثنائية الأبعاد (1D/2D Arrays)، سلاسل النصوص char arrays/strings، والدوال وتمرير القيم.',
        'B2': 'المؤشرات الأساسية Pointers (& و *)، وتمرير المؤشرات للدوال، والهياكل Structs وتعدادات enum.',
        'C1': 'إدارة الذاكرة الديناميكية malloc و free و calloc، مؤشرات الدوال Function Pointers، والقوائم المتصلة Linked Lists.',
        'C2': 'خفايا C: إدارة الذاكرة المنخفضة، Bitwise manipulation، الماكرو والمعالج المسبق #define، وتحسين أداء الذاكرة والتخزين المؤقت.',
      },
    ),
    LanguageInfo(
      id: 'java',
      name: 'Java',
      mono: 'Jv',
      darkTint: 0xFF3D2520,
      darkFg: 0xFFE76F00,
      lightTint: 0xFFFFE3E0,
      lightFg: 0xFFA63A2E,
      curriculum: {
        'A1': 'أساسيات Java: بنية الكلاس الرئيسي ودالة public static void main، الطباعة بـ System.out.println، والمتغيرات int/double.',
        'A2': 'استقبال المدخلات بـ Scanner، الشروط if/else، والحلقات for و while، والمعاملات المنطقية.',
        'B1': 'المصفوفات Arrays، الدوال Methods وتمرير المعاملات والقيم المعادة، واستخدام ArrayList البسيط.',
        'B2': 'البرمجة كائنية التوجه OOP: إنشاء Classes و Objects، المنشئات Constructors، الكبسلة Encapsulation والـ Getters/Setters.',
        'C1': 'الوراثة Inheritance، تعدد الأشكال Polymorphism، الكلاسات المجردة Abstract Classes والواجهات Interfaces، والـ Exceptions.',
        'C2': 'خفايا Java: الـ Generics المتقدمة، تعبيرات Lambda و Streams API، الخيوط وتزامن الذاكرة Multithreading/Concurrency، وخفايا JVM.',
      },
    ),
    LanguageInfo(
      id: 'dart',
      name: 'Dart',
      mono: 'Dt',
      darkTint: 0xFF1B3338,
      darkFg: 0xFF00B4AB,
      lightTint: 0xFFDDF3FF,
      lightFg: 0xFF0B6FA3,
      curriculum: {
        'A1': 'أساسيات Dart: دالة void main()، المتغيرات var و int و double و String، دالة print، والعمليات الحسابية.',
        'A2': 'الشروط if/else، التكرار for و while، المعاملات المنطقية، وسلاسل النصوص وتضمين المتغيرات داخلها (\$var).',
        'B1': 'المجموعات: القوائم List، الخرائط Map، الدوال Functions ذات المعاملات المسماة Named Parameters، ودوال السهم (=>).',
        'B2': 'سلامة المؤشرات الخالية Null Safety: المتغيرات القابلة للخلو (?)، معامل التوكيد (!)، ومعامل الإسناد الافتراضي (??).',
        'C1': 'البرمجة كائنية التوجه OOP: الكلاسات والمنشئات المتقدمة (Named/Factory Constructors)، الوراثة والواجهات، والـ Mixins.',
        'C2': 'البرمجة غير المتزامنة المتقدمة: Future و async/await، التيارات Streams و StreamSubscription، ومعالجة العزل Isolates للأداء المتوازي.',
      },
    ),
    LanguageInfo(
      id: 'php',
      name: 'PHP',
      mono: 'PHP',
      darkTint: 0xFF2A283D,
      darkFg: 0xFF8892BF,
      lightTint: 0xFFECE7FF,
      lightFg: 0xFF5B3FC4,
      curriculum: {
        'A1': 'أساسيات PHP: المتغيرات المسبوقة بـ \$، الطباعة بـ echo، دمج النصوص بنقطة (.)، والعمليات الحسابية.',
        'A2': 'الشروط if/else، الحلقات for و while، المتغيرات المنطقية، ومصفوفات الفهرس Indexed Arrays.',
        'B1': 'المصفوفات الترابطية Associative Arrays، الحلقات foreach، الدوال المخصصة وتمرير المعاملات.',
        'B2': 'معالجة النماذج وسوبرجلوبالز \$_GET و \$_POST، إدارة الجلسات \$_SESSION والكوكيز، وتوابع النصوص والتواريخ.',
        'C1': 'البرمجة كائنية التوجه OOP: الكلاسات والخصائص والوراثة، فضاءات الأسماء Namespaces، و PDO للاتصال بقواعد البيانات.',
        'C2': 'خفايا PHP: الخصائص السحرية Magic Methods (__get, __set)، الـ Traits، معالجة الذاكرة واستخدام Generators/Yield، والـ Middleware.',
      },
    ),
    LanguageInfo(
      id: 'sql',
      name: 'SQL',
      mono: 'SQL',
      darkTint: 0xFF203333,
      darkFg: 0xFF009688,
      lightTint: 0xFFFFEBD2,
      lightFg: 0xFF9A5200,
      curriculum: {
        'A1': 'أساسيات SQL: استعلام SELECT، جلب جميع الأعمدة أو أعمدة محددة من جدول، والفرز البسيط بـ ORDER BY (ASC/DESC).',
        'A2': 'التصفية والفلترة: شرط WHERE، المعاملات المقارنة (=, <, >)، المعاملات المنطقية AND و OR، ومطابقة النصوص LIKE.',
        'B1': 'الدوال التجميعية: COUNT و SUM و AVG و MIN و MAX، تجميع البيانات بـ GROUP BY، والتصفية التجميعية بـ HAVING.',
        'B2': 'تعديل البيانات: الإدراج INSERT INTO، التحديث UPDATE مع WHERE، الحذف DELETE، وإنشاء الجداول CREATE TABLE البسيط.',
        'C1': 'دمج الجداول: INNER JOIN، LEFT JOIN، RIGHT JOIN، والمفاتيح الأساسية والأجنبية Primary & Foreign Keys.',
        'C2': 'خفايا SQL: الاستعلامات الفرعية Subqueries المعقدة، الفهارس Indexes وتحسين سرعة الاستعلام EXPLAIN، المعاملات Transactions (COMMIT/ROLLBACK).',
      },
    ),
    LanguageInfo(
      id: 'assembly',
      name: 'Assembly',
      mono: 'As',
      darkTint: 0xFF352B24,
      darkFg: 0xFFD48800,
      lightTint: 0xFFEAEAF0,
      lightFg: 0xFF4B4B5C,
      curriculum: {
        'A1': 'أساسيات Assembly x86: السجلات العامة (EAX, EBX, ECX, EDX)، تعليمة نقل البيانات MOV، والقيم الثابتة.',
        'A2': 'العمليات الحسابية والمنطقية: الجمع ADD، الطرح SUB، الزيادة INC، الإنقاص DEC، والعمليات AND و OR.',
        'B1': 'التحكم بالمسار: تعليمة المقارنة CMP، وأوامر القفز JMP، JE (إذا تساوى)، JNE (إذا اختلف)، وحلقات LOOP.',
        'B2': 'إدارة المكدس Stack: تعليمات الدفع PUSH والسحب POP، ومؤشر المكدس ESP، ومؤشر القاعدة EBP.',
        'C1': 'الدوال والإجراءات: استدعاء الدوال CALL والعودة RET، اصطلاحات التمرير Calling Conventions، وتخصيص المتغيرات المحلية.',
        'C2': 'خفايا Assembly: مقاطعات النظام Syscalls/Interrupts (int 0x80 / syscall)، عمليات البتات والرايات Flags (ZF, CF, SF, OF)، وتحليل الذاكرة المنخفض.',
      },
    ),
  ];

  static const List<String> themePool = [
    'تطبيق توصيل ومطاعم ذكي',
    'لعبة فضاء ومغامرات خيال علمي',
    'متجر إلكتروني للملابس وحساب الخصومات',
    'نظام إدارة مستشفى وحجز المواعيد',
    'محفظة رقمية وتتبع العملات المالية',
    'منصة بث موسيقى وقوائم تشغيل',
    'تطبيق طقس ومستشعرات ذكية',
    'نظام حجز تذاكر قطارات وسفر',
  ];
}
