import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';
import 'package:margly_partner/main.dart';
import 'package:margly_partner/state/partner_providers.dart';

void main() {
  testWidgets('Partner receives immediate cancellation alert when driver cancels accepted job', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Put Partner on Home with an accepted job
    container.read(partnerStageProvider.notifier).state = PartnerStage.home;
    final repo = container.read(partnerRepositoryProvider);
    final incoming = MockMarglyRepository.sampleIncomingSosJob();
    await repo.acceptIncomingJob(incoming, isPro: false);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MarglyPartnerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Trigger driver cancellation with reason
    await repo.cancelJob(incoming.id, reason: 'गलती से SOS भेजा गया');
    await tester.pumpAndSettle();

    // Verify full cancellation alert modal displays with exact reason
    expect(find.text('ड्राइवर ने रिक्वेस्ट रद्द कर दी है'), findsOneWidget);
    expect(find.text(incoming.jobCode), findsOneWidget);
    expect(find.text('गलती से SOS भेजा गया'), findsOneWidget);

    // Dismiss alert -> returns to online dashboard with recent cancellation banner
    await tester.tap(find.text('ठीक है, ड्यूटी पर वापस जाएँ'));
    await tester.pumpAndSettle();
    expect(find.text('ड्यूटी चालू है'), findsOneWidget);
    expect(find.textContaining('हाल ही में रद्द: ${incoming.jobCode}'), findsOneWidget);
  });
}
