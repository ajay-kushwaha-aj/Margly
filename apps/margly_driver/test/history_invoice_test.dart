import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';
import 'package:margly_driver/screens/trucks_and_history_screens.dart';

void main() {
  testWidgets('History omits user name/logout and shows A4 PDF download button', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: MarglyTheme.light(),
          home: const Scaffold(body: JobHistoryScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // User name & logout must NOT appear in History
    expect(find.text('Ramesh Yadav'), findsNothing);
    expect(find.text('लॉग आउट'), findsNothing);
    expect(find.text('Logout'), findsNothing);

    // Tap View GST Invoice -> preview sheet shows A4 PDF download button
    await tester.tap(find.text('View GST Invoice').first);
    await tester.pumpAndSettle();

    expect(find.text('TAX INVOICE'), findsOneWidget);
    expect(find.text('UPI द्वारा भुगतान'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('डाउनलोड करें'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('डाउनलोड करें'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('प्रिंट / सेव'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('प्रिंट / सेव'), findsOneWidget);
  });
}
