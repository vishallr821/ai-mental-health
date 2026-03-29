import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_strings.dart';
import 'models/user_model.dart';
import 'profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  bool _isEditMode = false;
  double _sleepHours = 7.0;
  String _workStudyType = 'student';

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _fillForm(UserModel user) {
    _nameController.text = user.name;
    _ageController.text = user.age.toString();
    _sleepHours = user.sleepHoursDefault;
    _workStudyType = user.workStudyType;
  }

  Future<void> _saveChanges(ProfileProvider provider) async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final UserModel? current = provider.currentUser;
    if (current == null) {
      return;
    }

    final UserModel updated = current.copyWith(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      sleepHoursDefault: _sleepHours,
      workStudyType: _workStudyType,
    );

    await provider.updateUser(updated);
    if (mounted) {
      setState(() {
        _isEditMode = false;
      });
    }
  }

  Future<void> _confirmReset(ProfileProvider provider) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset all data?'),
          content: const Text(
            'This will permanently delete your profile and logs. This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await provider.resetAllData();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppStrings.onboardingCompleteKey, false);

    if (mounted) {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (BuildContext context, ProfileProvider provider, Widget? child) {
        final UserModel? user = provider.currentUser;

        if (provider.isLoading && user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (user == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Profile')),
            body: const Center(
              child: Text('No profile found. Complete onboarding first.'),
            ),
          );
        }

        if (!_isEditMode && _nameController.text.isEmpty) {
          _fillForm(user);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            actions: <Widget>[
              IconButton(
                tooltip: _isEditMode ? 'Cancel edit' : 'Edit profile',
                onPressed: () {
                  setState(() {
                    _isEditMode = !_isEditMode;
                    if (!_isEditMode) {
                      _fillForm(user);
                    }
                  });
                },
                icon: Icon(_isEditMode ? Icons.close_rounded : Icons.edit_rounded),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ProfileCard(
                    title: 'Name',
                    child: _isEditMode
                        ? TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              hintText: 'Enter your name',
                            ),
                            validator: (String? value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Name is required';
                              }
                              return null;
                            },
                          )
                        : Text(user.name),
                  ),
                  _ProfileCard(
                    title: 'Age',
                    child: _isEditMode
                        ? TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Enter age',
                            ),
                            validator: (String? value) {
                              final int? age = int.tryParse((value ?? '').trim());
                              if (age == null || age < 10 || age > 100) {
                                return 'Age must be between 10 and 100';
                              }
                              return null;
                            },
                          )
                        : Text('${user.age} years'),
                  ),
                  _ProfileCard(
                    title: 'Sleep hours per night',
                    child: _isEditMode
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(_sleepHours.toStringAsFixed(1)),
                              Slider(
                                value: _sleepHours,
                                min: 4,
                                max: 10,
                                divisions: 12,
                                label: _sleepHours.toStringAsFixed(1),
                                onChanged: (double value) {
                                  setState(() {
                                    _sleepHours = value;
                                  });
                                },
                              ),
                            ],
                          )
                        : Text('${user.sleepHoursDefault.toStringAsFixed(1)} hours'),
                  ),
                  _ProfileCard(
                    title: 'Work/Study type',
                    child: _isEditMode
                        ? SegmentedButton<String>(
                            segments: const <ButtonSegment<String>>[
                              ButtonSegment<String>(
                                value: 'student',
                                label: Text('Student'),
                              ),
                              ButtonSegment<String>(
                                value: 'professional',
                                label: Text('Professional'),
                              ),
                              ButtonSegment<String>(
                                value: 'other',
                                label: Text('Other'),
                              ),
                            ],
                            selected: <String>{_workStudyType},
                            onSelectionChanged: (Set<String> values) {
                              setState(() {
                                _workStudyType = values.first;
                              });
                            },
                          )
                        : Text(user.workStudyType),
                  ),
                  if (_isEditMode)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: FilledButton(
                        onPressed: provider.isLoading
                            ? null
                            : () => _saveChanges(provider),
                        child: Text(
                          provider.isLoading ? 'Saving...' : 'Save Changes',
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Member since: ${_formatMemberSince(user.createdAt)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: provider.isLoading
                        ? null
                        : () => _confirmReset(provider),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout / Reset'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatMemberSince(String value) {
    if (value.isEmpty) {
      return '-';
    }

    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null) {
      return value;
    }

    final String month = _monthName(parsed.month);
    return '$month ${parsed.day}, ${parsed.year}';
  }

  String _monthName(int month) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
