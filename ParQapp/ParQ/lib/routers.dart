import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:parq/features/welcome_screen/DriverAndUserWelcomeScreen.dart';
import 'features/auth/presentation/screens/car_details_screen.dart';
import 'features/auth/presentation/screens/driver_login_screen.dart';
import 'features/auth/presentation/screens/driver_signup_screen.dart';
import 'features/authority/presentation/screens/authority_bookings_screen.dart';
import 'features/authority/presentation/screens/authority_home_screen.dart';
import 'features/bookings/presentation/screens/book_now_screen.dart';
import 'features/bookings/presentation/screens/checkout_screen.dart';
import 'features/bookings/presentation/screens/my_bookings_screen.dart';
import 'features/bookings/presentation/screens/ticket_screen.dart';
import 'features/device_dashboard/presentation/screens/device_dashboard_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/host_listing/presentation/screens/host_listing_wizard_screen.dart';
import 'features/notifications/presentation/screens/notification_screen.dart';
import 'features/profile/presentation/screens/profile_layout_screen.dart';
import 'features/saved_parking/presentation/screens/saved_parking_screen.dart';
import 'features/scanner/presentation/screens/qr_scanner_screen.dart';
import 'features/splash/presentation/screens/welcome_screen.dart';

class AppRoutes {
  static const String welcome = '/';
  static const String login = '/login';
  static const String driverLogin = '/driver-login';
  static const String signup = '/signup';
  static const String carDetails = '/car-details';
  static const String home = '/home';
  static const String notifications = '/notifications';
  static const String qrScan = '/qr-scan';
  static const String bookings = '/bookings';
  static const String savedParking = '/saved-parking';
  static const String profile = '/profile';
  static const String hostListing = '/host-listing';
  static const String authorityHome = '/authority-home';
  static const String deviceDashboard = '/device-dashboard';
  static const String authorityBookings = '/authority-bookings';
  static const String bookNow = '/book-now';
  static const String checkout = '/checkout';
  static const String ticket = '/ticket';
}

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      _buildRoute(path: AppRoutes.welcome, child: const WelcomeScreen()),
      _buildRoute(path: AppRoutes.login, child: const DriverAndUserWelcomeScreen()),
      _buildRoute(path: AppRoutes.driverLogin, child: const DriverLoginScreen()),
      _buildRoute(path: AppRoutes.signup, child: const DriverSignupScreen()),
      _buildRoute(path: AppRoutes.carDetails, child: const CarDetailsScreen()),
      _buildRoute(path: AppRoutes.home, child: const HomeScreen()),
      _buildRoute(
        path: AppRoutes.notifications,
        child: const NotificationScreen(),
      ),
      _buildRoute(path: AppRoutes.qrScan, child: const QrScannerScreen()),
      _buildRoute(path: AppRoutes.bookings, child: const MyBookingsScreen()),
      _buildRoute(
        path: AppRoutes.savedParking,
        child: const SavedParkingScreen(),
      ),
      _buildRoute(path: AppRoutes.profile, child: const ProfileLayoutScreen()),
      _buildRoute(
        path: AppRoutes.hostListing,
        child: const HostListingWizardScreen(),
      ),
      _buildRoute(
        path: AppRoutes.authorityHome,
        child: const AuthorityHomeScreen(),
      ),
      _buildRoute(
        path: AppRoutes.deviceDashboard,
        child: const DeviceDashboardScreen(),
      ),
      _buildRoute(
        path: AppRoutes.authorityBookings,
        child: const AuthorityBookingsScreen(),
      ),
      _buildRoute(path: AppRoutes.bookNow, child: const BookNowScreen()),
      _buildRoute(path: AppRoutes.checkout, child: const CheckoutScreen()),
      _buildRoute(path: AppRoutes.ticket, child: const TicketScreen()),
    ],
  );

  static GoRoute _buildRoute({required String path, required Widget child}) {
    return GoRoute(
      path: path,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: child,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}
