import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/booking_repository.dart';
import '../../domain/models/booking.dart';
import '../../../notifications/presentation/controllers/notification_controller.dart';
import '../../../notifications/domain/models/parq_notification.dart';

/// Holds the pending draft when navigating from Book Now to Checkout
final currentBookingDraftProvider = StateProvider<BookingDraft?>((ref) => null);

/// Holds the most recently confirmed booking shown on TicketScreen
final confirmedBookingProvider = StateProvider<Booking?>((ref) => null);

class BookingState {
  final bool isLoading;
  final List<Booking> bookings;
  final int selectedTab; // 0=Active, 1=Completed, 2=Cancelled
  final String? errorMessage;

  const BookingState({
    this.isLoading = false,
    this.bookings = const [],
    this.selectedTab = 0,
    this.errorMessage,
  });

  BookingState copyWith({
    bool? isLoading,
    List<Booking>? bookings,
    int? selectedTab,
    String? errorMessage,
  }) {
    return BookingState(
      isLoading: isLoading ?? this.isLoading,
      bookings: bookings ?? this.bookings,
      selectedTab: selectedTab ?? this.selectedTab,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final bookingControllerProvider =
    StateNotifierProvider<BookingController, BookingState>((ref) {
  final repository = ref.watch(bookingRepositoryProvider);
  return BookingController(repository, ref);
});

class BookingController extends StateNotifier<BookingState> {
  final BookingRepository _repository;
  final Ref _ref;

  BookingController(this._repository, this._ref) : super(const BookingState());

  /// Create and confirm a booking from the draft
  Future<Booking?> confirmBooking({
    required String paymentMethod,
    required String userId,
  }) async {
    final draft = _ref.read(currentBookingDraftProvider);
    if (draft == null) {
      state = state.copyWith(errorMessage: 'No active booking draft found');
      return null;
    }

    state = state.copyWith(isLoading: true);
    try {
      final booking = await _repository.createBooking(
        draft: draft,
        paymentMethod: paymentMethod,
        userId: userId,
      );

      // Save confirmed booking
      _ref.read(confirmedBookingProvider.notifier).state = booking;

      // Dispatch notification
      try {
        _ref.read(notificationControllerProvider.notifier).addNotification(
          ParqNotification(
            id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
            title: 'Booking Confirmed: ${booking.bookingCode}',
            message: 'Your bay at ${booking.parkingSpotName} is reserved.',
            timestamp: DateTime.now(),
            type: ParqNotificationType.general,
            isRead: false,
            actionRoute: '/home',
          ),
        );
      } catch (_) {}

      state = state.copyWith(
        isLoading: false,
        bookings: [booking, ...state.bookings],
      );
      return booking;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Booking failed: $e',
      );
      return null;
    }
  }

  /// Load bookings for the user
  Future<void> loadUserBookings(String userId) async {
    state = state.copyWith(isLoading: true);
    try {
      final bookings = await _repository.fetchUserBookings(userId: userId);
      state = state.copyWith(isLoading: false, bookings: bookings);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load bookings: $e',
      );
    }
  }

  /// Cancel a booking
  Future<bool> cancelBooking(String bookingId) async {
    final success = await _repository.cancelBooking(bookingId);
    if (success) {
      final updated = state.bookings.map((b) {
        if (b.id == bookingId || b.bookingCode == bookingId) {
          return b.copyWith(status: 'cancelled');
        }
        return b;
      }).toList();
      state = state.copyWith(bookings: updated);
    }
    return success;
  }

  void setSelectedTab(int index) {
    state = state.copyWith(selectedTab: index);
  }
}
