class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/login';
  static const String logout = '/logout';
  static const String me = '/me';
  static const String updateProfile = '/me';
  static const String changePassword = '/me/password';

  static const String attendanceCheckIn = '/attendance/check-in';
  static const String attendanceCheckOut = '/attendance/check-out';
  static const String attendanceToday = '/attendance/today';
  static const String attendanceHistory = '/attendance/history';

  static const String leaves = '/leaves';
  static const String leaveBalances = '/leaves/balances';

  static const String holidays = '/holidays';
  static const String announcements = '/announcements';
  static const String rules = '/rules';
  static const String attendanceAdjustments = '/attendance-adjustments';
  static const String overtimeRequests = '/overtime-requests';
  static const String employeeDirectory = '/employees/directory';
  static const String appVersion = '/app-version';
}
