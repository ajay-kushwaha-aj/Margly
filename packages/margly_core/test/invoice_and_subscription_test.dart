import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  test('MarglyGstInvoicePdf generates a valid A4 PDF with embedded logo', () async {
    final repo = MockMarglyRepository();
    final sampleJob = repo.getJobHistory().first;
    repo.dispose();

    final logoFile = File('../../assets_brand/margly_logo_horizontal_white.png');
    final logoBytes = logoFile.existsSync() ? await logoFile.readAsBytes() : null;

    final bytes = await MarglyGstInvoicePdf.buildInvoiceBytes(
      job: sampleJob,
      customerName: 'Ramesh Yadav',
      customerPhone: '+919876543210',
      hasFleetPlan: false,
      logoBytes: logoBytes,
    );

    expect(bytes.length, greaterThan(1500));
    final header = ascii.decode(bytes.sublist(0, 5));
    expect(header, '%PDF-');
  });

  testWidgets('Profile Subscription Plans opens pricing and activates plan', (tester) async {
    bool? upgraded;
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
            onSubscriptionChanged: (v) => upgraded = v,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final subTile = find.text('सब्सक्रिप्शन प्लान');
    expect(subTile, findsOneWidget);
    await tester.tap(subTile);
    await tester.pumpAndSettle();

    expect(find.text('Margly फ़्लीट प्लान'), findsOneWidget);
    expect(find.text('₹199'), findsOneWidget);

    final cta = find.textContaining('प्लान लें');
    await tester.ensureVisible(cta);
    await tester.pumpAndSettle();
    await tester.tap(cta);
    await tester.pumpAndSettle();

    expect(upgraded, isTrue);
    expect(find.text('फ़्लीट प्लान सक्रिय है ✓'), findsOneWidget);
  });
}
