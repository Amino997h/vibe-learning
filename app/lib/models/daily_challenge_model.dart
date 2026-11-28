class DailyChallengeModel {
  final String title;
  final String story;
  final String task;
  final String? inputExample;
  final String outputExample;
  final String starterCode;
  final List<String> hints;
  final String languageName;
  final String levelKey;

  const DailyChallengeModel({
    required this.title,
    required this.story,
    required this.task,
    this.inputExample,
    required this.outputExample,
    required this.starterCode,
    this.hints = const [],
    required this.languageName,
    required this.levelKey,
  });

  factory DailyChallengeModel.fromJson(Map<String, dynamic> json, {required String languageName, required String levelKey}) {
    return DailyChallengeModel(
      title: json['title']?.toString() ?? 'تحدي اليوم البرمجي',
      story: json['story']?.toString() ?? '',
      task: json['task']?.toString() ?? '',
      inputExample: json['inputExample']?.toString(),
      outputExample: json['outputExample']?.toString() ?? '',
      starterCode: json['starterCode']?.toString() ?? '',
      hints: (json['hints'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      languageName: languageName,
      levelKey: levelKey,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'story': story,
      'task': task,
      'inputExample': inputExample,
      'outputExample': outputExample,
      'starterCode': starterCode,
      'hints': hints,
      'languageName': languageName,
      'levelKey': levelKey,
    };
  }
}

class ChallengeEvaluationResult {
  final bool isCorrect;
  final int stars; // 1 to 3
  final String praise; // ثناء على ما أتقنه
  final String feedback; // شرح وتقييم الحل
  final String hint; // تلميح في حال الخطأ
  final String improvedCode; // كود مثالي للاستفادة

  const ChallengeEvaluationResult({
    required this.isCorrect,
    required this.stars,
    required this.praise,
    required this.feedback,
    required this.hint,
    required this.improvedCode,
  });

  factory ChallengeEvaluationResult.fromJson(Map<String, dynamic> json) {
    return ChallengeEvaluationResult(
      isCorrect: json['isCorrect'] == true,
      stars: (json['stars'] is num) ? (json['stars'] as num).toInt().clamp(1, 3) : (json['isCorrect'] == true ? 3 : 1),
      praise: json['praise']?.toString() ?? '',
      feedback: json['feedback']?.toString() ?? '',
      hint: json['hint']?.toString() ?? '',
      improvedCode: json['improvedCode']?.toString() ?? '',
    );
  }
}
