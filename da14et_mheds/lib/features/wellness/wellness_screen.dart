import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/data/wellness_data.dart';
import '../mood/models/daily_log_model.dart';
import 'wellness_provider.dart';

class WellnessSuggestionsScreen extends StatefulWidget {
  const WellnessSuggestionsScreen({super.key});

  @override
  State<WellnessSuggestionsScreen> createState() =>
      _WellnessSuggestionsScreenState();
}

class _WellnessSuggestionsScreenState extends State<WellnessSuggestionsScreen> {
  String _activeFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WellnessProvider>().loadSuggestionsForToday();
    });
  }

  @override
  Widget build(BuildContext context) {
    final String todayDate = DateFormat('EEEE, MMM d, y').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Wellness Plan'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(22),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              todayDate,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
      body: Consumer<WellnessProvider>(
        builder: (
          BuildContext context,
          WellnessProvider provider,
          Widget? child,
        ) {
          if (provider.isLoading && provider.todaySuggestions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final DailyLog? log = provider.todayLog;
          final List<WellnessSuggestion> filtered = _filterSuggestions(
            provider.todaySuggestions,
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              _RiskCompactCard(log: log),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _chip('all', 'All'),
                  _chip('sleep', 'Sleep'),
                  _chip('mood', 'Mood'),
                  _chip('social', 'Social'),
                  _chip('screen', 'Screen Time'),
                ],
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No suggestions available for this filter today.'),
                  ),
                )
              else
                for (final WellnessSuggestion suggestion in filtered)
                  SuggestionCard(
                    suggestion: suggestion,
                    onToggle: () => provider.markComplete(suggestion.id),
                  ),
            ],
          );
        },
      ),
    );
  }

  ChoiceChip _chip(String key, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _activeFilter == key,
      onSelected: (_) {
        setState(() {
          _activeFilter = key;
        });
      },
    );
  }

  List<WellnessSuggestion> _filterSuggestions(List<WellnessSuggestion> source) {
    if (_activeFilter == 'all') {
      return source;
    }
    return source
        .where((WellnessSuggestion suggestion) => suggestion.category == _activeFilter)
        .toList();
  }
}

class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    super.key,
    required this.suggestion,
    required this.onToggle,
  });

  final WellnessSuggestion suggestion;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final bool done = suggestion.isCompleted;

    return Card(
      color: done ? Theme.of(context).colorScheme.surfaceContainerHighest : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done
                    ? const Color(0xFF4CAF50).withAlpha(40)
                    : Theme.of(context).colorScheme.primary.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: Text(
                suggestion.iconEmoji,
                style: const TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    suggestion.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          decoration: done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    suggestion.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.color
                              ?.withAlpha(190),
                          decoration: done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: Theme.of(context).colorScheme.primary.withAlpha(24),
                        ),
                        child: Text('${suggestion.durationMinutes} min'),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        suggestion.difficultyLevel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onToggle,
              icon: Icon(
                done ? Icons.check_circle_rounded : Icons.check_circle_outline,
                color: done ? const Color(0xFF4CAF50) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskCompactCard extends StatelessWidget {
  const _RiskCompactCard({required this.log});

  final DailyLog? log;

  @override
  Widget build(BuildContext context) {
    final String level = (log?.riskLevel ?? 'low').toLowerCase();
    final Color color = log?.riskLevelColor ?? const Color(0xFF4CAF50);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Container(
              width: 10,
              height: 42,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Today\'s risk: ${_capitalize(level)} • Score ${log?.riskScore ?? 0}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}
