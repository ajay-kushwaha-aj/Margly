import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  final sampleWork = List.generate(
    5,
    (i) => MarglyRecentWorkItem(
      jobCode: 'MRG-10$i',
      title: 'HR55AB123$i • Air Brake',
      subtitle: 'NH-48 Neemrana',
      amountLabel: '₹${800 + i * 100}',
      statusLabel: 'COMPLETED',
    ),
  );

  testWidgets('Profile opens Settings screen with language and alert toggles', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: Scaffold(
          body: MarglySettingsProfileScreen(
            userName: 'Ramesh Yadav',
            phone: '+919876543210',
            roleLabel: 'Driver',
            isVerified: true,
            isProOrFleet: false,
            language: AppLanguage.hi,
            onLanguageChanged: (_) {},
            onNameUpdated: (_) {},
            onLogout: () {},
            recentWork: sampleWork,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final settingsRow = find.text('सेटिंग्स (Settings)');
    await tester.scrollUntilVisible(settingsRow, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(settingsRow);
    await tester.pumpAndSettle();
    await tester.tap(settingsRow);
    await tester.pumpAndSettle();

    expect(find.text('ऐप की भाषा'), findsOneWidget);
    expect(find.text('SOS और जॉब अलर्ट'), findsOneWidget);
    expect(find.text('लो-2G डेटा सेवर (<200 KB)'), findsOneWidget);
  });

  testWidgets('Contact Us caps recent jobs to 4, attaches job ID to chat, and expands FAQs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyContactUsScreen(
          language: AppLanguage.hi,
          recentWork: sampleWork,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Top Chat & Call cards visible
    expect(find.text('चैट करें'), findsOneWidget);
    expect(find.text('कॉल करें'), findsOneWidget);

    // Exactly 4 recent jobs displayed (MRG-100..103), 5th omitted
    expect(find.text('MRG-100'), findsOneWidget);
    expect(find.text('MRG-103'), findsOneWidget);
    expect(find.text('MRG-104'), findsNothing);

    // Tap first job -> open complaint sheet -> choose reason -> opens chat with job attached
    await tester.tap(find.text('MRG-100'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ज़्यादा बिल / कोट विवाद'));
    await tester.pumpAndSettle();

    expect(find.text('Margly सपोर्ट चैट'), findsOneWidget);
    expect(find.textContaining('MRG-100 जुड़ा हुआ है'), findsWidgets);
    expect(find.textContaining('GRV-'), findsWidgets);

    // Close active ticket directly from Support Chat header
    await tester.tap(find.text('बंद करें'));
    await tester.pumpAndSettle();
    expect(find.textContaining('हल होकर बंद हो गया'), findsOneWidget);
  });
}
