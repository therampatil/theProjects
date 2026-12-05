import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/widgets/main_layout.dart';
import 'features/auth/presentation/screens/car_details_screen.dart';
import 'features/auth/presentation/screens/driver_login_screen.dart';
import 'features/auth/presentation/screens/driver_signup_screen.dart';
import 'features/auth/presentation/screens/otp_verification_screen.dart';
import 'features/bookings/presentation/screens/book_now_screen.dart';
import 'features/bookings/presentation/screens/checkout_screen.dart';
import 'features/bookings/presentation/screens/my_bookings_screen.dart';
import 'features/bookings/presentation/screens/ticket_screen.dart';
import 'features/host_listing/presentation/screens/host_listing_wizard_screen.dart';
import 'features/scanner/presentation/screens/qr_scanner_screen.dart';
import 'features/home/domain/models/parking_spot.dart';
import 'features/home/presentation/controllers/home_controller.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/home/presentation/screens/parking_details_screen.dart';
import 'features/map/presentation/screens/map_screen.dart';
import 'features/notifications/presentation/screens/notification_screen.dart';
import 'features/profile/presentation/screens/profile_layout_screen.dart';
import 'features/saved_parking/presentation/screens/saved_parking_screen.dart';

class AppRoutes {
  static const String welcome = '/';
  static const String login = '/login';
  static const String driverLogin = '/driver-login';
  static const String signup = '/signup';
  static const String otpVerification = '/otp-verification';
  static const String carDetails = '/car-details';
  static const String home = '/home';
  static const String map = '/map';
  static const String savedParking = '/saved-parking';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String parkingDetails = '/parking-details';
  static const String bookNow = '/book-now';
  static const String checkout = '/checkout';
  static const String ticket = '/ticket';
  static const String bookings = '/bookings';
  static const String qrScan = '/qr-scan';
  static const String hostListing = '/host-listing';
}

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.login,
    routes: [
      // Direct Driver Login Screen as the initial launch screen
      _buildRoute(path: AppRoutes.welcome, child: const DriverLoginScreen()),
      _buildRoute(path: AppRoutes.login, child: const DriverLoginScreen()),
      _buildRoute(path: AppRoutes.driverLogin, child: const DriverLoginScreen()),
      _buildRoute(path: AppRoutes.signup, child: const DriverSignupScreen()),
      GoRoute(
        path: AppRoutes.otpVerification,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return CustomTransitionPage(
            key: state.pageKey,
            child: OtpVerificationScreen(
              phoneNumber: extra['phoneNumber'] as String? ?? '',
              fullName: extra['fullName'] as String? ?? 'Driver',
              password: extra['password'] as String?,
              isLogin: extra['isLogin'] as bool? ?? false,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),
      _buildRoute(path: AppRoutes.carDetails, child: const CarDetailsScreen()),
      _buildRoute(path: AppRoutes.bookNow, child: const BookNowScreen()),
      _buildRoute(path: AppRoutes.checkout, child: const CheckoutScreen()),
      _buildRoute(path: AppRoutes.ticket, child: const TicketScreen()),
      _buildRoute(path: AppRoutes.bookings, child: const MyBookingsScreen()),
      _buildRoute(path: AppRoutes.qrScan, child: const QrScannerScreen()),
      _buildRoute(path: AppRoutes.hostListing, child: const HostListingWizardScreen()),

      // Dedicated Parking Details route (replaces booking flows)
      GoRoute(
        path: AppRoutes.parkingDetails,
        pageBuilder: (context, state) {
          final spotFromExtra = state.extra as ParkingSpot?;
          return CustomTransitionPage(
            key: state.pageKey,
            child: Consumer(
              builder: (context, ref, _) {
                final spot =
                    spotFromExtra ?? ref.watch(selectedParkingSpotProvider);
                if (spot == null) {
                  return Scaffold(
                    appBar: AppBar(title: const Text('Parking Details')),
                    body: const Center(
                      child: Text('Parking location not found.'),
                    ),
                  );
                }
                return ParkingDetailsScreen(spot: spot);
              },
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),

      // ShellRoute for persistent 5-tab bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return MainLayout(child: child);
        },
        routes: [
          _buildRoute(path: AppRoutes.home, child: const HomeScreen()),
          _buildRoute(path: AppRoutes.map, child: const MapScreen()),
          _buildRoute(
            path: AppRoutes.savedParking,
            child: const SavedParkingScreen(),
          ),
          _buildRoute(
            path: AppRoutes.notifications,
            child: const NotificationScreen(),
          ),
          _buildRoute(path: AppRoutes.profile, child: const ProfileLayoutScreen()),
        ],
      ),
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
