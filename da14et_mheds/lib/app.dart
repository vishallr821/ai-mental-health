import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/notifications/notification_service.dart';
import 'core/risk/risk_engine.dart';
import 'core/theme/app_theme.dart';
import 'features/alerts/widgets/persistent_alert_banner.dart';
import 'features/behavior/behavior_input_screen.dart';
import 'features/history/history_screen.dart';
import 'features/mood/models/daily_log_model.dart';
import 'features/mood/mood_provider.dart';
import 'features/mood/mood_checkin_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/profile_provider.dart';
import 'features/profile/profile_screen.dart';
import 'features/report/report_screen.dart';
import 'features/risk/risk_result_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/wellness/wellness_provider.dart';
import 'features/wellness/wellness_screen.dart';

class AppState extends ChangeNotifier {
  int _selectedIndex = 0;
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  bool _notificationPermissionDenied = false;
  bool _onboardingComplete = false;

  int get selectedIndex => _selectedIndex;
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get notificationPermissionDenied => _notificationPermissionDenied;
  bool get onboardingComplete => _onboardingComplete;

  Future<void> loadPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool dark = prefs.getBool(AppStrings.darkModeEnabledKey) ?? false;
    _themeMode = dark ? ThemeMode.dark : ThemeMode.system;
    _notificationsEnabled =
        prefs.getBool(AppStrings.notificationsEnabledKey) ?? true;
    _onboardingComplete = prefs.getBool(AppStrings.onboardingCompleteKey) ?? false;
    notifyListeners();
  }

  void setSelectedIndex(int value) {
    if (_selectedIndex != value) {
      _selectedIndex = value;
      notifyListeners();
    }
  }

  Future<void> setOnboardingComplete(bool complete) async {
    _onboardingComplete = complete;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppStrings.onboardingCompleteKey, complete);
    notifyListeners();
  }

  Future<void> setDarkModeEnabled(bool enabled) async {
    _themeMode = enabled ? ThemeMode.dark : ThemeMode.system;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppStrings.darkModeEnabledKey, enabled);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppStrings.notificationsEnabledKey, enabled);
    notifyListeners();
  }

  void setNotificationPermissionDenied(bool denied) {
    _notificationPermissionDenied = denied;
    notifyListeners();
  }
}

class Da14etApp extends StatefulWidget {
  const Da14etApp({super.key});

  @override
  State<Da14etApp> createState() => _Da14etAppState();
}

class _Da14etAppState extends State<Da14etApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final AppState appState = context.read<AppState>();
    
    _router = GoRouter(
      initialLocation: '/onboarding',
      refreshListenable: appState,
      redirect: (BuildContext context, GoRouterState state) {
        final bool onboardingDone = appState.onboardingComplete;
        final bool isOnboarding = state.matchedLocation == '/onboarding';

        if (!onboardingDone && !isOnboarding) {
          return '/onboarding';
        }
        if (onboardingDone && isOnboarding) {
          return '/home';
        }
        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          path: '/onboarding',
          builder: (BuildContext context, GoRouterState state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (BuildContext context, GoRouterState state) {
            final int tab = int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0;
            return MainTabsScreen(initialIndex: tab.clamp(0, 3));
          },
        ),
        GoRoute(
          path: '/profile',
          builder: (BuildContext context, GoRouterState state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/checkin',
          redirect: (_, __) => '/home?tab=1',
        ),
        GoRoute(
          path: '/history',
          redirect: (_, __) => '/home?tab=2',
        ),
        GoRoute(
          path: '/report',
          redirect: (_, __) => '/home?tab=3',
        ),
        GoRoute(
          path: '/settings',
          builder: (BuildContext context, GoRouterState state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/behavior',
          builder: (BuildContext context, GoRouterState state) => const BehaviorInputScreen(),
        ),
        GoRoute(
          path: '/risk',
          builder: (BuildContext context, GoRouterState state) {
            final RiskResult result = state.extra is RiskResult
                ? state.extra! as RiskResult
                : RiskResult.fromScore(0, suggestions: const <String>[
                    'Complete today\'s behavior input to get a personalized analysis.',
                    'Track your mood daily for better trend accuracy.',
                    'Maintain a regular sleep schedule.',
                    'Balance screen use with short offline breaks.',
                    'Reach out to trusted people when stress builds up.',
                  ]);
            return RiskResultScreen(result: result);
          },
        ),
        GoRoute(
          path: '/wellness',
          builder: (BuildContext context, GoRouterState state) => const WellnessSuggestionsScreen(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState appState = context.watch<AppState>();

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: appState.themeMode,
      routerConfig: _router,
    );
  }
}

class MainTabsScreen extends StatefulWidget {
  const MainTabsScreen({required this.initialIndex, super.key});

  final int initialIndex;

  @override
  State<MainTabsScreen> createState() => _MainTabsScreenState();
}

class _MainTabsScreenState extends State<MainTabsScreen> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant MainTabsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _index = widget.initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const <Widget>[
          HomeScreen(),
          MoodCheckinScreen(),
          HistoryScreen(),
          ReportScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int value) {
          setState(() {
            _index = value;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            selectedIcon: Icon(Icons.check_circle_rounded),
            label: 'Check-in',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description_rounded),
            label: 'Report',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  bool _hideModerateBanner = false;
  bool _hideHighBanner = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
      reverseDuration: const Duration(milliseconds: 1150),
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.035).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MoodProvider>().loadTodayLog();
      context.read<WellnessProvider>().loadSuggestionsForToday();
      _initializeNotifications();
    });
  }

  Future<void> _initializeNotifications() async {
    final AppState appState = context.read<AppState>();
    try {
      final bool granted =
          await NotificationService.instance.requestPermissionIfNeeded();
      appState.setNotificationPermissionDenied(!granted);
      await NotificationService.instance.evaluateAndFireStreakAtRisk();
    } catch (_) {
      appState.setNotificationPermissionDenied(true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appShortName),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Consumer2<MoodProvider, WellnessProvider>(
        builder: (
          BuildContext context,
          MoodProvider moodProvider,
          WellnessProvider wellnessProvider,
          Widget? child,
        ) {
          final bool checkedIn = moodProvider.todayLog != null;
          final String riskLevel = (moodProvider.todayLog?.riskLevel ?? '').toLowerCase();
          if (!checkedIn && !_pulseController.isAnimating) {
            _pulseController.repeat(reverse: true);
          }
          if (checkedIn && _pulseController.isAnimating) {
            _pulseController.stop();
            _pulseController.value = 0;
          }

          final String today = DateFormat('EEE, MMM d').format(DateTime.now());

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (context.watch<AppState>().notificationPermissionDenied)
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: ListTile(
                    title: const Text('Notifications are disabled'),
                    subtitle: const Text(
                      'Enable notification permission in system settings for reminders and alerts.',
                    ),
                    trailing: TextButton(
                      onPressed: () => context.go('/settings'),
                      child: const Text('Open Settings'),
                    ),
                  ),
                ),
              Consumer<ProfileProvider>(
                builder: (
                  BuildContext context,
                  ProfileProvider profileProvider,
                  Widget? child,
                ) {
                  final String firstName =
                      (profileProvider.currentUser?.name ?? 'there').split(' ').first;
                  return Text(
                    'Good morning, $firstName 👋',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  );
                },
              ),
              const SizedBox(height: 12),
              if (checkedIn &&
                  (riskLevel == 'high' || riskLevel == 'moderate') &&
                  !((riskLevel == 'high' && _hideHighBanner) ||
                      (riskLevel == 'moderate' && _hideModerateBanner)))
                PersistentAlertBanner(
                  riskLevel: riskLevel,
                  onDismiss: () {
                    setState(() {
                      if (riskLevel == 'high') {
                        _hideHighBanner = true;
                      }
                      if (riskLevel == 'moderate') {
                        _hideModerateBanner = true;
                      }
                    });
                  },
                ),
              ScaleTransition(
                scale: checkedIn
                    ? const AlwaysStoppedAnimation<double>(1)
                    : _pulseScale,
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.go('/checkin'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: checkedIn
                                  ? const Color(0xFF4CAF50).withAlpha(28)
                                  : AppColors.primary.withAlpha(24),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                checkedIn
                                    ? (moodProvider.todayLog?.moodEmoji ?? '🙂')
                                    : '📝',
                                style: const TextStyle(fontSize: 26),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Daily Check-in',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  today,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                if (checkedIn)
                                  Text(
                                    '${_capitalize(moodProvider.todayLog?.mood ?? '')} • Checked in ✓',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: const Color(0xFF2E7D32),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  )
                                else
                                  Text(
                                    'Check in now',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: checkedIn ? Colors.grey : AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (checkedIn) ...<Widget>[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 12,
                          height: 56,
                          decoration: BoxDecoration(
                            color: moodProvider.todayLog?.riskLevelColor ?? Colors.grey,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Today\'s Risk Level',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_capitalize(moodProvider.todayLog?.riskLevel ?? 'low')} • Score ${moodProvider.todayLog?.riskScore ?? 0}',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Mood trend (7 days)',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 120,
                          child: moodProvider.last7Days.isEmpty
                              ? const Center(
                                  child: Text('No data yet - start checking in!'),
                                )
                              : _MiniMoodTrendChart(logs: moodProvider.last7Days.reversed.toList()),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.local_fire_department_rounded, color: Colors.deepOrange),
                      const SizedBox(width: 10),
                      Text(
                        'Check in streak: ${moodProvider.checkinStreak} day${moodProvider.checkinStreak == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Avg Sleep (7d)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${moodProvider.averageSleep7Days.toStringAsFixed(1)} h',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Dominant Mood',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _capitalize(moodProvider.dominantMood7Days),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            'Today\'s Suggestions',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => context.go('/wellness'),
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      if (wellnessProvider.todaySuggestions.isEmpty)
                        const Text('Complete your check-in to get personalized tips.')
                      else ...<Widget>[
                        Text(
                          '${wellnessProvider.completedCount} of ${wellnessProvider.todaySuggestions.length} completed',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            value: wellnessProvider.todaySuggestions.isEmpty
                                ? 0
                                : wellnessProvider.completedCount /
                                    wellnessProvider.todaySuggestions.length,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final suggestion in wellnessProvider.todaySuggestions.take(2))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withAlpha(110),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 2,
                                ),
                                leading: Text(
                                  suggestion.iconEmoji,
                                  style: const TextStyle(fontSize: 22),
                                ),
                                title: Text(
                                  suggestion.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    decoration: suggestion.isCompleted
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                subtitle: Text('${suggestion.durationMinutes} min'),
                                trailing: Icon(
                                  suggestion.isCompleted
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: suggestion.isCompleted
                                      ? const Color(0xFF4CAF50)
                                      : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(AppStrings.appShortName),
              ),
            ],
          );
        },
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

class _MiniMoodTrendChart extends StatelessWidget {
  const _MiniMoodTrendChart({required this.logs});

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
            color: Theme.of(context).colorScheme.primary,
            isCurved: true,
            barWidth: 2.5,
                dotData: const FlDotData(show: false),
          ),
        ],
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
      duration: const Duration(milliseconds: 350),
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

class BasicPage extends StatelessWidget {
  const BasicPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(title),
      ),
    );
  }
}
