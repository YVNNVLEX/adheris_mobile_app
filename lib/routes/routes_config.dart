import 'package:go_router/go_router.dart';
import '../ui/auth/login.dart';
import '../ui/dashboard/dashboard.dart';
import '../ui/dashboard/screens/cotisation.dart';
import '../ui/dashboard/screens/reunion.dart';
import '../ui/dashboard/screens/don.dart';
import '../ui/dashboard/screens/change_password.dart';
import '../ui/dashboard/screens/meeting_detail.dart';
import '../ui/dashboard/screens/member_qr_code.dart';
import '../ui/dashboard/screens/marketplace.dart';
import '../ui/dashboard/screens/notifications.dart';
import '../ui/dashboard/screens/setting.dart';
import '../ui/dashboard/screens/update_user_info.dart';
import '../utils/splash_screen.dart';

final GoRouter router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => LoginPage()),
    GoRoute(
      path: '/dashboard/reunion/:meetingId',
      builder: (context, state) => MeetingDetailScreen(
        meetingId: int.tryParse(state.pathParameters['meetingId'] ?? '') ?? 0,
      ),
    ),
    GoRoute(
      path: '/dashboard/setting/qr-code',
      builder: (context, state) => const MemberQrCodeScreen(),
    ),
    GoRoute(
      path: '/dashboard/setting/change-password',
      builder: (context, state) => const ChangePasswordScreen(),
    ),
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
          path: '/boutique',
          builder: (context, state) => const MarketplaceScreen(),
        ),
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
