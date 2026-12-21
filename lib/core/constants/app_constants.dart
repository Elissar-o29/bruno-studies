/// App-wide constants. Tweak behaviour here, not inside widgets.
abstract final class AppConstants {
  // Task progress
  static const int minProgress = 0;
  static const int maxProgress = 100;

  /// How much the + / − buttons change a task's progress.
  static const int progressStep = 10;

  // Auth
  static const int minPasswordLength = 6;

  // Email verification
  static const int resendEmailCooldownSeconds = 30;

  // Add subject stepper
  static const int minTasksPerNewSubject = 0;
  static const int maxTasksPerNewSubject = 20;

  // Firestore collections
  static const String usersCollection = 'users';
  static const String subjectsCollection = 'subjects';
  static const String tasksCollection = 'tasks';

  // shared_preferences keys
  static const String themeModeKey = 'theme_mode';
}
