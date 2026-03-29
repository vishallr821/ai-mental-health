import 'package:flutter/material.dart';

class RiskResult {
  const RiskResult({
    required this.score,
    required this.level,
    required this.levelLabel,
    required this.levelColor,
    required this.alertMessage,
    required this.suggestions,
    required this.contributions,
  });

  final int score;
  final String level;
  final String levelLabel;
  final Color levelColor;
  final String alertMessage;
  final List<String> suggestions;
  final Map<String, int> contributions;

  static RiskResult fromScore(
    int score, {
    List<String>? suggestions,
    Map<String, int>? contributions,
  }) {
    if (score <= 30) {
      return RiskResult(
        score: score,
        level: 'low',
        levelLabel: 'Low Risk',
        levelColor: const Color(0xFF4CAF50),
        alertMessage: 'You are doing well today. Keep maintaining healthy routines.',
        suggestions: suggestions ?? const <String>[],
        contributions: contributions ?? const <String, int>{},
      );
    }

    if (score <= 60) {
      return RiskResult(
        score: score,
        level: 'moderate',
        levelLabel: 'Moderate Risk',
        levelColor: const Color(0xFFFF9800),
        alertMessage: 'Some signs need attention. A few adjustments can help stabilize your wellbeing.',
        suggestions: suggestions ?? const <String>[],
        contributions: contributions ?? const <String, int>{},
      );
    }

    return RiskResult(
      score: score,
      level: 'high',
      levelLabel: 'High Risk',
      levelColor: const Color(0xFFF44336),
      alertMessage: 'Your current pattern suggests elevated risk. Take supportive action and reach out if needed.',
      suggestions: suggestions ?? const <String>[],
      contributions: contributions ?? const <String, int>{},
    );
  }
}

class RiskEngine {
  RiskEngine._();

  static RiskResult calculate({
    required String mood,
    required double sleepHours,
    required double screenTimeHours,
    required int socialLevel,
    required int consecutiveNegativeDays,
  }) {
    int score = 0;
    final Map<String, int> contributions = <String, int>{
      'Sleep': 0,
      'Mood': 0,
      'Social': 0,
      'Screen Time': 0,
    };
    final List<_Factor> factors = <_Factor>[];

    int sleepPoints = 0;
    if (sleepHours < 6) {
      sleepPoints += 30;
    } else if (sleepHours >= 6 && sleepHours < 7) {
      sleepPoints += 15;
    } else if (sleepHours > 9) {
      sleepPoints += 5;
    }
    score += sleepPoints;
    contributions['Sleep'] = sleepPoints;
    factors.add(_Factor(
      points: sleepPoints,
      suggestion: sleepHours < 6
          ? 'Aim for at least 7 hours of sleep tonight. Try a fixed bedtime and reduced screen exposure before bed.'
          : sleepHours > 9
              ? 'Oversleeping can reduce daytime energy. Keep a regular wake-up time and include light activity.'
              : 'Your sleep is close to optimal. Keep your current sleep routine consistent.',
    ));

    int moodPoints = 0;
    switch (mood.toLowerCase()) {
      case 'sad':
        moodPoints += 30;
        break;
      case 'stressed':
        moodPoints += 25;
        break;
      case 'neutral':
        moodPoints += 10;
        break;
      case 'happy':
        moodPoints += 0;
        break;
      default:
        moodPoints += 10;
        break;
    }
    score += moodPoints;
    contributions['Mood'] = moodPoints;
    factors.add(_Factor(
      points: moodPoints,
      suggestion: mood.toLowerCase() == 'sad' || mood.toLowerCase() == 'stressed'
          ? 'Take a short grounding break, and share how you feel with someone you trust.'
          : 'Maintain today\'s mood by planning one enjoyable, low-pressure activity.',
    ));

    int streakPoints = 0;
    if (consecutiveNegativeDays >= 3) {
      streakPoints += 20;
    }
    if (consecutiveNegativeDays >= 5) {
      streakPoints += 30;
    }
    score += streakPoints;
    factors.add(_Factor(
      points: streakPoints,
      suggestion: 'You have multiple negative days in a row. Prioritize recovery and consider reaching out for support.',
    ));

    int screenPoints = 0;
    if (screenTimeHours > 8) {
      screenPoints += 10;
    }
    if (screenTimeHours > 12) {
      screenPoints += 20;
    }
    score += screenPoints;
    contributions['Screen Time'] = screenPoints;
    factors.add(_Factor(
      points: screenPoints,
      suggestion: screenTimeHours > 8
          ? 'Add two short offline breaks and avoid prolonged late-night screen use.'
          : 'Keep balancing online and offline time to protect attention and mood.',
    ));

    int socialPoints = 0;
    if (socialLevel <= 2) {
      socialPoints += 15;
    }
    if (socialLevel <= 0) {
      socialPoints += 20;
    }
    score += socialPoints;
    contributions['Social'] = socialPoints;
    factors.add(_Factor(
      points: socialPoints,
      suggestion: socialLevel <= 2
          ? 'Try one meaningful interaction today, even a brief check-in message.'
          : 'Continue regular social connection; it supports emotional resilience.',
    ));

    factors.sort((_Factor a, _Factor b) => b.points.compareTo(a.points));

    final List<String> suggestions = factors
      .where((_Factor factor) => factor.points > 0)
      .map((_Factor factor) => factor.suggestion)
        .toSet()
        .toList();

    const List<String> fallback = <String>[
      'Hydrate and take a short walk to reset your energy.',
      'Practice 5 minutes of mindful breathing.',
      'Keep a stable sleep and wake schedule this week.',
      'Limit doom-scrolling, especially at night.',
      'If distress persists, speak with a trusted person or professional.',
    ];

    for (final String item in fallback) {
      if (suggestions.length >= 5) {
        break;
      }
      if (!suggestions.contains(item)) {
        suggestions.add(item);
      }
    }

    return RiskResult.fromScore(
      score,
      suggestions: suggestions.take(5).toList(),
      contributions: contributions,
    );
  }
}

class _Factor {
  const _Factor({
    required this.points,
    required this.suggestion,
  });

  final int points;
  final String suggestion;
}
