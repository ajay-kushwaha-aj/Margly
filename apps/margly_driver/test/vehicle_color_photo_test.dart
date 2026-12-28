import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';
import 'package:margly_driver/screens/trucks_and_history_screens.dart';
import 'package:margly_driver/state/driver_providers.dart';

void main() {
  testWidgets('Add Vehicle form saves vehicle color and photo and displays them on card', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: MarglyTheme.light(),
          home: const Scaffold(body: MyTrucksScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('नया व्हीकल जोड़ें'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'UP14KT2233');
    await tester.enterText(fields.at(1), 'Manoj Tiwari');

    // Select color: लाल (Red)
    final redChip = find.text('लाल');
    await tester.scrollUntilVisible(redChip, 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(redChip);
    await tester.pumpAndSettle();
    await tester.tap(redChip);
    await tester.pump();

    // Attach photo from Camera
    final photoCard = find.text('गाड़ी का फ़ोटो जोड़ें');
    await tester.scrollUntilVisible(photoCard, 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(photoCard);
    await tester.pumpAndSettle();
    await tester.tap(photoCard);
    await tester.pumpAndSettle();
    await tester.tap(find.text('कैमरा से फ़ोटो लें'));
    await tester.pumpAndSettle();
    expect(find.text('व्हीकल का फ़ोटो जुड़ गया ✓'), findsOneWidget);

    // Save vehicle
    final saveBtn = find.text('व्हीकल सेव करें');
    await tester.scrollUntilVisible(saveBtn, 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(saveBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Verify saved state & card display
    final vehicles = container.read(driverVehiclesProvider);
    final added = vehicles.firstWhere((v) => v.registrationNumber == 'UP14KT2233');
    expect(added.color, 'red');
    expect(added.hasPhoto, isTrue);
    expect(find.text('UP14KT2233'), findsOneWidget);
    expect(find.text('लाल'), findsOneWidget);
    expect(find.text('फ़ोटो'), findsWidgets);
  });
}
