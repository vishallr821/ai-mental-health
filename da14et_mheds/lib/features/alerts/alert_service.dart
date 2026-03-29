import 'package:flutter/material.dart';

import '../../core/risk/risk_engine.dart';

class AlertService {
  AlertService._();

  static void showInAppAlert(BuildContext context, RiskResult result) {
    final _AlertVisual visual = _visualForLevel(result.level);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          backgroundColor: visual.background,
          content: Row(
            children: <Widget>[
              Text(visual.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  visual.message,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
      );
  }

  static _AlertVisual _visualForLevel(String level) {
    switch (level) {
      case 'high':
        return const _AlertVisual(
          background: Color(0xFFD32F2F),
          emoji: '🚨',
          message: 'You may be experiencing stress — please seek support',
        );
      case 'moderate':
        return const _AlertVisual(
          background: Color(0xFFF57C00),
          emoji: '⚠️',
          message: 'Consider taking a break today',
        );
      default:
        return const _AlertVisual(
          background: Color(0xFF2E7D32),
          emoji: '✓',
          message: 'You\'re doing well today!',
        );
    }
  }
}

class _AlertVisual {
  const _AlertVisual({
    required this.background,
    required this.emoji,
    required this.message,
  });

  final Color background;
  final String emoji;
  final String message;
}
