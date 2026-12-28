import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  group('MarglyReferralCode', () {
    test('always starts with Margly, is deterministic, and differs per user', () {
      final a1 = MarglyReferralCode.forUser(userId: 'user-1', phone: '+919876543210');
      final a2 = MarglyReferralCode.forUser(userId: 'user-1', phone: '+919876543210');
      final b = MarglyReferralCode.forUser(userId: 'user-2', phone: '+919876543211');
      final c = MarglyReferralCode.forUser(userId: 'user-1', phone: '+919999888877');

      expect(a1.startsWith('Margly'), isTrue);
      expect(b.startsWith('Margly'), isTrue);
      expect(c.startsWith('Margly'), isTrue);
      expect(a1, equals(a2));
      expect(a1, isNot(equals(b)));
      expect(a1, isNot(equals(c)));
      expect(MarglyReferralCode.isValid(a1), isTrue);
      expect(MarglyReferralCode.isValid('SAVE100'), isFalse);
      expect(MarglyReferralCode.isValid('margly123456'), isFalse);
    });
  });

  testWidgets('Refer & Earn page displays unique Margly code and validates friend code', (tester) async {
    final myCode = MarglyReferralCode.forUser(userId: 'driver-1', phone: '+919876543210');
    String? applied;

    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyReferAndEarnScreen(
          language: AppLanguage.hi,
          referralCode: myCode,
          userName: 'Ramesh Yadav',
          onCodeApplied: (code) => applied = code,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(myCode), findsOneWidget);
    expect(myCode.startsWith('Margly'), isTrue);

    // Scroll down to friend code input field
    await tester.scrollUntilVisible(
      find.byType(TextField),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Reject invalid code
    await tester.enterText(find.byType(TextField), 'HELLO99');
    await tester.ensureVisible(find.text('लागू करें'));
    await tester.tap(find.text('लागू करें'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Margly'), findsWidgets);
    expect(applied, isNull);

    // Reject own code
    await tester.enterText(find.byType(TextField), myCode);
    await tester.tap(find.text('लागू करें'));
    await tester.pumpAndSettle();
    expect(find.text('आप अपना ही रेफ़रल कोड लागू नहीं कर सकते'), findsOneWidget);
    expect(applied, isNull);

    // Accept valid friend code
    final friendCode = MarglyReferralCode.forUser(userId: 'driver-99', phone: '+919111222333');
    await tester.enterText(find.byType(TextField), friendCode);
    await tester.tap(find.text('लागू करें'));
    await tester.pumpAndSettle();
    expect(applied, equals(friendCode));
  });

  testWidgets('Emergency Contacts supports manual add, contacts permission picker, and 5-contact max', (tester) async {
    // Ensure unbound channel returns MissingPluginException so fallback sheet opens cleanly
    const channel = MethodChannel('in.margly.app/contacts');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw MissingPluginException('Not available in test');
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    List<EmergencyContact> saved = const [
      EmergencyContact(
        id: 'ec-1',
        name: 'Fleet Manager',
        phone: '+917510066167',
        relation: EmergencyRelation.fleetManager,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyEmergencyContactsScreen(
          language: AppLanguage.hi,
          initialContacts: saved,
          onContactsChanged: (updated) => saved = updated,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 / 5'), findsOneWidget);

    // Add manually
    await tester.tap(find.text('मैन्युअली जोड़ें'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Suresh Yadav');
    await tester.enterText(fields.at(1), '9876501234');
    await tester.tap(find.text('संपर्क सेव करें'));
    await tester.pumpAndSettle();

    expect(saved.length, 2);
    expect(find.text('2 / 5'), findsOneWidget);
    expect(find.text('Suresh Yadav'), findsOneWidget);

    // Pick from device contacts (shows permission disclosure first, then fallback sheet)
    await tester.tap(find.text('संपर्क से चुनें'));
    await tester.pumpAndSettle();
    expect(find.text('संपर्क अनुमति (Permission)'), findsOneWidget);
    await tester.tap(find.text('अनुमति दें'));
    await tester.pumpAndSettle();
    expect(find.text('Sunita Devi (Wife)'), findsOneWidget);
    await tester.tap(find.text('Sunita Devi (Wife)'));
    await tester.pumpAndSettle();

    expect(saved.length, 3);
    expect(find.text('3 / 5'), findsOneWidget);
  });

  testWidgets('Emergency Contacts enforces maximum 5 contacts', (tester) async {
    final full = List.generate(
      5,
      (i) => EmergencyContact(
        id: 'ec-$i',
        name: 'Contact $i',
        phone: '+91980000000$i',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyEmergencyContactsScreen(
          language: AppLanguage.hi,
          initialContacts: full,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5 / 5'), findsOneWidget);
    await tester.tap(find.text('मैन्युअली जोड़ें'));
    await tester.pumpAndSettle();
    expect(find.text('अधिकतम 5 आपातकालीन संपर्क जोड़े जा सकते हैं।'), findsOneWidget);
  });
}
