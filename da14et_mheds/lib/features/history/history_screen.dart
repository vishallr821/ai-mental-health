import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/database/database_helper.dart';
import '../mood/models/daily_log_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  static const List<String> _tabs = <String>['week', 'month', 'all'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Tracking'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const <Tab>[
            Tab(text: 'Week'),
            Tab(text: 'Month'),
            Tab(text: 'All Time'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((String period) {
          return _HistoryTabContent(period: period);
        }).toList(),
      ),
    );
  }
}

class _HistoryTabContent extends StatelessWidget {
  const _HistoryTabContent({required this.period});

  final String period;

  Future<List<DailyLog>> _load() {
    if (period == 'week') {
      return DatabaseHelper.instance.getLast7DaysLogs();
    }
    if (period == 'month') {
      return DatabaseHelper.instance.getLast30DaysLogs();
    }
    return DatabaseHelper.instance.getAllLogs();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DailyLog>>(
      future: _load(),
      builder: (
        BuildContext context,
        AsyncSnapshot<List<DailyLog>> snapshot,
      ) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<DailyLog> logs = snapshot.data ?? <DailyLog>[];
        if (logs.isEmpty) {
          return const _EmptyPlaceholder();
        }

        final double avgSleep = DatabaseHelper.instance.getAverageSleep(logs);
        final String dominantMood = DatabaseHelper.instance.getDominantMood(logs);

        return FutureBuilder<int>(
          future: DatabaseHelper.instance.getCheckinStreak(),
          builder: (BuildContext context, AsyncSnapshot<int> streakSnapshot) {
            final int streak = streakSnapshot.data ?? 0;
            final double lowRiskPercent = _lowRiskPercent(logs);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _ChartCard(
                  title: 'Mood over time',
                  child: SizedBox(
                    height: 200,
                    child: _MoodLineChart(logs: logs),
                  ),
                ),
                _ChartCard(
                  title: 'Sleep patterns',
                  child: SizedBox(
                    height: 220,
                    child: _SleepBarChart(logs: logs),
                  ),
                ),
                _ChartCard(
                  title: 'Risk timeline',
                  child: _RiskTimeline(logs: logs.take(14).toList()),
                ),
                _SummaryGrid(
                  avgSleep: avgSleep,
                  dominantMood: dominantMood,
                  streak: streak,
                  lowRiskPercent: lowRiskPercent,
                ),
              ],
            );
          },
        );
      },
    );
  }

  double _lowRiskPercent(List<DailyLog> logs) {
    if (logs.isEmpty) {
      return 0;
    }
    final int lowCount = logs
        .where((DailyLog log) => (log.riskLevel ?? '').toLowerCase() == 'low')
        .length;
    return (lowCount / logs.length) * 100;
  }
}

class _MoodLineChart extends StatelessWidget {
  const _MoodLineChart({required this.logs});

  final List<DailyLog> logs;

  @override
  Widget build(BuildContext context) {
    final List<FlSpot> spots = <FlSpot>[];
    for (int i = 0; i < logs.length; i++) {
      spots.add(FlSpot(i.toDouble(), _moodScore(logs[i].mood).toDouble()));
    }

    return LineChart(
      LineChartData(
        minY: 1,
        maxY: 4,
        lineBarsData: <LineChartBarData>[
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (FlSpot spot, double percent, LineChartBarData bar,
                  int index) {
                final DailyLog log = logs[index];
                return FlDotCirclePainter(
                  radius: 4,
                  color: log.moodColor,
                  strokeWidth: 1,
                  strokeColor: Colors.white,
                );
              },
            ),
          ),
        ],
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                return Text(value.toInt().toString());
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: logs.length > 14 ? 4 : 1,
              getTitlesWidget: (double value, TitleMeta meta) {
                final int index = value.toInt();
                if (index < 0 || index >= logs.length) {
                  return const SizedBox.shrink();
                }
                final String date = logs[index].date;
                return Text(
                  date.length >= 10 ? date.substring(5) : date,
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
      ),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
    );
  }

  int _moodScore(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return 4;
      case 'neutral':
        return 3;
      case 'stressed':
        return 2;
      case 'sad':
        return 1;
      default:
        return 3;
    }
  }
}

class _SleepBarChart extends StatelessWidget {
  const _SleepBarChart({required this.logs});

  final List<DailyLog> logs;

  @override
  Widget build(BuildContext context) {
    final List<BarChartGroupData> groups = <BarChartGroupData>[];

    for (int i = 0; i < logs.length; i++) {
      final double hours = logs[i].sleepHours ?? 0;
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: hours,
              width: 12,
              color: _barColor(hours),
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        maxY: 12,
        barGroups: groups,
        extraLinesData: ExtraLinesData(
          horizontalLines: <HorizontalLine>[
            HorizontalLine(y: 6, color: Colors.orange, dashArray: <int>[4, 4]),
            HorizontalLine(y: 9, color: Colors.green, dashArray: <int>[4, 4]),
          ],
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                final int index = value.toInt();
                if (index < 0 || index >= logs.length) {
                  return const SizedBox.shrink();
                }
                final DateTime date = DateTime.tryParse(logs[index].date) ?? DateTime.now();
                const List<String> dayLabels = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                return Text(dayLabels[(date.weekday - 1).clamp(0, 6)], style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (double value, TitleMeta meta) => Text('${value.toInt()}'),
            ),
          ),
        ),
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
      ),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
    );
  }

  Color _barColor(double hours) {
    if (hours < 6) {
      return const Color(0xFFF44336);
    }
    if (hours < 7) {
      return const Color(0xFFFFC107);
    }
    if (hours <= 9) {
      return const Color(0xFF4CAF50);
    }
    return const Color(0xFF2196F3);
  }
}

class _RiskTimeline extends StatelessWidget {
  const _RiskTimeline({required this.logs});

  final List<DailyLog> logs;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: logs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final DailyLog log = logs[index];
          return Container(
            width: 86,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(130),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(log.date.length >= 10 ? log.date.substring(5) : log.date,
                    style: const TextStyle(fontSize: 11)),
                const SizedBox(height: 6),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: log.riskLevelColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 6),
                Text(log.moodEmoji, style: const TextStyle(fontSize: 18)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({
    required this.avgSleep,
    required this.dominantMood,
    required this.streak,
    required this.lowRiskPercent,
  });

  final double avgSleep;
  final String dominantMood;
  final int streak;
  final double lowRiskPercent;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.8,
      children: <Widget>[
        _StatTile(label: 'Average sleep', value: '${avgSleep.toStringAsFixed(1)} h'),
        _StatTile(label: 'Frequent mood', value: _capitalize(dominantMood)),
        _StatTile(label: 'Check-in streak', value: '$streak days'),
        _StatTile(label: 'Low risk days', value: '${lowRiskPercent.toStringAsFixed(0)}%'),
      ],
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty || value == 'N/A') {
      return value;
    }
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No data yet - start checking in!'),
    );
  }
}
