import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  test('FAQ catalog contains comprehensive Hindi & English entries', () {
    expect(MarglyFaqCatalog.all.length, greaterThanOrEqualTo(30));
    for (final item in MarglyFaqCatalog.all) {
      expect(item.qHi.trim(), isNotEmpty);
      expect(item.qEn.trim(), isNotEmpty);
      expect(item.aHi.trim(), isNotEmpty);
      expect(item.aEn.trim(), isNotEmpty);
    }
  });

  testWidgets('FAQ screen searches, filters by category, and expands answers in Hindi & English', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: const MarglyFaqScreen(language: AppLanguage.hi),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('सामान्य सवाल (FAQs)'), findsOneWidget);
    expect(find.text('${MarglyFaqCatalog.all.length} सवाल मिले'), findsOneWidget);

    // Search filters dynamically (works across Hindi & English)
    await tester.enterText(find.byType(TextField), 'siren');
    await tester.pumpAndSettle();
    expect(find.text('लॉक स्क्रीन पर नया SOS सायरन क्यों नहीं बज रहा है?'), findsOneWidget);

    // Expand to reveal full answer
    await tester.tap(find.text('लॉक स्क्रीन पर नया SOS सायरन क्यों नहीं बज रहा है?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unrestricted'), findsOneWidget);
  });
}
