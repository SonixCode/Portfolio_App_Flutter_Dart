// Enum Definitionen
enum JobStatus {
  open('OPEN', 'Offen'),
  inProgress('IN_PROGRESS', 'In Bearbeitung'),
  pendingApproval('PENDING_APPROVAL', 'Wartet auf Freigabe'),
  completed('COMPLETED', 'Abgeschlossen'),
  cancelled('CANCELLED', 'Storniert');

  final String value;
  final String label;
  const JobStatus(this.value, this.label);

  static JobStatus fromString(String value) =>
      JobStatus.values.firstWhere((e) => e.value == value, orElse: () => JobStatus.open);
}

enum JobPriority {
  low('LOW', 'Niedrig', 0xFF4CAF50),
  medium('MEDIUM', 'Mittel', 0xFFFFC107),
  high('HIGH', 'Hoch', 0xFFFF9800),
  critical('CRITICAL', 'Kritisch', 0xFFF44336);

  final String value;
  final String label;
  final int color;
  const JobPriority(this.value, this.label, this.color);

  static JobPriority fromString(String value) =>
      JobPriority.values.firstWhere((e) => e.value == value, orElse: () => JobPriority.medium);
}

enum UserRole {
  worker('WORKER', 'Techniker'),
  admin('ADMIN', 'Admin/Dispatcher');

  final String value;
  final String label;
  const UserRole(this.value, this.label);

  static UserRole fromString(String value) =>
      UserRole.values.firstWhere((e) => e.value == value, orElse: () => UserRole.worker);
}

abstract class AppStrings {
  static const appName = 'OpsPilot';
  static const appTitle = 'OpsPilot – Operations Management';

  // Auth
  static const loginTitle = 'Anmelden';
  static const emailHint = 'E-Mail';
  static const passwordHint = 'Passwort';
  static const loginButton = 'Anmelden';
  static const logoutButton = 'Abmelden';
  static const demoWorkerEmail = 'worker@demo.opspilot.de';
  static const demoDemoPassword = 'Demo@123456';
  static const demoAdminEmail = 'admin@demo.opspilot.de';

  // Jobs
  static const jobsTitle = 'Aufträge';
  static const jobDetailsTitle = 'Auftrag-Details';
  static const openJobs = 'Offene Aufträge';
  static const jobsInProgress = 'In Bearbeitung';
  static const jobsAwaitingApproval = 'Wartet auf Freigabe';
  static const completedJobs = 'Abgeschlossen';

  // Dashboard
  static const dashboardTitle = 'Dashboard';

  // Profile
  static const profileTitle = 'Profil';

  // Errors
  static const errorOccurred = 'Ein Fehler ist aufgetreten';
  static const tryAgain = 'Erneut versuchen';
}

abstract class AppDimensions {
  static const paddingXs = 4.0;
  static const paddingS = 8.0;
  static const paddingM = 16.0;
  static const paddingL = 24.0;
  static const paddingXl = 32.0;

  static const borderRadiusS = 4.0;
  static const borderRadiusM = 8.0;
  static const borderRadiusL = 16.0;

  static const iconSizeS = 16.0;
  static const iconSizeM = 24.0;
  static const iconSizeL = 32.0;
}

abstract class AppBreakpoints {
  static const small = 600.0;
  static const medium = 840.0;
}
