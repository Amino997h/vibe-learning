class StationModel {
  final String id;
  final String languageId;
  final String level; // 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'
  final int order; // 1, 2, 3...
  final String title;
  final String description;
  final String topicFocus; // Prompt instructions for Gemini
  final bool isCheckpoint; // If it's a castle/exam station

  const StationModel({
    required this.id,
    required this.languageId,
    required this.level,
    required this.order,
    required this.title,
    required this.description,
    required this.topicFocus,
    this.isCheckpoint = false,
  });
}
