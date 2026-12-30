class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/login';
  static const String logout = '/logout';
  static const String me = '/me';
  static const String updateProfile = '/me';
  static const String changePassword = '/me/password';
  static const String pushToken = '/me/push-token';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';

  static const String attendanceCheckIn = '/attendance/check-in';
  static const String attendanceQrCheckIn = '/attendance/qr-check-in';
  static const String attendanceCheckOut = '/attendance/check-out';
  static const String attendanceToday = '/attendance/today';
  static const String attendanceHistory = '/attendance/history';
  static const String attendanceCalendar = '/attendance/calendar';

  static const String leaves = '/leaves';
  static const String leaveBalances = '/leaves/balances';
  static const String leaveTypes = '/leave-types';

  static const String holidays = '/holidays';
  static const String announcements = '/announcements';
  static const String rules = '/rules';
  static const String attendanceAdjustments = '/attendance-adjustments';
  static const String overtimeRequests = '/overtime-requests';
  static const String employeeDirectory = '/employees/directory';
  static const String myPayslips = '/my-payslips';
  static const String myDocuments = '/my-documents';
  static const String nrcTownships = '/nrc-townships';
  static const String meOnboarding = '/me/onboarding';
  static const String managerOverview = '/manager/overview';
  static const String managerTeamAttendance = '/manager/team-attendance';
  static const String managerRequests = '/manager/requests';
  static const String appVersion = '/app-version';
}
