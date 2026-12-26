import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_driver/main.dart';

void main() {
  testWidgets('Driver onboarding renders 3D slide 1 and advances to slide 2', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MarglyDriverApp()));
    await tester.pumpAndSettle();
    expect(find.text('हाइवे पर ट्रक ख़राब? सेकंडों में SOS भेजें'), findsOneWidget);
    expect(find.text('आगे बढ़ें'), findsOneWidget);
    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();
    expect(find.text('वेरिफ़ाइड मैकेनिक तेज़ी से पहुँचते हैं'), findsOneWidget);
  });
}
