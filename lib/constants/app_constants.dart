/// App-wide text, route names and the DEMO login credentials.
///
/// NOTE: Hardcoding credentials is for demonstration only. A real app would
/// verify the user on a secure server and never store passwords in code.
class AppConstants {
  AppConstants._();

  // ---------- App information ----------
  static const String appName = 'SPORTIFY';
  static const String appTitle = 'Sportify';
  static const String tagline = 'YOUR SPORTS. YOUR PASSION.';

  // ---------- Demo login credentials ----------
  static const String demoEmail = 'admin@sportify.com';
  static const String demoPassword = 'sport123';

  // ---------- Demo user profile ----------
  static const String demoUsername = 'Admin';
  static const String demoAccountType = 'Demo User';

  // ---------- Named routes ----------
  // Using constants avoids typing mistakes such as '/hom' instead of '/home'.
  static const String splashRoute = '/';
  static const String loginRoute = '/login';
  static const String mainRoute = '/main';
  static const String signupRoute = '/signup';

  // ---------- Live data (TheSportsDB free API, key 123) ----------
  static const String sportsApiBase =
      'https://www.thesportsdb.com/api/v1/json/123';

  // ---------- Home screen text ----------
  static const String featuredTitle = 'Experience the Greatest Moments';
  static const String featuredSubtitle =
      'Watch the best sports highlights anytime.';

  // ---------- About section ----------
  static const String aboutSportify =
      'Sportify is a sports highlights app built with Flutter for a Mobile '
      'Computing university project. Browse football, basketball, cricket, '
      'tennis, Formula 1 and UFC highlights and watch them through embedded '
      'YouTube videos. All data is stored locally; no backend is used.';

  static const String appVersion = '1.0.0';

  // ---------- Timing ----------
  static const Duration splashDuration = Duration(seconds: 3);
}
