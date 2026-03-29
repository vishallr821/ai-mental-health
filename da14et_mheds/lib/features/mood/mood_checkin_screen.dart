import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'mood_provider.dart';

class MoodCheckinScreen extends StatefulWidget {
  const MoodCheckinScreen({super.key});

  @override
  State<MoodCheckinScreen> createState() => _MoodCheckinScreenState();
}

class _MoodCheckinScreenState extends State<MoodCheckinScreen> {
  final TextEditingController _notesController = TextEditingController();
  bool _showEditorForToday = false;

  static const List<_MoodOption> _moods = <_MoodOption>[
    _MoodOption('happy', '😊', 'Happy', Color(0xFF4CAF50)),
    _MoodOption('neutral', '😐', 'Neutral', Color(0xFFFFC107)),
    _MoodOption('stressed', '😰', 'Stressed', Color(0xFFFF9800)),
    _MoodOption('sad', '😔', 'Sad', Color(0xFFF44336)),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MoodProvider>().loadTodayLog();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue(MoodProvider provider) async {
    final String? mood = provider.selectedMood;
    if (mood == null || mood.isEmpty) {
      return;
    }

    await provider.saveMood(mood, _notesController.text);

    if (mounted) {
      context.go('/behavior');
    }
  }

  @override
  Widget build(BuildContext context) {
    final String todayDate = DateFormat('EEEE, MMM d, y').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'How are you feeling today?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              todayDate,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Consumer<MoodProvider>(
          builder: (BuildContext context, MoodProvider provider, Widget? child) {
            if (provider.isLoading && provider.todayLog == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final bool checkedInToday = provider.todayLog != null;
            final bool shouldShowSelector =
                !checkedInToday || _showEditorForToday;

            if (checkedInToday && _notesController.text.isEmpty && !_showEditorForToday) {
              _notesController.text = provider.todayLog?.notes ?? '';
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (checkedInToday && !_showEditorForToday)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF4CAF50),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'You\'ve already checked in today ✓',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${provider.todayLog?.moodEmoji ?? '🙂'} ${_capitalize(provider.todayLog?.mood ?? '')}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 14),
                            OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _showEditorForToday = true;
                                });
                                provider.setSelectedMood(provider.todayLog?.mood);
                                _notesController.text = provider.todayLog?.notes ?? '';
                              },
                              child: const Text('Edit today\'s entry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (shouldShowSelector) ...<Widget>[
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _moods.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final _MoodOption option = _moods[index];
                        return _AnimatedMoodTile(
                          option: option,
                          selected: provider.selectedMood == option.value,
                          onTap: () => provider.setSelectedMood(option.value),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Anything specific on your mind? (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: provider.selectedMood == null || provider.isLoading
                          ? null
                          : () => _saveAndContinue(provider),
                      child: Text(
                        provider.isLoading ? 'Saving...' : 'Continue →',
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _capitalize(String text) {
    if (text.isEmpty) {
      return text;
    }
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }
}

class _MoodOption {
  const _MoodOption(this.value, this.emoji, this.label, this.color);

  final String value;
  final String emoji;
  final String label;
  final Color color;
}

class _AnimatedMoodTile extends StatefulWidget {
  const _AnimatedMoodTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _MoodOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_AnimatedMoodTile> createState() => _AnimatedMoodTileState();
}

class _AnimatedMoodTileState extends State<_AnimatedMoodTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 130),
      reverseDuration: const Duration(milliseconds: 130),
      lowerBound: 0.96,
      upperBound: 1,
      value: 1,
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _controller.reverse();
    await _controller.forward();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.option.color;
    final bool selected = widget.selected;

    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: selected
                ? accent.withAlpha(28)
                : Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(80),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? accent : Colors.grey.shade300,
              width: selected ? 2.6 : 1,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: accent.withAlpha(40),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : <BoxShadow>[],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                widget.option.emoji,
                style: const TextStyle(fontSize: 48),
              ),
              const SizedBox(height: 6),
              Text(
                widget.option.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? accent : null,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
