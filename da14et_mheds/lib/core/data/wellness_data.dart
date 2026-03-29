// ignore_for_file: prefer_const_constructors

class WellnessSuggestion {
  const WellnessSuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.iconEmoji,
    required this.durationMinutes,
    required this.difficultyLevel,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String iconEmoji;
  final int durationMinutes;
  final String difficultyLevel;
  final bool isCompleted;

  WellnessSuggestion copyWith({bool? isCompleted}) {
    return WellnessSuggestion(
      id: id,
      title: title,
      description: description,
      category: category,
      iconEmoji: iconEmoji,
      durationMinutes: durationMinutes,
      difficultyLevel: difficultyLevel,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class WellnessData {
  WellnessData._();

  static final Map<String, List<WellnessSuggestion>> suggestionsByCategory =
      <String, List<WellnessSuggestion>>{
    'sleep': <WellnessSuggestion>[
      WellnessSuggestion(
        id: 'sleep_1',
        title: 'Try 4-7-8 breathing tonight',
        description:
            'Use the 4-7-8 breathing cycle before bed to calm your nervous system. Repeat it for 4 rounds to reduce restlessness and improve sleep readiness.',
        category: 'sleep',
        iconEmoji: '😴',
        durationMinutes: 5,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'sleep_2',
        title: 'Set a consistent sleep alarm',
        description:
            'Set both sleep and wake alarms at fixed times. This helps your body clock stabilize and improves sleep quality across the week.',
        category: 'sleep',
        iconEmoji: '⏰',
        durationMinutes: 3,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'sleep_3',
        title: 'Avoid screens before bedtime',
        description:
            'Stop using bright screens at least one hour before sleep. Lowering blue light exposure helps melatonin production and easier sleep onset.',
        category: 'sleep',
        iconEmoji: '📵',
        durationMinutes: 60,
        difficultyLevel: 'medium',
      ),
      WellnessSuggestion(
        id: 'sleep_4',
        title: 'Do a short body scan',
        description:
            'Lie down and scan your body from head to toe, relaxing each muscle group. This reduces physical tension and prepares your body for rest.',
        category: 'sleep',
        iconEmoji: '🛌',
        durationMinutes: 8,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'sleep_5',
        title: 'Dim your room lights early',
        description:
            'Lower room lights 60 to 90 minutes before bed to signal wind-down mode. A dim environment can make it easier to fall asleep on time.',
        category: 'sleep',
        iconEmoji: '💡',
        durationMinutes: 2,
        difficultyLevel: 'easy',
      ),
    ],
    'mood': <WellnessSuggestion>[
      WellnessSuggestion(
        id: 'mood_1',
        title: 'Write three gratitude points',
        description:
            'Write three specific things you are grateful for today. This shifts attention away from stress and reinforces balanced emotional thinking.',
        category: 'mood',
        iconEmoji: '🙏',
        durationMinutes: 6,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'mood_2',
        title: 'Take a mindful walk outside',
        description:
            'Walk outdoors for ten minutes while focusing on breath and surroundings. Natural light and gentle movement can lift mood quickly.',
        category: 'mood',
        iconEmoji: '🚶',
        durationMinutes: 10,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'mood_3',
        title: 'Call someone you trust',
        description:
            'Reach out to a friend or family member for a brief check-in. Even short emotional connection can ease stress and improve perspective.',
        category: 'mood',
        iconEmoji: '📞',
        durationMinutes: 12,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'mood_4',
        title: 'Name your current emotion',
        description:
            'Pause and identify what you are feeling in one clear word. Labeling emotions helps reduce overwhelm and improves self-regulation.',
        category: 'mood',
        iconEmoji: '🧠',
        durationMinutes: 4,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'mood_5',
        title: 'Do five-minute stretch break',
        description:
            'Stretch your neck, shoulders, and back with slow breathing. Releasing physical stiffness often reduces mental stress too.',
        category: 'mood',
        iconEmoji: '🧘',
        durationMinutes: 5,
        difficultyLevel: 'easy',
      ),
    ],
    'social': <WellnessSuggestion>[
      WellnessSuggestion(
        id: 'social_1',
        title: 'Send a voice note',
        description:
            'Send a short voice message to a friend or relative. Low-effort connection helps reduce isolation and improves emotional support.',
        category: 'social',
        iconEmoji: '🎤',
        durationMinutes: 3,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'social_2',
        title: 'Join a study group session',
        description:
            'Participate in a class, club, or study group for a short period. Shared activity can improve motivation and social belonging.',
        category: 'social',
        iconEmoji: '👥',
        durationMinutes: 30,
        difficultyLevel: 'medium',
      ),
      WellnessSuggestion(
        id: 'social_3',
        title: 'Have a no-phone conversation',
        description:
            'Talk to someone nearby for five to ten minutes without devices. Focused interaction strengthens social quality and emotional presence.',
        category: 'social',
        iconEmoji: '💬',
        durationMinutes: 10,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'social_4',
        title: 'Volunteer for small community task',
        description:
            'Offer small help in your community, class, or workplace today. Helping others boosts connection, purpose, and mood stability.',
        category: 'social',
        iconEmoji: '🤝',
        durationMinutes: 20,
        difficultyLevel: 'medium',
      ),
      WellnessSuggestion(
        id: 'social_5',
        title: 'Plan one social meet-up',
        description:
            'Schedule one meaningful interaction in the next few days. Having social plans can increase optimism and reduce loneliness.',
        category: 'social',
        iconEmoji: '📅',
        durationMinutes: 8,
        difficultyLevel: 'easy',
      ),
    ],
    'screen': <WellnessSuggestion>[
      WellnessSuggestion(
        id: 'screen_1',
        title: 'Follow 20-20-20 eye rule',
        description:
            'Every 20 minutes, look at something 20 feet away for 20 seconds. This reduces eye strain and supports healthier screen routines.',
        category: 'screen',
        iconEmoji: '👀',
        durationMinutes: 1,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'screen_2',
        title: 'Enable grayscale on phone',
        description:
            'Turn on grayscale mode for one focused hour today. Reduced visual stimulation can lower compulsive scrolling and overstimulation.',
        category: 'screen',
        iconEmoji: '📱',
        durationMinutes: 2,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'screen_3',
        title: 'Schedule phone-free meals',
        description:
            'Keep your phone away during meals to improve mindfulness and digestion. It also increases social awareness when eating with others.',
        category: 'screen',
        iconEmoji: '🍽️',
        durationMinutes: 20,
        difficultyLevel: 'medium',
      ),
      WellnessSuggestion(
        id: 'screen_4',
        title: 'Use app time limits',
        description:
            'Set a strict daily cap on your top distracting app. Structured limits help prevent passive overuse and mental fatigue.',
        category: 'screen',
        iconEmoji: '⛔',
        durationMinutes: 5,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'screen_5',
        title: 'Take one offline break',
        description:
            'Spend 15 to 20 minutes without any digital screen. Use this time for walking, stretching, journaling, or quiet breathing.',
        category: 'screen',
        iconEmoji: '🌿',
        durationMinutes: 15,
        difficultyLevel: 'easy',
      ),
    ],
    'general': <WellnessSuggestion>[
      WellnessSuggestion(
        id: 'general_1',
        title: 'Practice mindful breathing now',
        description:
            'Spend five minutes breathing slowly and intentionally. This can quickly lower stress intensity and increase emotional control.',
        category: 'general',
        iconEmoji: '🌬️',
        durationMinutes: 5,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'general_2',
        title: 'Drink a glass of water',
        description:
            'Hydration can improve energy, concentration, and mood regulation. Drink one full glass now and keep water nearby.',
        category: 'general',
        iconEmoji: '💧',
        durationMinutes: 2,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'general_3',
        title: 'Step outside for fresh air',
        description:
            'Take a short break outdoors and breathe deeply for a few minutes. Natural air and light can reduce mental heaviness.',
        category: 'general',
        iconEmoji: '☀️',
        durationMinutes: 8,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'general_4',
        title: 'Set one realistic priority',
        description:
            'Choose one achievable task for today and complete it fully. Small wins improve confidence and reduce overwhelm.',
        category: 'general',
        iconEmoji: '✅',
        durationMinutes: 6,
        difficultyLevel: 'easy',
      ),
      WellnessSuggestion(
        id: 'general_5',
        title: 'Do a quick desk reset',
        description:
            'Spend a few minutes organizing your immediate space. A cleaner environment often helps reduce cognitive load and anxiety.',
        category: 'general',
        iconEmoji: '🧹',
        durationMinutes: 7,
        difficultyLevel: 'easy',
      ),
    ],
  };

  static List<WellnessSuggestion> get allSuggestions {
    return suggestionsByCategory.values.expand((List<WellnessSuggestion> list) => list).toList();
  }

  static WellnessSuggestion? findById(String id) {
    for (final WellnessSuggestion suggestion in allSuggestions) {
      if (suggestion.id == id) {
        return suggestion;
      }
    }
    return null;
  }
}
