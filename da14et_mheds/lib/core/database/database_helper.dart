import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/wellness_data.dart';
import '../../features/mood/models/daily_log_model.dart';
import '../../features/profile/models/user_model.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'da14et_mheds.db';
  static const int _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY,
        name TEXT,
        age INTEGER,
        sleep_hours_default REAL,
        work_study_type TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_logs (
        id INTEGER PRIMARY KEY,
        date TEXT UNIQUE,
        mood TEXT,
        sleep_hours REAL,
        screen_time_hours REAL,
        social_level INTEGER,
        risk_score INTEGER,
        risk_level TEXT,
        notes TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE wellness_suggestions (
        id INTEGER PRIMARY KEY,
        log_id INTEGER,
        suggestion TEXT,
        category TEXT,
        is_completed INTEGER DEFAULT 0,
        FOREIGN KEY (log_id) REFERENCES daily_logs (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<int> insert(
    String table,
    Map<String, Object?> values,
  ) async {
    final Database db = await database;
    return db.insert(table, values, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, Object?>>> queryAllRows(String table) async {
    final Database db = await database;
    return db.query(table);
  }

  Future<int> update(
    String table,
    Map<String, Object?> values,
    String whereClause,
    List<Object?> whereArgs,
  ) async {
    final Database db = await database;
    return db.update(
      table,
      values,
      where: whereClause,
      whereArgs: whereArgs,
    );
  }

  Future<int> delete(
    String table,
    String whereClause,
    List<Object?> whereArgs,
  ) async {
    final Database db = await database;
    return db.delete(
      table,
      where: whereClause,
      whereArgs: whereArgs,
    );
  }

  Future<UserModel?> getUser() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'users',
      orderBy: 'id DESC',
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return UserModel.fromMap(rows.first);
  }

  Future<int> upsertUser(UserModel user) async {
    final Database db = await database;

    if (user.id == null) {
      return db.insert(
        'users',
        user.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await db.update(
      'users',
      user.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: <Object?>[user.id],
    );
    return user.id!;
  }

  Future<void> clearAllData() async {
    final Database db = await database;
    await db.transaction((Transaction txn) async {
      await txn.delete('wellness_suggestions');
      await txn.delete('daily_logs');
      await txn.delete('users');
    });
  }

  Future<DailyLog?> getTodayDailyLog() async {
    final String today = _dateOnly(DateTime.now());
    return getDailyLogByDate(today);
  }

  Future<DailyLog?> getDailyLogByDate(String date) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'daily_logs',
      where: 'date = ?',
      whereArgs: <Object?>[date],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return DailyLog.fromMap(rows.first);
  }

  Future<int> upsertTodayMoodLog({
    required String mood,
    required String notes,
  }) async {
    final Database db = await database;
    final String today = _dateOnly(DateTime.now());
    final DailyLog? existing = await getDailyLogByDate(today);

    if (existing == null) {
      final DailyLog log = DailyLog(
        date: today,
        mood: mood,
        notes: notes,
        createdAt: DateTime.now().toIso8601String(),
      );
      return db.insert(
        'daily_logs',
        log.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    final DailyLog updated = existing.copyWith(
      mood: mood,
      notes: notes,
    );

    await db.update(
      'daily_logs',
      updated.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
    return existing.id ?? 0;
  }

  Future<List<DailyLog>> getLastDailyLogs({int days = 7}) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'daily_logs',
      orderBy: 'date DESC',
      limit: days,
    );
    return rows.map(DailyLog.fromMap).toList();
  }

  Future<int> getConsecutiveNegativeDays({int maxDaysToCheck = 30}) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'daily_logs',
      columns: <String>['mood'],
      orderBy: 'date DESC',
      limit: maxDaysToCheck,
    );

    int streak = 0;
    for (final Map<String, Object?> row in rows) {
      final String mood = ((row['mood'] as String?) ?? '').toLowerCase();
      if (mood == 'sad' || mood == 'stressed') {
        streak += 1;
      } else {
        break;
      }
    }
    return streak;
  }

  Future<void> updateTodayBehaviorAndRisk({
    required double sleepHours,
    required double screenTimeHours,
    required int socialLevel,
    required int riskScore,
    required String riskLevel,
  }) async {
    final Database db = await database;
    final String today = _dateOnly(DateTime.now());
    final DailyLog? existing = await getDailyLogByDate(today);

    if (existing == null) {
      final DailyLog log = DailyLog(
        date: today,
        mood: 'neutral',
        sleepHours: sleepHours,
        screenTimeHours: screenTimeHours,
        socialLevel: socialLevel,
        riskScore: riskScore,
        riskLevel: riskLevel,
        createdAt: DateTime.now().toIso8601String(),
      );
      await db.insert(
        'daily_logs',
        log.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return;
    }

    final DailyLog updated = existing.copyWith(
      sleepHours: sleepHours,
      screenTimeHours: screenTimeHours,
      socialLevel: socialLevel,
      riskScore: riskScore,
      riskLevel: riskLevel,
    );

    await db.update(
      'daily_logs',
      updated.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
  }

  Future<int> getCheckinStreak({int maxDays = 365}) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'daily_logs',
      columns: <String>['date'],
      orderBy: 'date DESC',
      limit: maxDays,
    );

    if (rows.isEmpty) {
      return 0;
    }

    final Set<String> dates = rows
        .map((Map<String, Object?> row) => (row['date'] as String?) ?? '')
        .where((String value) => value.isNotEmpty)
        .toSet();

    int streak = 0;
    DateTime cursor = DateTime.now();

    while (streak < maxDays) {
      final String day = _dateOnly(cursor);
      if (!dates.contains(day)) {
        break;
      }
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  Future<double> getAverageSleepLast7Days() async {
    final List<DailyLog> logs = await getLastDailyLogs(days: 7);
    final List<double> sleeps = logs
        .map((DailyLog log) => log.sleepHours)
        .whereType<double>()
        .toList();

    if (sleeps.isEmpty) {
      return 0;
    }

    final double total = sleeps.reduce((double a, double b) => a + b);
    return total / sleeps.length;
  }

  Future<void> upsertWellnessSuggestionsForToday({
    required int logId,
    required List<WellnessSuggestion> suggestions,
  }) async {
    final Database db = await database;

    for (final WellnessSuggestion suggestion in suggestions) {
      final List<Map<String, Object?>> existing = await db.query(
        'wellness_suggestions',
        where: 'log_id = ? AND suggestion = ?',
        whereArgs: <Object?>[logId, suggestion.id],
        limit: 1,
      );

      if (existing.isEmpty) {
        await db.insert(
          'wellness_suggestions',
          <String, Object?>{
            'log_id': logId,
            'suggestion': suggestion.id,
            'category': suggestion.category,
            'is_completed': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
  }

  Future<Map<String, bool>> getWellnessCompletionByLogId(int logId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'wellness_suggestions',
      columns: <String>['suggestion', 'is_completed'],
      where: 'log_id = ?',
      whereArgs: <Object?>[logId],
    );

    final Map<String, bool> output = <String, bool>{};
    for (final Map<String, Object?> row in rows) {
      final String suggestionId = (row['suggestion'] as String?) ?? '';
      if (suggestionId.isEmpty) {
        continue;
      }
      output[suggestionId] = ((row['is_completed'] as int?) ?? 0) == 1;
    }
    return output;
  }

  Future<void> markWellnessSuggestionComplete({
    required int logId,
    required String suggestionId,
    required bool isCompleted,
  }) async {
    final Database db = await database;
    await db.update(
      'wellness_suggestions',
      <String, Object?>{'is_completed': isCompleted ? 1 : 0},
      where: 'log_id = ? AND suggestion = ?',
      whereArgs: <Object?>[logId, suggestionId],
    );
  }

  Future<List<DailyLog>> getLast7DaysLogs() async {
    return getLastDailyLogs(days: 7);
  }

  Future<List<DailyLog>> getLast30DaysLogs() async {
    return getLastDailyLogs(days: 30);
  }

  Future<List<DailyLog>> getAllLogs() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      'daily_logs',
      orderBy: 'date ASC',
    );
    return rows.map(DailyLog.fromMap).toList();
  }

  double getAverageSleep(List<DailyLog> logs) {
    final List<double> values = logs
        .map((DailyLog log) => log.sleepHours)
        .whereType<double>()
        .toList();
    if (values.isEmpty) {
      return 0;
    }
    final double total = values.reduce((double a, double b) => a + b);
    return total / values.length;
  }

  String getDominantMood(List<DailyLog> logs) {
    if (logs.isEmpty) {
      return 'N/A';
    }
    final Map<String, int> counts = <String, int>{};
    for (final DailyLog log in logs) {
      final String mood = log.mood.toLowerCase();
      counts[mood] = (counts[mood] ?? 0) + 1;
    }

    String dominant = 'N/A';
    int max = -1;
    counts.forEach((String key, int value) {
      if (value > max) {
        dominant = key;
        max = value;
      }
    });
    return dominant;
  }

  Future<int> getCompletedWellnessCountForLogs(List<int> logIds) async {
    if (logIds.isEmpty) {
      return 0;
    }
    final Database db = await database;
    final String placeholders = List<String>.filled(logIds.length, '?').join(',');
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM wellness_suggestions '
      'WHERE is_completed = 1 AND log_id IN ($placeholders)',
      logIds,
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }

  Future<List<String>> getTopCompletedActivities(List<int> logIds) async {
    if (logIds.isEmpty) {
      return <String>[];
    }
    final Database db = await database;
    final String placeholders = List<String>.filled(logIds.length, '?').join(',');
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT suggestion, COUNT(*) AS cnt FROM wellness_suggestions '
      'WHERE is_completed = 1 AND log_id IN ($placeholders) '
      'GROUP BY suggestion ORDER BY cnt DESC LIMIT 3',
      logIds,
    );

    return rows
        .map((Map<String, Object?> row) => (row['suggestion'] as String?) ?? '')
        .where((String id) => id.isNotEmpty)
        .toList();
  }

  Future<String> getDominantMoodLast7Days() async {
    final List<DailyLog> logs = await getLastDailyLogs(days: 7);
    if (logs.isEmpty) {
      return 'N/A';
    }

    final Map<String, int> counts = <String, int>{};
    for (final DailyLog log in logs) {
      final String mood = log.mood.toLowerCase();
      counts[mood] = (counts[mood] ?? 0) + 1;
    }

    String topMood = 'N/A';
    int maxCount = -1;
    counts.forEach((String mood, int count) {
      if (count > maxCount) {
        topMood = mood;
        maxCount = count;
      }
    });

    return topMood;
  }

  String _dateOnly(DateTime dateTime) {
    final String year = dateTime.year.toString().padLeft(4, '0');
    final String month = dateTime.month.toString().padLeft(2, '0');
    final String day = dateTime.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
