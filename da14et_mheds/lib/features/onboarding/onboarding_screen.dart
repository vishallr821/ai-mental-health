import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/constants/app_colors.dart';
import '../../core/database/database_helper.dart';
import '../profile/models/user_model.dart';
import '../profile/profile_provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  int _currentPage = 0;
  double _sleepHours = 7.0;
  String _workStudyType = 'student';
  bool _isSaving = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    if (_currentPage < 2) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }
    await _saveProfile();
  }

  Future<void> _saveProfile() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final UserModel user = UserModel(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      sleepHoursDefault: _sleepHours,
      workStudyType: _workStudyType,
      createdAt: DateTime.now().toIso8601String(),
    );

    await DatabaseHelper.instance.upsertUser(user);

    if (mounted) {
      await context.read<ProfileProvider>().loadUser();
      // Use the updated AppState to trigger the GoRouter redirect automatically
      await context.read<AppState>().setOnboardingComplete(true);
    }

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: <Widget>[
                  const _WelcomePage(),
                  const _HowItWorksPage(),
                  _ProfileFormPage(
                    formKey: _formKey,
                    nameController: _nameController,
                    ageController: _ageController,
                    sleepHours: _sleepHours,
                    workStudyType: _workStudyType,
                    onSleepHoursChanged: (double value) {
                      setState(() {
                        _sleepHours = value;
                      });
                    },
                    onWorkTypeChanged: (String value) {
                      setState(() {
                        _workStudyType = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(3, (int index) {
                      final bool isActive = _currentPage == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: isActive ? 24 : 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primary
                              : AppColors.primary.withAlpha(90),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _goNext,
                      child: Text(
                        _currentPage == 2
                            ? (_isSaving ? 'Saving...' : 'Get Started')
                            : 'Next',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const _BrainHeartLogo(size: 120),
          const SizedBox(height: 28),
          Text(
            'Your Mental Wellness Companion',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 14),
          Text(
            'Track your mood, understand patterns, and get personalized suggestions.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _HowItWorksPage extends StatelessWidget {
  const _HowItWorksPage();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _FeatureCard(
            icon: Icons.event_note_rounded,
            title: 'Daily Check-in',
            description: 'Log mood, sleep, and daily habits in under one minute.',
          ),
          SizedBox(height: 12),
          _FeatureCard(
            icon: Icons.monitor_heart_rounded,
            title: 'Risk Analysis',
            description: 'See mental wellness trends with an interpretable risk score.',
          ),
          SizedBox(height: 12),
          _FeatureCard(
            icon: Icons.tips_and_updates_rounded,
            title: 'Wellness Tips',
            description: 'Receive actionable suggestions tailored to your daily state.',
          ),
        ],
      ),
    );
  }
}

class _ProfileFormPage extends StatelessWidget {
  const _ProfileFormPage({
    required this.formKey,
    required this.nameController,
    required this.ageController,
    required this.sleepHours,
    required this.workStudyType,
    required this.onSleepHoursChanged,
    required this.onWorkTypeChanged,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController ageController;
  final double sleepHours;
  final String workStudyType;
  final ValueChanged<double> onSleepHoursChanged;
  final ValueChanged<String> onWorkTypeChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Create Your Profile',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (String? value) {
                final String text = (value ?? '').trim();
                if (text.isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: ageController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Age',
                prefixIcon: Icon(Icons.cake_outlined),
              ),
              validator: (String? value) {
                final int? age = int.tryParse((value ?? '').trim());
                if (age == null) {
                  return 'Valid age is required';
                }
                if (age < 10 || age > 100) {
                  return 'Age must be between 10 and 100';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Text(
              'Sleep hours per night: ${sleepHours.toStringAsFixed(1)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: sleepHours,
              min: 4,
              max: 10,
              divisions: 12,
              label: sleepHours.toStringAsFixed(1),
              onChanged: onSleepHoursChanged,
            ),
            const SizedBox(height: 10),
            Text(
              'Work/Study type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'student',
                  label: Text('Student'),
                  icon: Icon(Icons.school_outlined),
                ),
                ButtonSegment<String>(
                  value: 'professional',
                  label: Text('Professional'),
                  icon: Icon(Icons.work_outline_rounded),
                ),
                ButtonSegment<String>(
                  value: 'other',
                  label: Text('Other'),
                  icon: Icon(Icons.category_outlined),
                ),
              ],
              selected: <String>{workStudyType},
              onSelectionChanged: (Set<String> values) {
                onWorkTypeChanged(values.first);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: AppColors.primary.withAlpha(35),
              foregroundColor: AppColors.primary,
              child: Icon(icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrainHeartLogo extends StatelessWidget {
  const _BrainHeartLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const _BrainHeartPainter(
        color: AppColors.primary,
      ),
    );
  }
}

class _BrainHeartPainter extends CustomPainter {
  const _BrainHeartPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path path = Path();
    final double w = size.width;
    final double h = size.height;

    path.moveTo(w * 0.5, h * 0.88);
    path.cubicTo(w * 0.15, h * 0.68, w * 0.08, h * 0.42, w * 0.26, h * 0.28);
    path.cubicTo(w * 0.38, h * 0.18, w * 0.5, h * 0.25, w * 0.5, h * 0.35);
    path.cubicTo(w * 0.5, h * 0.25, w * 0.62, h * 0.18, w * 0.74, h * 0.28);
    path.cubicTo(w * 0.92, h * 0.42, w * 0.85, h * 0.68, w * 0.5, h * 0.88);

    final Path brainWave = Path()
      ..moveTo(w * 0.23, h * 0.52)
      ..quadraticBezierTo(w * 0.3, h * 0.45, w * 0.38, h * 0.5)
      ..quadraticBezierTo(w * 0.43, h * 0.56, w * 0.5, h * 0.5)
      ..quadraticBezierTo(w * 0.57, h * 0.43, w * 0.65, h * 0.5)
      ..quadraticBezierTo(w * 0.72, h * 0.56, w * 0.78, h * 0.5);

    canvas.drawPath(path, paint);
    canvas.drawPath(brainWave, paint);
  }

  @override
  bool shouldRepaint(covariant _BrainHeartPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
