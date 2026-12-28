import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';
import 'package:margly_driver/screens/active_job_screen.dart';

void main() {
  testWidgets('ActiveJobScreen renders compact OTP card, clean mechanic details, and clear live tracking link card', (tester) async {
    final job = BreakdownJob(
      id: 'job-active-1',
      jobCode: 'MRG-88A12Z',
      trackingToken: 'tok-abc123',
      driverName: 'Ramesh Yadav',
      driverPhone: '+919876543210',
      truckRegistration: 'HR55AB1234',
      truckType: TruckType.wheeler12,
      issue: IssueCategory.airBrake,
      landmarkText: 'Near Neemrana Flyover, KM 122',
      highwayDirection: 'Delhi → Jaipur side',
      pickupLat: 27.9881,
      pickupLng: 76.3812,
      priority: JobPriority.emergency,
      status: JobStatus.accepted,
      inspectionFee: 300,
      emergencyFee: 299,
      totalAmount: 599,
      startOtp: '4821',
      mechanic: MockMarglyRepository.demoMechanic,
      createdAt: DateTime(2026, 12, 28),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: MarglyTheme.light(),
          home: Scaffold(body: ActiveJobScreen(job: job)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    // Compact OTP banner digits visible
    expect(find.text('4'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    // Clean mechanic details
    expect(find.text('Rajesh Sharma'), findsOneWidget);
    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('वेरिफ़ाइड'), findsOneWidget);
    expect(find.text('7510066167'), findsOneWidget);

    // Clear Share Live Tracking Link card
    final liveLinkTitle = find.text('लाइव लोकेशन लिंक शेयर करें');
    await tester.scrollUntilVisible(
      liveLinkTitle,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(liveLinkTitle, findsOneWidget);
    expect(find.text('लिंक कॉपी करें'), findsOneWidget);
    expect(find.text('लिंक भेजें'), findsOneWidget);

    // Post-accept Cancel Request button opens reason sheet
    final cancelBtn = find.text('रिक्वेस्ट रद्द करें');
    await tester.scrollUntilVisible(
      cancelBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(cancelBtn);
    await tester.tap(cancelBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('SOS रिक्वेस्ट रद्द करें?'), findsOneWidget);
    expect(find.text('हाँ, रद्द करें'), findsOneWidget);
  });

  testWidgets('SOS Searching screen displays alerted and nearby available counts', (tester) async {
    final job = BreakdownJob(
      id: 'job-search-1',
      jobCode: 'MRG-44B10Q',
      trackingToken: 'tok-search',
      driverName: 'Ramesh Yadav',
      driverPhone: '+919876543210',
      truckRegistration: 'HR55AB1234',
      truckType: TruckType.wheeler12,
      issue: IssueCategory.tyre,
      landmarkText: 'NH-48 Behror',
      highwayDirection: 'Delhi → Jaipur side',
      pickupLat: 27.9881,
      pickupLng: 76.3812,
      priority: JobPriority.emergency,
      status: JobStatus.dispatching,
      mechanicsAlerted: 5,
      createdAt: DateTime(2026, 12, 28),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: MarglyTheme.light(),
          home: Scaffold(body: ActiveJobScreen(job: job)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('नज़दीकी मैकेनिक को अलर्ट जा रहा है'), findsOneWidget);
    expect(find.text('अलर्ट भेजा गया'), findsWidgets);
    expect(find.text('आसपास उपलब्ध'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
  });
}
