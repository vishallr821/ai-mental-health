import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/database/database_helper.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/risk/risk_engine.dart';
import '../alerts/alert_service.dart';
import '../mood/mood_provider.dart';

class RiskResultScreen extends StatefulWidget {
  const RiskResultScreen({
    super.key,
    required this.result,
  });

  final RiskResult result;

  @override
  State<RiskResultScreen> createState() => _RiskResultScreenState();
}

class _RiskResultScreenState extends State<RiskResultScreen>
    with TickerProviderStateMixin {
  late final AnimationController _scoreController;
  late final AnimationController _section2Controller;
  late final AnimationController _section3Controller;
  late final AnimationController _section4Controller;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _section2Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _section3Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _section4Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _runStaggeredAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AlertService.showInAppAlert(context, widget.result);
    });
  }

  Future<void> _runStaggeredAnimations() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) {
      return;
    }
    await _scoreController.forward();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) {
      return;
    }
    await _section2Controller.forward();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) {
      return;
    }
    await _section3Controller.forward();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) {
      return;
    }
    await _section4Controller.forward();
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _section2Controller.dispose();
    _section3Controller.dispose();
    _section4Controller.dispose();
    super.dispose();
  }

  Future<void> _saveAndGoHome() async {
    final MoodProvider moodProvider = context.read<MoodProvider>();

    setState(() {
      _saving = true;
    });

    try {
      final today = await DatabaseHelper.instance.getTodayDailyLog();
      await DatabaseHelper.instance.updateTodayBehaviorAndRisk(
        sleepHours: today?.sleepHours ?? 0,
        screenTimeHours: today?.screenTimeHours ?? 0,
        socialLevel: today?.socialLevel ?? 0,
        riskScore: widget.result.score,
        riskLevel: widget.result.level,
      );

      if (widget.result.level == 'high') {
        await NotificationService.instance.showHighRiskAlert(
          widget.result.alertMessage,
        );
      }
      await moodProvider.loadTodayLog();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save risk result. Please try again.')),
        );
      }
      setState(() {
        _saving = false;
      });
      return;
    }

    if (mounted) {
      context.go('/home');
    }

    if (mounted) {
      setState(() {
        _saving = false;
      });
    }
  }

  void _showAllSuggestions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemBuilder: (BuildContext context, int index) {
            return ListTile(
              leading: CircleAvatar(
                radius: 14,
                child: Text('${index + 1}'),
              ),
              title: Text(widget.result.suggestions[index]),
            );
          },
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemCount: widget.result.suggestions.length,
        );
      },
    );
  }

  Widget _buildAnimatedSection({
    required AnimationController controller,
    required Widget child,
  }) {
    final Animation<double> opacity = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOut,
    );
    final Animation<Offset> slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic));

    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String emoji = widget.result.level == 'high'
        ? '🚨'
        : widget.result.level == 'moderate'
            ? '⚠️'
            : '😌';

    final List<String> previewSuggestions = widget.result.suggestions.take(2).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Risk Result'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            _buildAnimatedSection(
              controller: _scoreController,
              child: _RiskScoreSection(
                controller: _scoreController,
                result: widget.result,
              ),
            ),
            const SizedBox(height: 14),
            _buildAnimatedSection(
              controller: _section2Controller,
              child: Card(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: widget.result.levelColor,
                        width: 4,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(emoji, style: const TextStyle(fontSize: 32)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                widget.result.levelLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text(widget.result.alertMessage),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _buildAnimatedSection(
              controller: _section3Controller,
              child: _ContributionSection(result: widget.result),
            ),
            const SizedBox(height: 14),
            _buildAnimatedSection(
              controller: _section4Controller,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Today\'s Suggestions',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 10),
                      for (final String suggestion in previewSuggestions)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(suggestion),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: _showAllSuggestions,
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: _showAllSuggestions,
                          child: const Text('View all suggestions →'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _saveAndGoHome,
              child: Text(_saving ? 'Saving...' : 'Save & Go Home'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go('/report'),
              child: const Text('View Full Report'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskScoreSection extends StatelessWidget {
  const _RiskScoreSection({
    required this.controller,
    required this.result,
  });

  final AnimationController controller;
  final RiskResult result;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? child) {
            final double progress = (result.score.clamp(0, 100) / 100) * controller.value;
            final int displayScore = (result.score * controller.value).round();

            return Column(
              children: <Widget>[
                SizedBox(
                  width: 180,
                  height: 180,
                  child: CustomPaint(
                    painter: _ScoreCirclePainter(
                      progress: progress,
                      color: result.levelColor,
                    ),
                    child: Center(
                      child: Text(
                        '$displayScore',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: result.levelColor.withAlpha(34),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    result.levelLabel,
                    style: TextStyle(
                      color: result.levelColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ContributionSection extends StatelessWidget {
  const _ContributionSection({required this.result});

  final RiskResult result;

  @override
  Widget build(BuildContext context) {
    final Map<String, int> bars = <String, int>{
      'Sleep': result.contributions['Sleep'] ?? 0,
      'Mood': result.contributions['Mood'] ?? 0,
      'Social': result.contributions['Social'] ?? 0,
      'Screen Time': result.contributions['Screen Time'] ?? 0,
    };

    final int maxVal = bars.values.isEmpty ? 1 : bars.values.reduce((int a, int b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'What contributed to this?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            for (final MapEntry<String, int> entry in bars.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 84,
                      child: Text(entry.key),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 10,
                          value: maxVal == 0 ? 0 : entry.value / maxVal,
                          backgroundColor: Colors.grey.shade200,
                          color: _barColor(entry.key),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 24,
                      child: Text('${entry.value}'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _barColor(String key) {
    switch (key) {
      case 'Sleep':
        return const Color(0xFF42A5F5);
      case 'Mood':
        return const Color(0xFFAB47BC);
      case 'Social':
        return const Color(0xFF66BB6A);
      case 'Screen Time':
        return const Color(0xFFFF7043);
      default:
        return Colors.grey;
    }
  }
}

class _ScoreCirclePainter extends CustomPainter {
  const _ScoreCirclePainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width / 2) - 10;

    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..color = Colors.grey.shade200;

    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawCircle(center, radius, track);

    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -1.5708,
      6.2831 * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreCirclePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
