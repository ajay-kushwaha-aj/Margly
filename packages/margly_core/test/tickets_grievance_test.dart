import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  test('MarglyTicketStore generates unique GRV/TKT numbers, supports active replies, and locks when closed', () {
    final store = MarglyTicketStore();
    final t1 = store.createTicket(
      isGrievance: true,
      category: 'Billing',
      subject: 'Overcharge issue',
      initialMessage: 'Mechanic charged extra ₹500',
    );
    final t2 = store.createTicket(
      isGrievance: false,
      category: 'Support',
      subject: 'Invoice help',
      initialMessage: 'Need PDF copy',
    );

    expect(t1.ticketNumber.startsWith('GRV-'), isTrue);
    expect(t2.ticketNumber.startsWith('TKT-'), isTrue);
    expect(t1.ticketNumber, isNot(equals(t2.ticketNumber)));
    expect(store.openTickets.length, 2);

    store.addMessage(t1.ticketNumber, 'Sharing receipt screenshot');
    expect(store.findByNumber(t1.ticketNumber)!.messages.length, 4);

    store.closeTicket(t1.ticketNumber, resolutionNote: 'Refunded ₹500');
    final closed = store.findByNumber(t1.ticketNumber)!;
    expect(closed.isOpen, isFalse);
    expect(store.openTickets.length, 1);
    expect(store.closedTickets.length, 1);

    final countBefore = closed.messages.length;
    store.addMessage(t1.ticketNumber, 'Should be ignored');
    expect(store.findByNumber(t1.ticketNumber)!.messages.length, countBefore);
  });

  testWidgets('Filing a grievance creates an active session ticket and closes cleanly on resolution', (tester) async {
    final store = MarglyTicketStore();

    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: MarglyTicketsScreen(
          language: AppLanguage.hi,
          store: store,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('सक्रिय (0)'), findsOneWidget);

    await tester.tap(find.text('नया ग्रीवांस / शिकायत दर्ज करें'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'रिफ़ंड अभी तक नहीं मिला');
    await tester.enterText(fields.at(1), 'पिछले 3 दिन से ₹300 रिफ़ंड लंबित है।');
    await tester.tap(find.text('टिकट दर्ज करें'));
    await tester.pumpAndSettle();

    // Active session opened with unique GRV- ticket number
    final created = store.openTickets.first;
    expect(created.ticketNumber.startsWith('GRV-'), isTrue);
    expect(find.text(created.ticketNumber), findsOneWidget);
    expect(find.textContaining('सक्रिय सत्र'), findsOneWidget);

    // Close ticket as resolved
    await tester.tap(find.text('समस्या हल हो गई — टिकट बंद करें'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हाँ, बंद करें'));
    await tester.pumpAndSettle();

    expect(find.text('यह टिकट हल होकर बंद कर दिया गया है।'), findsOneWidget);
    expect(store.openTickets.length, 0);
    expect(store.closedTickets.length, 1);

    // Navigate back -> verify Closed tab shows count (1)
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('सक्रिय (0)'), findsOneWidget);
    expect(find.text('बंद (1)'), findsOneWidget);
  });
}
