class ApiConstants {
  // ── Base URL ─────────────────────────────────────────────────────────────────
  // Ganti sesuai environment:
  // Android Emulator → http://10.0.2.2:8000/api
  // iOS Simulator    → http://localhost:8000/api
  // Web / Windows    → http://127.0.0.1:8000/api
  // Real device      → http://<IP_LOKAL>:8000/api
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // ── Timeout (ms) ─────────────────────────────────────────────────────────────
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // ── Auth ──────────────────────────────────────────────────────────────────────
  static const String register = '/register';
  static const String login    = '/login';
  static const String logout   = '/logout';

  // ── Profile ───────────────────────────────────────────────────────────────────
  static const String profile         = '/profile';
  static const String profilePassword = '/profile/password';
  static const String profileAvatar   = '/profile/avatar';

  // ── Public Seminars ───────────────────────────────────────────────────────────
  static const String seminars = '/seminars';

  // ── Mahasiswa Registrations ───────────────────────────────────────────────────
  static const String registrations = '/registrations';

  // ── Notifications ─────────────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static const String notifReadAll  = '/notifications/read-all';

  // ── Panitia ───────────────────────────────────────────────────────────────────
  static const String panitiaSeminars  = '/panitia/seminars';
  static const String panitiaDashboard = '/panitia/dashboard';

  // ── Admin ─────────────────────────────────────────────────────────────────────
  static const String adminUsers      = '/admin/users';
  static const String adminSeminars   = '/admin/seminars';
  static const String adminDashboard  = '/admin/dashboard';
  static const String adminStatistics = '/admin/statistics';
}