import 'package:go_router/go_router.dart';
import '../ui/auth/login.dart';
import '../ui/dashboard/dashboard.dart';
import '../ui/dashboard/screens/cotisation.dart';
import '../ui/dashboard/screens/reunion.dart';
import '../ui/dashboard/screens/don.dart';
import '../ui/dashboard/screens/notifications.dart';
import '../ui/dashboard/screens/setting.dart';
import '../ui/dashboard/screens/update_user_info.dart';
import '../utils/splash_screen.dart';

final GoRouter router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => LoginPage()),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) {
        return const Dashboard();
      },
      routes: [
        GoRoute(
          path: '/cotisation',
          builder: (context, state) => CotisationScreen(),
        ),
        GoRoute(path: '/reunion', builder: (context, state) => ReunionScreen()),
        GoRoute(path: '/don', builder: (context, state) => DonScreen()),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: '/setting',
          builder: (context, state) => SettingScreen(),
          routes: [
            GoRoute(
              path: '/user_update_info',
              builder: (context, state) => UpdateScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
