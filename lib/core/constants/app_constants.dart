class AppConstants {
  static const String appName = 'StudyMaster';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Votre compagnon d\'études intelligent';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String subjectsCollection = 'subjects';
  static const String tasksCollection = 'tasks';
  static const String statisticsCollection = 'statistics';
  
  // Storage Keys
  static const String themeModeKey = 'themeMode';
  static const String pomodoroDurationKey = 'pomodoroDuration';
  static const String notificationsEnabledKey = 'notificationsEnabled';
  static const String soundEnabledKey = 'soundEnabled';
  
  // Default Values
  static const int defaultPomodoroDuration = 25;
  static const int defaultShortBreakDuration = 5;
  static const int defaultLongBreakDuration = 15;
  static const int sessionsBeforeLongBreak = 4;
  
  // UI Constants
  static const double defaultPadding = 20.0;
  static const double defaultRadius = 16.0;
  static const double cardElevation = 2.0;
}