class ExerciseModel {
  final String type;
  final String question;
  final String code;
  final List<String> options;
  final dynamic answer;
  final String explanation;
  final List<String> lines;
  final int answerIndex;
  final List<String> blocks;
  final List<String> correctOrder;
  final List<List<int>> interchangeable;
  final Map<String, String> pairs;

  ExerciseModel({
    required this.type,
    required this.question,
    this.code = '',
    this.options = const [],
    this.answer,
    this.explanation = '',
    this.lines = const [],
    this.answerIndex = 0,
    this.blocks = const [],
    this.correctOrder = const [],
    this.interchangeable = const [],
    this.pairs = const {},
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    // Handling pairs
    Map<String, String> parsedPairs = {};
    if (json['pairs'] is Map) {
      json['pairs'].forEach((k, v) {
        parsedPairs[k.toString()] = v.toString();
      });
    }

    return ExerciseModel(
      type: json['type']?.toString() ?? 'fill_blank',
      question: json['question']?.toString() ??
          json['prompt']?.toString() ??
          json['title']?.toString() ??
          'تمرين تفاعلي',
      code: json['code']?.toString() ?? '',
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      answer: json['answer'],
      explanation: json['explanation']?.toString() ?? '',
      lines: (json['lines'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      answerIndex: (json['answerIndex'] is int)
          ? json['answerIndex']
          : int.tryParse(json['answerIndex']?.toString() ?? '0') ?? 0,
      blocks: (json['blocks'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      correctOrder: (json['correctOrder'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      interchangeable: (json['interchangeable'] as List<dynamic>?)
              ?.map((group) => (group as List<dynamic>)
                  .map((idx) => int.tryParse(idx.toString()) ?? 0)
                  .toList())
              .toList() ??
          [],
      pairs: parsedPairs,
    );
  }
}
