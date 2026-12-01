import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

class TrainingRoundInfo {
  final int roundNumber;
  final String title;
  final String focus;

  const TrainingRoundInfo({
    required this.roundNumber,
    required this.title,
    required this.focus,
  });

  factory TrainingRoundInfo.fromJson(Map<String, dynamic> json) {
    return TrainingRoundInfo(
      roundNumber: (json['roundNumber'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? '',
      focus: json['focus']?.toString() ?? '',
    );
  }
}

class StationRoundsInfo {
  final String stationId;
  final String title;
  final int totalRounds;
  final List<TrainingRoundInfo> rounds;

  const StationRoundsInfo({
    required this.stationId,
    required this.title,
    required this.totalRounds,
    required this.rounds,
  });

  factory StationRoundsInfo.fromJson(Map<String, dynamic> json) {
    final rawRounds = (json['rounds'] as List?) ?? const [];
    final parsedRounds = rawRounds
        .whereType<Map<String, dynamic>>()
        .map(TrainingRoundInfo.fromJson)
        .toList();
    final total = (json['totalRounds'] as num?)?.toInt() ?? parsedRounds.length;
    return StationRoundsInfo(
      stationId: json['stationId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      totalRounds: total > 0 ? total : 3,
      rounds: parsedRounds,
    );
  }
}

class TrainingRoundsService {
  static final Map<String, Map<String, StationRoundsInfo>> _cache = {};

  static Future<void> loadLanguageRounds(String languageId) async {
    if (_cache.containsKey(languageId)) return;
    try {
      final path = 'assets/rounds/${languageId}_training_rounds.json';
      final jsonStr = await rootBundle.loadString(path);
      final decoded = jsonDecode(jsonStr);
      final List<dynamic> rawStations = decoded is Map<String, dynamic>
          ? (decoded['stations'] as List<dynamic>? ?? const [])
          : (decoded is List<dynamic> ? decoded : const []);

      final Map<String, StationRoundsInfo> map = {};
      for (final item in rawStations) {
        if (item is Map<String, dynamic>) {
          final info = StationRoundsInfo.fromJson(item);
          if (info.stationId.isNotEmpty) {
            map[info.stationId] = info;
          }
        }
      }
      _cache[languageId] = map;
    } catch (e) {
      debugPrint('Failed to load training rounds for $languageId: $e');
      _cache[languageId] = {};
    }
  }

  static int getTotalRounds(String languageId, String stationId) {
    final station = _cache[languageId]?[stationId];
    if (station == null || station.totalRounds <= 0) return 3;
    return station.totalRounds;
  }

  static TrainingRoundInfo? getRoundInfo(
    String languageId,
    String stationId,
    int roundNumber,
  ) {
    final station = _cache[languageId]?[stationId];
    if (station == null || station.rounds.isEmpty) return null;
    for (final r in station.rounds) {
      if (r.roundNumber == roundNumber) return r;
    }
    final idx = (roundNumber - 1).clamp(0, station.rounds.length - 1);
    return station.rounds[idx];
  }
}
