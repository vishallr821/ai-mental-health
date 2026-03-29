import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/notifications/notification_service.dart';
import 'features/behavior/behavior_provider.dart';
import 'features/mood/mood_provider.dart';
import 'features/profile/profile_provider.dart';
import 'features/wellness/wellness_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize AppState early to load preferences (like onboarding completion)
  final AppState appState = AppState();
  await appState.loadPreferences();

  await NotificationService.instance.initialize();
  await DatabaseHelper.instance.database;

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(
          value: appState,
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider()..loadUser(),
        ),
        ChangeNotifierProxyProvider<ProfileProvider, BehaviorProvider>(
          create: (_) => BehaviorProvider(),
          update: (_, ProfileProvider profileProvider, BehaviorProvider? provider) {
            final BehaviorProvider target = provider ?? BehaviorProvider();
            target.syncFromUser(profileProvider.currentUser);
            return target;
          },
        ),
        ChangeNotifierProvider<MoodProvider>(
          create: (_) => MoodProvider()..loadTodayLog(),
        ),
        ChangeNotifierProvider<WellnessProvider>(
          create: (_) => WellnessProvider()..loadSuggestionsForToday(),
        ),
      ],
      child: const Da14etApp(),
    ),
  );
}
