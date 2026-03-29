import 'package:flutter/foundation.dart';

import '../../core/data/wellness_data.dart';
import '../../core/database/database_helper.dart';
import '../mood/models/daily_log_model.dart';

class WellnessProvider extends ChangeNotifier {
  List<WellnessSuggestion> _todaySuggestions = <WellnessSuggestion>[];
  List<WellnessSuggestion> _allSuggestions = WellnessData.allSuggestions;
  bool _isLoading = false;
  DailyLog? _todayLog;

  List<WellnessSuggestion> get todaySuggestions =>
      List<WellnessSuggestion>.unmodifiable(_todaySuggestions);
  List<WellnessSuggestion> get allSuggestions =>
      List<WellnessSuggestion>.unmodifiable(_allSuggestions);
  bool get isLoading => _isLoading;
  DailyLog? get todayLog => _todayLog;

  int get completedCount =>
      _todaySuggestions.where((WellnessSuggestion s) => s.isCompleted).length;

  Future<void> loadSuggestionsForToday() async {
    _isLoading = true;
    notifyListeners();

    try {
      _todayLog = await DatabaseHelper.instance.getTodayDailyLog();
      if (_todayLog == null || _todayLog!.id == null) {
        _todaySuggestions = <WellnessSuggestion>[];
        _isLoading = false;
        notifyListeners();
        return;
      }

      final List<WellnessSuggestion> selected =
          _buildPersonalizedSuggestions(_todayLog!);

      await DatabaseHelper.instance.upsertWellnessSuggestionsForToday(
        logId: _todayLog!.id!,
        suggestions: selected,
      );

      final Map<String, bool> completionMap =
          await DatabaseHelper.instance.getWellnessCompletionByLogId(
        _todayLog!.id!,
      );

      _todaySuggestions = selected
          .map((WellnessSuggestion suggestion) => suggestion.copyWith(
                isCompleted: completionMap[suggestion.id] ?? false,
              ))
          .toList();

      _allSuggestions = WellnessData.allSuggestions
          .map((WellnessSuggestion suggestion) => suggestion.copyWith(
                isCompleted: completionMap[suggestion.id] ?? false,
              ))
          .toList();
    } catch (_) {
      _todaySuggestions = <WellnessSuggestion>[];
      _allSuggestions = WellnessData.allSuggestions;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> markComplete(String suggestionId) async {
    if (_todayLog == null || _todayLog!.id == null) {
      return;
    }

    final int index = _todaySuggestions.indexWhere(
      (WellnessSuggestion s) => s.id == suggestionId,
    );
    if (index == -1) {
      return;
    }

    final bool nextValue = !_todaySuggestions[index].isCompleted;

    try {
      await DatabaseHelper.instance.markWellnessSuggestionComplete(
        logId: _todayLog!.id!,
        suggestionId: suggestionId,
        isCompleted: nextValue,
      );
    } catch (_) {
      return;
    }

    _todaySuggestions[index] =
        _todaySuggestions[index].copyWith(isCompleted: nextValue);

    final int libraryIndex = _allSuggestions.indexWhere(
      (WellnessSuggestion s) => s.id == suggestionId,
    );
    if (libraryIndex != -1) {
      _allSuggestions[libraryIndex] =
          _allSuggestions[libraryIndex].copyWith(isCompleted: nextValue);
    }

    notifyListeners();
  }

  List<WellnessSuggestion> _buildPersonalizedSuggestions(DailyLog log) {
    final Map<String, int> categoryScores = <String, int>{
      'sleep': _sleepRisk(log.sleepHours ?? 0),
      'mood': _moodRisk(log.mood),
      'social': _socialRisk(log.socialLevel ?? 0),
      'screen': _screenRisk(log.screenTimeHours ?? 0),
    };

    final List<MapEntry<String, int>> sorted = categoryScores.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) =>
          b.value.compareTo(a.value));

    final List<String> topCategories = sorted
        .take(3)
        .map((MapEntry<String, int> item) => item.key)
        .toList();

    final int daySeed = DateTime.now().year * 1000 + DateTime.now().day;
    final List<WellnessSuggestion> output = <WellnessSuggestion>[];
    final Set<String> used = <String>{};

    for (int i = 0; i < topCategories.length; i++) {
      final String category = topCategories[i];
      final List<WellnessSuggestion> pool =
          WellnessData.suggestionsByCategory[category] ?? <WellnessSuggestion>[];
      if (pool.isEmpty) {
        continue;
      }
      final WellnessSuggestion selected = pool[(daySeed + i) % pool.length];
      if (used.add(selected.id)) {
        output.add(selected);
      }
    }

    final List<WellnessSuggestion> generalPool =
        WellnessData.suggestionsByCategory['general'] ?? <WellnessSuggestion>[];
    if (generalPool.isNotEmpty) {
      final WellnessSuggestion general = generalPool[daySeed % generalPool.length];
      if (used.add(general.id)) {
        output.add(general);
      }
    }

    while (output.length < 4) {
      final WellnessSuggestion fallback =
          WellnessData.allSuggestions[(daySeed + output.length) % WellnessData.allSuggestions.length];
      if (used.add(fallback.id)) {
        output.add(fallback);
      }
    }

    return output.take(4).toList();
  }

  int _sleepRisk(double sleepHours) {
    if (sleepHours < 6) {
      return 30;
    }
    if (sleepHours < 7) {
      return 15;
    }
    if (sleepHours > 9) {
      return 5;
    }
    return 0;
  }

  int _moodRisk(String mood) {
    switch (mood.toLowerCase()) {
      case 'sad':
        return 30;
      case 'stressed':
        return 25;
      case 'neutral':
        return 10;
      case 'happy':
      default:
        return 0;
    }
  }

  int _socialRisk(int socialLevel) {
    int score = 0;
    if (socialLevel <= 2) {
      score += 15;
    }
    if (socialLevel <= 0) {
      score += 20;
    }
    return score;
  }

  int _screenRisk(double screenHours) {
    int score = 0;
    if (screenHours > 8) {
      score += 10;
    }
    if (screenHours > 12) {
      score += 20;
    }
    return score;
  }
}
