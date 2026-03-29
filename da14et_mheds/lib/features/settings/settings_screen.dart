import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app.dart';
import '../../core/database/database_helper.dart';
import '../../core/notifications/notification_service.dart';
import '../profile/profile_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final ProfileProvider profileProvider = context.read<ProfileProvider>();
    final AppState appState = context.read<AppState>();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset all data?'),
          content: const Text(
            'This will clear all local data and preferences. This action cannot be undone.',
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

    try {
      await DatabaseHelper.instance.clearAllData();
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (context.mounted) {
        await profileProvider.loadUser();
        appState.setNotificationPermissionDenied(false);
        context.go('/onboarding');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to reset data. Please try again.')),
        );
      }
    }
  }

  Future<void> _callHelpline() async {
    final Uri uri = Uri.parse('tel:9152987821');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final AppState appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          SwitchListTile.adaptive(
            title: const Text('Enable notifications'),
            subtitle: const Text('Daily reminder and risk alerts'),
            value: appState.notificationsEnabled,
            onChanged: (bool value) async {
              try {
                await NotificationService.instance.setNotificationsEnabled(value);
                await appState.setNotificationsEnabled(value);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not update notification preference.'),
                    ),
                  );
                }
              }
            },
          ),
          SwitchListTile.adaptive(
            title: const Text('Dark mode'),
            subtitle: const Text('Use dark theme throughout the app'),
            value: appState.themeMode == ThemeMode.dark,
            onChanged: (bool value) {
              appState.setDarkModeEnabled(value);
            },
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Reset all data'),
              subtitle: const Text('Clear SQLite + SharedPreferences'),
              trailing: const Icon(Icons.delete_forever_rounded),
              onTap: () => _confirmReset(context),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              title: Text('App version'),
              subtitle: Text('1.0.0+1'),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'About DA14ET',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'DA14ET helps users monitor mood, sleep, behavior patterns, and personalized wellness actions for early mental health support.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Need immediate help?'),
              subtitle: const Text('Call iCall: 9152987821'),
              trailing: const Icon(Icons.call_rounded),
              onTap: _callHelpline,
            ),
          ),
        ],
      ),
    );
  }
}
