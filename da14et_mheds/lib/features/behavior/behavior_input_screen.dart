import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/database/database_helper.dart';
import '../../core/risk/risk_engine.dart';
import '../mood/mood_provider.dart';
import '../profile/profile_provider.dart';
import 'behavior_provider.dart';

class BehaviorInputScreen extends StatefulWidget {
  const BehaviorInputScreen({super.key});

  @override
  State<BehaviorInputScreen> createState() => _BehaviorInputScreenState();
}

class _BehaviorInputScreenState extends State<BehaviorInputScreen> {
  bool _isAnalyzing = false;

  static const List<_SocialOption> _socialOptions = <_SocialOption>[
    _SocialOption(label: 'None', value: 0),
    _SocialOption(label: 'Very Low', value: 2),
    _SocialOption(label: 'Low', value: 4),
    _SocialOption(label: 'Moderate', value: 7),
    _SocialOption(label: 'High', value: 10),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ProfileProvider profileProvider = context.read<ProfileProvider>();
      context
          .read<BehaviorProvider>()
          .resetForNewEntry(profileProvider.currentUser);
    });
  }

  Future<void> _analyze(BehaviorProvider behaviorProvider) async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final MoodProvider moodProvider = context.read<MoodProvider>();
      final String mood =
          moodProvider.todayLog?.mood ?? moodProvider.selectedMood ?? 'neutral';

      final int consecutiveNegativeDays =
          await DatabaseHelper.instance.getConsecutiveNegativeDays();

      final RiskResult result = RiskEngine.calculate(
        mood: mood,
        sleepHours: behaviorProvider.sleepHours,
        screenTimeHours: behaviorProvider.screenTimeHours,
        socialLevel: behaviorProvider.socialLevel,
        consecutiveNegativeDays: consecutiveNegativeDays,
      );

      await DatabaseHelper.instance.updateTodayBehaviorAndRisk(
        sleepHours: behaviorProvider.sleepHours,
        screenTimeHours: behaviorProvider.screenTimeHours,
        socialLevel: behaviorProvider.socialLevel,
        riskScore: result.score,
        riskLevel: result.level,
      );

      await moodProvider.loadTodayLog();

      if (mounted) {
        context.go('/risk', extra: result);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to analyze now. Please try again.')),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BehaviorProvider>(
      builder: (
        BuildContext context,
        BehaviorProvider behaviorProvider,
        Widget? child,
      ) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Today\'s Activity'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(22),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Step 2 of 2',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _buildSleepCard(context, behaviorProvider),
                const SizedBox(height: 12),
                _buildScreenTimeCard(context, behaviorProvider),
                const SizedBox(height: 12),
                _buildSocialCard(context, behaviorProvider),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _isAnalyzing ? null : () => _analyze(behaviorProvider),
                  child: Text(
                    _isAnalyzing ? 'Analyzing...' : 'Analyze My Wellbeing →',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSleepCard(BuildContext context, BehaviorProvider provider) {
    final double value = provider.sleepHours;
    final Color color = _sleepColor(value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'How long did you sleep last night?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              '${value.toStringAsFixed(1)} hours',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Slider(
              value: value,
              min: 0,
              max: 12,
              divisions: 24,
              label: value.toStringAsFixed(1),
              onChanged: provider.updateSleep,
            ),
            Text(
              _sleepContextLabel(value),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScreenTimeCard(BuildContext context, BehaviorProvider provider) {
    final double value = provider.screenTimeHours;
    final Color color = _screenColor(value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Total screen time today?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              '${value.toStringAsFixed(1)} hours',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Slider(
              value: value,
              min: 0,
              max: 16,
              divisions: 32,
              label: value.toStringAsFixed(1),
              onChanged: provider.updateScreenTime,
            ),
            Text(
              _screenContextLabel(value),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialCard(BuildContext context, BehaviorProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'How much did you interact with others?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _socialOptions.map(( _SocialOption option) {
                final bool selected = provider.socialLevel == option.value;
                return ChoiceChip(
                  label: Text(option.label),
                  selected: selected,
                  onSelected: (_) => provider.updateSocial(option.value),
                  selectedColor: Theme.of(context).colorScheme.primary,
                  labelStyle: TextStyle(
                    color: selected
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Color _sleepColor(double value) {
    if (value < 6) {
      return const Color(0xFFF44336);
    }
    if (value < 7) {
      return const Color(0xFFFF9800);
    }
    if (value <= 9) {
      return const Color(0xFF4CAF50);
    }
    return const Color(0xFF2196F3);
  }

  String _sleepContextLabel(double value) {
    if (value < 6) {
      return 'Sleep deprived';
    }
    if (value < 7) {
      return 'Slightly low';
    }
    if (value <= 9) {
      return 'Good sleep!';
    }
    return 'Oversleeping';
  }

  Color _screenColor(double value) {
    if (value <= 4) {
      return const Color(0xFF4CAF50);
    }
    if (value <= 8) {
      return const Color(0xFFFFC107);
    }
    return const Color(0xFFF44336);
  }

  String _screenContextLabel(double value) {
    if (value <= 4) {
      return 'Balanced use';
    }
    if (value <= 8) {
      return 'Moderate usage';
    }
    return 'High screen exposure';
  }
}

class _SocialOption {
  const _SocialOption({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;
}
