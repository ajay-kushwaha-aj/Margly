import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';
import 'package:margly_driver/screens/sos_home_screen.dart';
import 'package:margly_driver/state/driver_providers.dart';

void main() {
  testWidgets('Home Vehicle dropdown shows exact vehicles from My Vehicles and syncs truck type', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: MarglyTheme.light(),
          home: const Scaffold(body: SosHomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Default seeded vehicle appears in dropdown
    final dropdown = find.textContaining('HR55AB1234 • 12W');
    await tester.scrollUntilVisible(
      dropdown,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(dropdown, findsOneWidget);

    // Add a new vehicle to My Vehicles state
    final repo = container.read(driverRepositoryProvider);
    repo.addVehicle(
      const Vehicle(
        id: 'veh-test-3',
        registrationNumber: 'UP16ZZ9988',
        truckType: TruckType.trailer,
        brandModel: 'BharatBenz 5228TT',
        ownerName: 'Vikram Singh',
      ),
    );
    container.read(driverVehiclesProvider.notifier).state = repo.getVehicles();
    await tester.pumpAndSettle();

    // Newly added vehicle is inserted at index 0, so dropdown selects it automatically
    final updatedDropdown = find.textContaining('UP16ZZ9988 • Trailer');
    expect(updatedDropdown, findsOneWidget);

    // Open dropdown and verify all 3 saved vehicles appear
    await tester.tap(updatedDropdown);
    await tester.pumpAndSettle();
    expect(find.text('HR55AB1234'), findsWidgets);
    expect(find.text('RJ14GC8890'), findsWidgets);
    expect(find.text('UP16ZZ9988'), findsWidgets);

    // Pick another saved vehicle and confirm selection & truck size label sync
    await tester.tap(find.text('RJ14GC8890').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('RJ14GC8890 • 14W'), findsOneWidget);
  });
}
