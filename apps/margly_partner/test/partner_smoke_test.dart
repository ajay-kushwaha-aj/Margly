import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_partner/main.dart';

void main() {
  testWidgets('Partner onboarding renders badge, 3D slide 1 and advances', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MarglyPartnerApp()));
    await tester.pumpAndSettle();
    expect(find.text('PARTNER'), findsOneWidget);
    expect(find.text('हाइवे ट्रक रिपेयर जॉब्स सीधे पाएँ'), findsOneWidget);
    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();
    expect(find.text('सही GPS लोकेशन और हाइवे दिशा'), findsOneWidget);
  });
}
