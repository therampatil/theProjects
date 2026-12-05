import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parq_driver/features/map/presentation/screens/map_screen.dart';
import 'package:parq_driver/features/home/domain/models/parking_spot.dart';

void main() {
  testWidgets('MapScreen renders Google Maps style navigation components',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;

    const testSpot = ParkingSpot(
      id: 'spot-test-1',
      name: 'Phoenix Smart Parking',
      address: 'Viman Nagar, Pune',
      latitude: 18.5626,
      longitude: 73.9168,
      hourlyRate: 40,
      carCapacity: 50,
      twoWheelerCapacity: 80,
      distanceKm: 1.4,
      estimatedMinutes: 5,
    );

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MapScreen(destinationSpot: testSpot),
        ),
      ),
    );

    await tester.pump();

    // Verify destination name is shown in bottom card
    expect(find.text('Phoenix Smart Parking'), findsOneWidget);

    // Verify ETA Duration
    expect(find.text('5 min'), findsOneWidget);

    // Verify CTA button
    expect(find.text('Get Parking Ticket'), findsOneWidget);

    // Verify speed badge exists
    expect(find.byIcon(Icons.speed_rounded), findsOneWidget);

    // Verify action buttons exist (sim_toggle, recenter_cam, zoom_in, zoom_out)
    expect(find.byTooltip('Toggle Drive Simulation'), findsOneWidget);
    expect(find.byTooltip('Re-center on vehicle'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byIcon(Icons.remove), findsOneWidget);

    // Let the timer advance to verify simulation doesn't throw
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // Tap toggle simulation to pause/switch
    await tester.tap(find.byTooltip('Toggle Drive Simulation'));
    await tester.pump();

    // Tap re-center camera
    await tester.tap(find.byTooltip('Re-center on vehicle'));
    await tester.pump();

    addTearDown(() => tester.view.resetPhysicalSize());
  });
}
