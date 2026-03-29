import 'package:flutter/foundation.dart';

import '../../core/database/database_helper.dart';
import 'models/daily_log_model.dart';

class MoodProvider extends ChangeNotifier {
  MoodProvider() {
    loadTodayLog();
  }

  DailyLog? _todayLog;
  String? _selectedMood;
  bool _isLoading = false;
  List<DailyLog> _last7Days = <DailyLog>[];
  int _checkinStreak = 0;
  double _averageSleep7Days = 0;
  String _dominantMood7Days = 'N/A';

  DailyLog? get todayLog => _todayLog;
  String? get selectedMood => _selectedMood;
  bool get isLoading => _isLoading;
  List<DailyLog> get last7Days => List<DailyLog>.unmodifiable(_last7Days);
  int get checkinStreak => _checkinStreak;
  double get averageSleep7Days => _averageSleep7Days;
  String get dominantMood7Days => _dominantMood7Days;

  void setSelectedMood(String? value) {
    _selectedMood = value;
    notifyListeners();
  }

  Future<void> loadTodayLog() async {
    _isLoading = true;
    notifyListeners();

    try {
      _todayLog = await DatabaseHelper.instance.getTodayDailyLog();
      _selectedMood = _todayLog?.mood;
      _last7Days = await DatabaseHelper.instance.getLastDailyLogs(days: 7);
      _checkinStreak = await DatabaseHelper.instance.getCheckinStreak();
      _averageSleep7Days =
          await DatabaseHelper.instance.getAverageSleepLast7Days();
      _dominantMood7Days =
          await DatabaseHelper.instance.getDominantMoodLast7Days();
    } catch (_) {
      _todayLog = null;
      _last7Days = <DailyLog>[];
      _checkinStreak = 0;
      _averageSleep7Days = 0;
      _dominantMood7Days = 'N/A';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveMood(String mood, String? notes) async {
    _isLoading = true;
    notifyListeners();

    try {
      await DatabaseHelper.instance.upsertTodayMoodLog(
        mood: mood,
        notes: (notes ?? '').trim(),
      );

      _todayLog = await DatabaseHelper.instance.getTodayDailyLog();
      _selectedMood = _todayLog?.mood;
      _last7Days = await DatabaseHelper.instance.getLastDailyLogs(days: 7);
      _checkinStreak = await DatabaseHelper.instance.getCheckinStreak();
      _averageSleep7Days =
          await DatabaseHelper.instance.getAverageSleepLast7Days();
      _dominantMood7Days =
          await DatabaseHelper.instance.getDominantMoodLast7Days();
    } catch (_) {
      // Keep previous state when save fails.
    }

    _isLoading = false;
    notifyListeners();
  }
}
